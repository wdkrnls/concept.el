;;; concept-shared-affix-test.el --- ERT tests -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for the shared-affix retitle commands in `concept-affix-retitle'.
;; Run interactively with M-x ert RET t RET, or in batch:
;;
;;   emacs -Q --batch -L . -l concept-affix-retitle-test.el \
;;         -f ert-run-tests-batch-and-exit
;;
;; The tests stub the buffer-dependent concept API, so no live
;; relationship-block buffer is needed.  Three expectations encode behaviour
;; agreed in review and will fail until the library carries these changes:
;;
;;   1. `concept--affix-candidates' lets the focus concept vote with its whole
;;      name as well as with its hyphen-boundary affixes.
;;   2. `concept--pick-by-coverage' and `concept--affix-transitions' ignore
;;      affixes carried by fewer than two concept names.
;;   3. `concept--retitle' signals an error when fewer than two lines match.

;;; Code:

(require 'ert)
(require 'seq)
(require 'subr-x)
(require 'concept)

;; The concepts package normally provides these; keep the tests runnable
;; standalone when it has not been loaded.
(unless (fboundp 'concept--entry-hyphen-prefixes)
  (defun concept--entry-hyphen-prefixes (entry)
    "Return prefixes ending at each hyphen-separated word boundary."
    (let ((words (split-string entry "-" t)))
      (seq-map (lambda (n) (string-join (seq-take words n) "-"))
               (number-sequence 1 (1- (length words)))))))

(unless (fboundp 'concept--entry-hyphen-suffixes)
  (defun concept--entry-hyphen-suffixes (entry)
    "Return suffixes beginning at each hyphen-separated word boundary."
    (let ((words (split-string entry "-" t)))
      (seq-map (lambda (n) (string-join (seq-drop words n) "-"))
               (number-sequence 1 (1- (length words)))))))

;;; Sample blocks -----------------------------------------------------------

(defconst concept-test--review-block
  (concat "~ code-review-tools\n"
          "| :include\n"
          "| local-code-review-tools\n"
          "| remote-code-review-tools\n")
  "Focus name entirely shared as a suffix; no shared prefix.")

(defconst concept-test--mu4e-block
  (concat "~ emacs-variables\n"
          "| :include\n"
          "| mu4e-contexts-variables\n"
          "| mu4e-context-minor-mode-variables\n"
          "| mu4e-context-minor-mode-hook-variables\n"
          "| mu4e-context-changed-hook-variables\n"
          "| mu4e-context-policy-variables\n")
  "Five data concepts sharing a prefix hierarchy and a common suffix.")

(defconst concept-test--tools-block
  (concat "~ tools\n"
          "| :include\n"
          "| tools-a\n"
          "| tools-b\n")
  "Focus name shared as a prefix.")

(defconst concept-test--two-group-block
  (concat "~ concepts\n"
          "| :include\n"
          "| bigger-concepts\n"
          "| littler-concepts\n"
          "| :have\n"
          "| meanings\n")
  "A block with two relationship groups; only `:include' is in scope.")

(defconst concept-test--no-include-block
  (concat "~ concepts\n"
          "| :have\n"
          "| meanings\n")
  "A block with no `:include' group at all.")

;;; Stubbed concept API -----------------------------------------------------

(defun concept-test--name-at-point ()
  "Return the concept name on the current line."
  (save-excursion
    (beginning-of-line)
    (if (looking-at "^[ \t]*[~|][ \t]*\\(.+\\)$")
        (string-trim (match-string 1))
      "")))

(defun concept-test--on-relationship-line ()
  "Non-nil when the current line is a relationship header."
  (save-excursion
    (beginning-of-line)
    (looking-at-p "^[ \t]*|[ \t]*:")))

(defun concept-test--goto-focus ()
  "Move point to the end of the focus line of the block containing point."
  (unless (re-search-backward "^~ " nil t)
    (error "Not in a relationship block"))
  (end-of-line))

(defun concept-test--goto-beginning-of-concept ()
  "Move point to the first character of the concept name on this line."
  (beginning-of-line)
  (looking-at "^[ \t]*[~|][ \t]*")
  (goto-char (match-end 0)))

(defun concept-test--goto-end-of-concept ()
  "Move point to the end of the concept name on this line."
  (concept-test--goto-beginning-of-concept)
  (end-of-line)
  (skip-chars-backward " \t"))

(defun concept-test--block-extent ()
  "Return (BEG . END) positions of the relationship block around point."
  (save-excursion
    (unless (re-search-backward "^~ " nil t)
      (error "Not in a relationship block"))
    (let* ((beg  (match-beginning 0))
           (next (progn (forward-line 1)
                        (when (re-search-forward "^~ " nil t)
                          (match-beginning 0)))))
      (cons beg (if next (1- next) (point-max))))))

;;; Temporary function overrides --------------------------------------------

(defmacro concept-test--with-overrides (bindings &rest body)
  "Evaluate BODY with functions in BINDINGS temporarily overridden.
BINDINGS is a list of (FUNCTION DEFINITION) pairs.  Each FUNCTION is
restored to its previous definition afterwards, or made unbound if it
was previously undefined."
  (declare (indent 1) (debug t))
  (let (entries)                        ; (FUNCTION DEFINITION SAVED-VAR)
    (dolist (b bindings)
      (push (list (car b) (cadr b) (make-symbol "saved")) entries))
    (setq entries (nreverse entries))
    `(let ,(mapcar (lambda (e)
                     `(,(nth 2 e) (and (fboundp ',(nth 0 e))
                                       (symbol-function ',(nth 0 e)))))
                   entries)
       (unwind-protect
           (progn
             ,@(mapcar (lambda (e)
                         `(fset ',(nth 0 e) ,(nth 1 e)))
                       entries)
             ,@body)
         ,@(mapcar (lambda (e)
                     `(if ,(nth 2 e)
                          (fset ',(nth 0 e) ,(nth 2 e))
                        (fmakunbound ',(nth 0 e))))
                   entries)))))

(defmacro concept-test--with-block (text &rest body)
  "Evaluate BODY in a temp buffer containing block TEXT.
Point starts on the second line, inside the relationship block.  The
buffer-dependent concept API is stubbed to interpret TEXT directly."
  (declare (indent 1) (debug t))
  `(with-temp-buffer
     (insert ,text)
     (goto-char (point-min))
     (forward-line 1)
     (concept-test--with-overrides
         ((concept-in-relationship-block (lambda () t))
          (concept-goto-current-focus #'concept-test--goto-focus)
          (concept-current-concept #'concept-test--name-at-point)
          (concept-on-relationship-line #'concept-test--on-relationship-line)
          (concept--goto-beginning-of-concept #'concept-test--goto-beginning-of-concept)
          (concept--goto-end-of-concept #'concept-test--goto-end-of-concept)
          (concept-find-relationship-block-extent
           (lambda (&optional _positions) (concept-test--block-extent))))
       ,@body)))

;;; Pure scoring ------------------------------------------------------------

(ert-deftest concept-test-pick-by-coverage ()
  (let ((cands '(("a" . 5) ("a-b" . 4) ("a-b-c" . 2) ("a-b-c-d" . 1))))
    (should (equal (concept--pick-by-coverage cands 1.0) "a"))
    (should (equal (concept--pick-by-coverage cands 0.8) "a-b"))
    (should (equal (concept--pick-by-coverage cands 0.4) "a-b-c"))
    ;; The count-1 candidate is never eligible, however low the coverage.
    (should (equal (concept--pick-by-coverage cands 0.1) "a-b-c"))))

(ert-deftest concept-test-pick-ignores-unshared ()
  (should (null (concept--pick-by-coverage '(("x" . 1) ("y-z" . 1)) 0.5)))
  (should (equal (concept--pick-by-coverage '(("x" . 2) ("long-one" . 1)) 0.0)
                 "x"))
  (should (null (concept--pick-by-coverage nil 1.0))))

(ert-deftest concept-test-format-coverage ()
  (should (equal (concept--format-coverage 1.0) "1.0"))
  (should (equal (concept--format-coverage 0.8) "0.8"))
  (should (equal (concept--format-coverage 0.5) "0.5"))
  (should (equal (concept--format-coverage 0.4) "0.4"))
  (should (equal (concept--format-coverage 0.3333) "0.33"))
  (should (equal (concept--format-coverage 0.666) "0.67")))

(ert-deftest concept-test-join-english ()
  (should (equal (concept--join-english '("a")) "a"))
  (should (equal (concept--join-english '("a" "b")) "a and b"))
  (should (equal (concept--join-english '("a" "b" "c")) "a, b, and c")))

;;; Candidate tables --------------------------------------------------------

(ert-deftest concept-test-focus-name-votes-as-a-whole ()
  (concept-test--with-block concept-test--review-block
    (let ((tbl (concept--affix-candidates (concept--include-entries) 'suffix)))
      (should (= 3 (cdr (assoc "code-review-tools" tbl))))
      (should (= 3 (cdr (assoc "review-tools" tbl))))
      (should (= 3 (cdr (assoc "tools" tbl)))))))

(ert-deftest concept-test-review-suffix-picks-longest ()
  (concept-test--with-block concept-test--review-block
    (let ((concept-preferred-affix-coverage 1.0))
      (should (equal (concept--include-shared-affix
                      (concept--include-entries) 'suffix)
                     "code-review-tools")))))

(ert-deftest concept-test-review-suffix-has-one-transition ()
  (concept-test--with-block concept-test--review-block
    (let ((tr (concept--affix-transitions
               (concept--affix-candidates (concept--include-entries) 'suffix))))
      (should (= 1 (length tr)))
      (should (equal (cdr (car tr)) "code-review-tools")))))

(ert-deftest concept-test-review-prefix-nothing-shared ()
  (concept-test--with-block concept-test--review-block
    (should (null (concept--include-shared-affix
                   (concept--include-entries) 'prefix)))
    (should-error (concept-replace-shared-prefix) :type 'user-error)
    (should-error (concept-describe-shared-prefix) :type 'user-error)))

;;; Coverage thresholds -----------------------------------------------------

(ert-deftest concept-test-mu4e-prefix-thresholds ()
  (concept-test--with-block concept-test--mu4e-block
    (let ((entries (concept--include-entries)))
      (let ((concept-preferred-affix-coverage 1.0))
        (should (equal (concept--include-shared-affix entries 'prefix) "mu4e")))
      (let ((concept-preferred-affix-coverage 0.8))
        (should (equal (concept--include-shared-affix entries 'prefix)
                       "mu4e-context")))
      (let ((concept-preferred-affix-coverage 0.4))
        (should (equal (concept--include-shared-affix entries 'prefix)
                       "mu4e-context-minor-mode"))))))

(ert-deftest concept-test-mu4e-prefix-transitions ()
  (concept-test--with-block concept-test--mu4e-block
    (let ((tr (concept--affix-transitions
               (concept--affix-candidates (concept--include-entries) 'prefix))))
      (should (equal (mapcar #'cdr tr)
                     '("mu4e" "mu4e-context" "mu4e-context-minor-mode")))
      (should (< (abs (- (car (car tr)) 1.0)) 1e-6))
      (should (< (abs (- (car (cadr tr)) 0.8)) 1e-6))
      (should (< (abs (- (car (caddr tr)) 0.4)) 1e-6)))))

(ert-deftest concept-test-mu4e-suffix-transitions ()
  (concept-test--with-block concept-test--mu4e-block
    (let ((tr (concept--affix-transitions
               (concept--affix-candidates (concept--include-entries) 'suffix))))
      (should (equal (mapcar #'cdr tr) '("variables" "hook-variables")))
      (should (< (abs (- (car (car tr)) 1.0)) 1e-6))
      (should (< (abs (- (car (cadr tr)) (/ 2.0 6.0))) 1e-6)))))

;;; Block walking -----------------------------------------------------------

(ert-deftest concept-test-include-entries-only ()
  (concept-test--with-block concept-test--two-group-block
    (let ((entries (concept--include-entries)))
      (should (equal (mapcar #'car entries)
                     '("bigger-concepts" "littler-concepts")))
      (dolist (e entries)
        (should (equal (buffer-substring-no-properties (nth 1 e) (nth 2 e))
                       (nth 0 e)))))))

(ert-deftest concept-test-no-include-group-errors ()
  (concept-test--with-block concept-test--no-include-block
    (should (null (concept--include-entries)))
    (should-error (concept-replace-shared-suffix) :type 'user-error)
    (should-error (concept-describe-shared-suffix) :type 'user-error)))

;;; Commit ------------------------------------------------------------------

(ert-deftest concept-test-replace-suffix-commits ()
  (concept-test--with-block concept-test--review-block
    (concept-test--with-overrides
        ((read-from-minibuffer (lambda (&rest _) "checks")))
      (concept-replace-shared-suffix))
    (should (equal (buffer-string)
                   (concat "~ checks\n"
                           "| :include\n"
                           "| local-checks\n"
                           "| remote-checks\n")))))

(ert-deftest concept-test-replace-prefix-commits ()
  (concept-test--with-block concept-test--tools-block
    (concept-test--with-overrides
        ((read-from-minibuffer (lambda (&rest _) "widgets")))
      (concept-replace-shared-prefix))
    (should (equal (buffer-string)
                   (concat "~ widgets\n"
                           "| :include\n"
                           "| widgets-a\n"
                           "| widgets-b\n")))))

(ert-deftest concept-test-replace-suffix-leaves-have-group ()
  (concept-test--with-block concept-test--two-group-block
    (concept-test--with-overrides
        ((read-from-minibuffer (lambda (&rest _) "notions")))
      (concept-replace-shared-suffix))
    (should (equal (buffer-string)
                   (concat "~ notions\n"
                           "| :include\n"
                           "| bigger-notions\n"
                           "| littler-notions\n"
                           "| :have\n"
                           "| meanings\n")))))

(ert-deftest concept-test-single-site-errors ()
  (concept-test--with-block concept-test--tools-block
    (concept-test--with-overrides
        ((concept--affix-sites (lambda (&rest _) (list (list 3 8 nil)))))
      (should-error (concept-replace-shared-prefix) :type 'user-error))))

;;; Describe message --------------------------------------------------------

(ert-deftest concept-test-describe-message ()
  (concept-test--with-block concept-test--mu4e-block
    (let (msg)
      (concept-test--with-overrides
          ((message (lambda (fmt &rest args) (setq msg (apply #'format fmt args)))))
        (concept-describe-shared-suffix))
      (should (string-match-p
               "Suffix transitions at 1\\.0 (variables) and 0\\.33 (hook-variables)\\."
               msg)))))

(provide 'concept-shared-affix-test)
;;; concept-shared-affix-test.el ends here
