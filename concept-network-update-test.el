;;; concept-map-network-update-test.el --- ERT tests for concept-mode network updates -*- lexical-binding: t; -*-

;;; Commentary:
;; Exercise incremental network update logic against a quadrant graph.
;;
;; Fixture line numbers (see `concept-test--quadrants'):
;;
;;   1  ~ quadrants                  7  ~ quadrant-borders
;;   3  | alpha-quadrants            9  | alpha-quadrant-borders
;;   4  | beta-quadrants            10  | beta-quadrant-borders
;;   5  | gamma-quadrants           11  | gamma-quadrant-borders
;;   6  | delta-quadrants           12  | delta-quadrant-borders
;;  13  ~ alpha-quadrant-borders
;;  15  | alpha-beta-quadrant-borders
;;  16  | alpha-delta-quadrant-borders
;;  17  ~ beta-quadrant-borders
;;  19  | alpha-beta-quadrant-borders
;;  20  | beta-gamma-quadrant-borders
;;  21  ~ gamma-quadrant-borders
;;  23  | beta-gamma-quadrant-borders
;;  24  | gamma-delta-quadrant-borders
;;  25  ~ delta-quadrant-borders
;;  27  | alpha-delta-quadrant-borders
;;  28  | gamma-delta-quadrant-borders
;;
;; The fixture reuses data concepts as later focus concepts and shares
;; children across two parents ("alpha-beta-quadrant-borders" is a child of
;; both alpha-quadrant-borders and beta-quadrant-borders), so per-parent edge
;; counts cannot be confused with a simple child tally. Note that skipped
;; line numbers above (2, 8, 14, ...) correspond strictly to `| :include'
;; relationships.
;;
;; Tests marked `:expected-result :failed' document bugs in the current
;; implementation; drop the marker once the code is fixed.
;;
;; Run with: M-x ert-run-tests-batch-and-exit RET ^concept-test- RET

;;; Code:

(require 'ert)
(require 'diff)

;; Fallbacks so this file loads even if the package is not yet loaded.
(unless (fboundp 'concept-mode)
  (define-derived-mode concept-mode outline-mode "Concept"))

(unless (fboundp 'concept-map-snapshot-mode)
  (define-derived-mode concept-map-snapshot-mode special-mode "Concept-Snapshot"))

(defvar concept-map-network-edge-counts)
(defvar concept-map-network-graph)
(defvar concept-map-snapshot-buffer)
(defvar concept-map-concept-buffer)
(defvar concept-map-snapshot-diff-buffer)
(defvar concept-map-network-relationship-regexp)
(defvar concept-map-network-is-stale)
(defvar concept-map-should-update-stale-network)
(defvar concept-map--network-update-timer)
(defvar concept-map-idle-network-update-timer)
(defvar concept-map-wait-time-before-network-update)
(defvar concept-map-force-full-network-update)

;;; ---------------------------------------------------------------------------
;;; Fixture and helpers
;;; ---------------------------------------------------------------------------

(defconst concept-test--quadrants
  "~ quadrants
| :include
| alpha-quadrants
| beta-quadrants
| gamma-quadrants
| delta-quadrants
~ quadrant-borders
| :include
| alpha-quadrant-borders
| beta-quadrant-borders
| gamma-quadrant-borders
| delta-quadrant-borders
~ alpha-quadrant-borders
| :include
| alpha-beta-quadrant-borders
| alpha-delta-quadrant-borders
~ beta-quadrant-borders
| :include
| alpha-beta-quadrant-borders
| beta-gamma-quadrant-borders
~ gamma-quadrant-borders
| :include
| beta-gamma-quadrant-borders
| gamma-delta-quadrant-borders
~ delta-quadrant-borders
| :include
| alpha-delta-quadrant-borders
| gamma-delta-quadrant-borders
"
  "Six-block relationship fixture with 16 edges.")

(defun concept-test--counts-alist (triples)
  "Turn TRIPLES, a list of (PARENT CHILD COUNT), into a sorted alist."
  (let (entries)
    (dolist (triple triples)
      (push (cons (cons (nth 0 triple) (nth 1 triple))
                  (nth 2 triple))
            entries))
    (sort entries
          (lambda (a b)
            (string< (format "%S" (car a))
                     (format "%S" (car b)))))))

(defun concept-test--expected-quadrant-counts ()
  "Return the expected edge-count alist for `concept-test--quadrants'."
  (concept-test--counts-alist
   '(("quadrants" "alpha-quadrants" 1)
     ("quadrants" "beta-quadrants" 1)
     ("quadrants" "gamma-quadrants" 1)
     ("quadrants" "delta-quadrants" 1)
     ("quadrant-borders" "alpha-quadrant-borders" 1)
     ("quadrant-borders" "beta-quadrant-borders" 1)
     ("quadrant-borders" "gamma-quadrant-borders" 1)
     ("quadrant-borders" "delta-quadrant-borders" 1)
     ("alpha-quadrant-borders" "alpha-beta-quadrant-borders" 1)
     ("alpha-quadrant-borders" "alpha-delta-quadrant-borders" 1)
     ("beta-quadrant-borders" "alpha-beta-quadrant-borders" 1)
     ("beta-quadrant-borders" "beta-gamma-quadrant-borders" 1)
     ("gamma-quadrant-borders" "beta-gamma-quadrant-borders" 1)
     ("gamma-quadrant-borders" "gamma-delta-quadrant-borders" 1)
     ("delta-quadrant-borders" "alpha-delta-quadrant-borders" 1)
     ("delta-quadrant-borders" "gamma-delta-quadrant-borders" 1))))

(defun concept-test--make-buffer (contents)
  "Return a fresh concept-mode buffer containing CONTENTS and no hooks."
  (let ((buffer (generate-new-buffer "concept-test-map")))
    (with-current-buffer buffer
      (insert contents)
      (goto-char (point-min))
      (concept-mode)
      (when (fboundp 'concept-map--tear-down-network-updating-hooks)
        (concept-map--tear-down-network-updating-hooks))
      (when (timerp concept-map-idle-network-update-timer)
        (cancel-timer concept-map-idle-network-update-timer))
      (when (timerp concept-map--network-update-timer)
        (cancel-timer concept-map--network-update-timer))
      (setq-local outline-regexp "^~")
      (setq-local concept-map-network-relationship-regexp ".")
      (setq-local concept-map-network-edge-counts (make-hash-table :test #'equal))
      (setq-local concept-map-network-graph nil)
      (setq-local concept-map-snapshot-buffer nil)
      (setq-local concept-map-concept-buffer buffer)
      (setq-local concept-map-snapshot-diff-buffer nil)
      (setq-local concept-map-network-is-stale nil)
      (setq-local concept-map-should-update-stale-network t)
      (setq-local concept-map--network-update-timer nil)
      (setq-local concept-map-idle-network-update-timer nil))
    buffer))

(defun concept-test--cleanup (buffer)
  "Kill BUFFER, its snapshot/diff buffers and any timers."
  (when (buffer-live-p buffer)
    (dolist (child (list (ignore-errors
                           (buffer-local-value 'concept-map-snapshot-buffer buffer))
                         (ignore-errors
                           (buffer-local-value 'concept-map-snapshot-diff-buffer buffer))))
      (when (and (buffer-live-p child) (not (eq child buffer)))
        (kill-buffer child)))
    (dolist (timer (list (ignore-errors
                           (buffer-local-value 'concept-map--network-update-timer buffer))
                         (ignore-errors
                           (buffer-local-value 'concept-map-idle-network-update-timer buffer))))
      (when (timerp timer)
        (cancel-timer timer)))
    (kill-buffer buffer)))

(defun concept-test--use-dot-regexp (buffer)
  "Set the relationship regexp to \".\" in BUFFER and its snapshot.
Counting code reads the regexp from whichever buffer is current: source
for counts, snapshot for decrements."
  (with-current-buffer buffer
    (setq-local concept-map-network-relationship-regexp "."))
  (let ((snapshot (buffer-local-value 'concept-map-snapshot-buffer buffer)))
    (when (buffer-live-p snapshot)
      (with-current-buffer snapshot
        (setq-local concept-map-network-relationship-regexp ".")))))

(defmacro concept-test--with-stub (function replacement &rest body)
  "Run BODY with FUNCTION temporarily redefined as REPLACEMENT.
FUNCTION is an unquoted symbol.  REPLACEMENT evaluates to the new
function value."
  (declare (indent 2))
  (let ((saved (make-symbol "saved-function")))
    `(let ((,saved (symbol-function ',function)))
       (unwind-protect
           (progn
             (fset ',function ,replacement)
             ,@body)
         (fset ',function ,saved)))))

(defmacro concept-test--with-map (variable contents &rest body)
  "Run BODY in a fresh concept-mode buffer holding CONTENTS.
VARIABLE is bound to that buffer; it is killed afterwards together
with its snapshot and diff buffers."
  (declare (indent 2))
  `(let ((,variable (concept-test--make-buffer ,contents)))
     (unwind-protect
         (with-current-buffer ,variable
           ,@body)
       (concept-test--cleanup ,variable))))

(defun concept-test--edge-counts (buffer)
  "Return a sorted alist of (KEY . COUNT) for BUFFER."
  (with-current-buffer buffer
    (let (entries)
      (maphash (lambda (key count) (push (cons key count) entries))
               concept-map-network-edge-counts)
      (sort entries
            (lambda (a b)
              (string< (format "%S" (car a))
                       (format "%S" (car b))))))))

(defun concept-test--sorted-children (buffer parent)
  "Return PARENT's adjacency list in BUFFER as a sorted list."
  (with-current-buffer buffer
    (sort (copy-sequence (gethash parent concept-map-network-graph)) #'string<)))

(defun concept-test--full-update (buffer)
  "Run a full network update in BUFFER with the grammar check stubbed."
  (with-current-buffer buffer
    (concept-test--with-stub concept-map-grammar-parses-p (lambda () t)
      (concept-map-make-full-network-update)))
  (concept-test--use-dot-regexp buffer)
  buffer)

(defun concept-test--fresh-edge-counts (contents)
  "Compute full edge counts for CONTENTS in a throwaway buffer."
  (let ((buffer (concept-test--make-buffer contents)))
    (unwind-protect
        (progn
          (concept-test--full-update buffer)
          (concept-test--edge-counts buffer))
      (concept-test--cleanup buffer))))

;;; ---------------------------------------------------------------------------
;;; Classification and edge-count primitives
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-classification-of-quadrant-blocks ()
  (concept-test--with-map buffer concept-test--quadrants
    (goto-char (point-min))
    (should (concept-on-focus-line))
    (should (equal (concept-current-concept) "quadrants"))
    (should (concept-in-relationship-block))
    (forward-line 1)                                 ; line 2: | :include
    (should (concept-on-relationship-line))
    (should (equal (concept-get-relationship) "include"))
    (forward-line 1)                                 ; line 3: | alpha-quadrants
    (should (concept-on-data-line))
    (should (concept-on-data-concept-line))
    (should (equal (concept-current-concept) "alpha-quadrants"))
    (should (equal (concept-current-focus) "quadrants"))
    (should (equal (concept-current-relationship) "include"))))

(ert-deftest concept-test-edge-counts-key ()
  (should (equal (concept-map-network-edge-counts-key
                  "quadrants" "alpha-quadrants")
                 '("quadrants" . "alpha-quadrants"))))

(ert-deftest concept-test-adjust-edge-count-arithmetic ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-map-network-adjust-edge-count "quadrants" "alpha-quadrants" 1)
    (should (= 1 (gethash (cons "quadrants" "alpha-quadrants")
                          concept-map-network-edge-counts)))
    (concept-map-network-adjust-edge-count "quadrants" "alpha-quadrants" 1)
    (should (= 2 (gethash (cons "quadrants" "alpha-quadrants")
                          concept-map-network-edge-counts)))
    (concept-map-network-adjust-edge-count "quadrants" "alpha-quadrants" -1)
    (should (= 1 (gethash (cons "quadrants" "alpha-quadrants")
                          concept-map-network-edge-counts)))
    (concept-map-network-adjust-edge-count "quadrants" "alpha-quadrants" -1)
    (should-not (gethash (cons "quadrants" "alpha-quadrants")
                         concept-map-network-edge-counts))
    (should (zerop (hash-table-count concept-map-network-edge-counts)))))

(ert-deftest concept-test-adjust-from-snapshot-proxies-to-source ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (with-current-buffer concept-map-snapshot-buffer
      (concept-map-network-adjust-edge-count "quadrants" "alpha-quadrants" 1))
    (should (= 2 (gethash (cons "quadrants" "alpha-quadrants")
                          concept-map-network-edge-counts)))))

(ert-deftest concept-test-make-network-from-edge-counts ()
  (concept-test--with-map buffer concept-test--quadrants
    (let ((counts (make-hash-table :test #'equal)))
      (puthash (cons "quadrants" "alpha-quadrants") 3 counts)
      (puthash (cons "quadrants" "beta-quadrants") 1 counts)
      (puthash (cons "quadrant-borders" "alpha-quadrant-borders") 1 counts)
      (setq-local concept-map-network-edge-counts counts)
      (concept-map-make-network-from-edge-counts)
      (should (equal (concept-test--sorted-children buffer "quadrants")
                     '("alpha-quadrants" "beta-quadrants")))
      (should (equal (concept-test--sorted-children buffer "quadrant-borders")
                     '("alpha-quadrant-borders")))
      (should-not (gethash "alpha-quadrant-borders"
                           concept-map-network-graph)))))

;;; ---------------------------------------------------------------------------
;;; Counting and full updates
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-count-relationship-network-edges ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-map--take-buffer-snapshot)
    (concept-test--use-dot-regexp buffer)
    (concept-map-count-relationship-network-edges t)
    (should (equal (concept-test--edge-counts buffer)
                   (concept-test--expected-quadrant-counts)))))

(ert-deftest concept-test-count-respects-relationship-regexp ()
  (concept-test--with-map buffer concept-test--quadrants
    (setq-local concept-map-network-relationship-regexp "include")
    (concept-map-count-relationship-network-edges t)
    (should (= 16 (hash-table-count concept-map-network-edge-counts)))
    (setq-local concept-map-network-relationship-regexp "excludes")
    (concept-map-count-relationship-network-edges t)
    (should (zerop (hash-table-count concept-map-network-edge-counts)))))

(ert-deftest concept-test-full-update-populates-state ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (should (hash-table-p concept-map-network-graph))
    (should (equal (concept-test--sorted-children buffer "quadrants")
                   '("alpha-quadrants" "beta-quadrants"
                     "delta-quadrants" "gamma-quadrants")))
    (should (equal (concept-test--sorted-children buffer "alpha-quadrant-borders")
                   '("alpha-beta-quadrant-borders"
                     "alpha-delta-quadrant-borders")))
    (should (equal (concept-test--edge-counts buffer)
                   (concept-test--expected-quadrant-counts)))
    (should (buffer-live-p concept-map-snapshot-buffer))
    (should-not concept-map-network-is-stale)
    (with-current-buffer concept-map-snapshot-buffer
      (should (equal (buffer-string) concept-test--quadrants)))))

(ert-deftest concept-test-full-update-rejects-invalid-grammar ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--with-stub concept-map-grammar-parses-p (lambda () nil)
      (should-error (concept-map-make-full-network-update)
                    :type 'user-error))))

(ert-deftest concept-test-grammar-parses-quadrant-map ()
  (skip-unless (require 'peg nil t))
  (concept-test--with-map buffer concept-test--quadrants
    (should (concept-map-grammar-parses-p))))

;;; ---------------------------------------------------------------------------
;;; Diff line number helpers (synthetic unified diff)
;;; ---------------------------------------------------------------------------

(defun concept-test--diff-buffer (contents)
  "Return a diff-mode buffer containing CONTENTS."
  (let ((buffer (generate-new-buffer "concept-test-diff")))
    (with-current-buffer buffer
      (insert contents)
      (goto-char (point-min))
      (diff-mode))
    buffer))

(ert-deftest concept-test-diff-line-number-in-source ()
  (let ((buffer (concept-test--diff-buffer
                 "--- snapshot
+++ source
@@ -1,7 +1,8 @@
 ~ quadrants
 | :include
 | alpha-quadrants
 | beta-quadrants
 | gamma-quadrants
 | delta-quadrants
+| epsilon-quadrants
 ~ quadrant-borders
")))
    (unwind-protect
        (with-current-buffer buffer
          (goto-char (point-min))
          (forward-line 9)                        ; line 10: "+| epsilon-quadrants"
          (should (= 7 (concept-diff--find-line-number-in-source))))
      (kill-buffer buffer))))

(ert-deftest concept-test-diff-line-number-in-snapshot ()
  (let ((buffer (concept-test--diff-buffer
                 "--- snapshot
+++ source
@@ -13,4 +13,3 @@
 ~ alpha-quadrant-borders
 | :include
 | alpha-beta-quadrant-borders
-| alpha-delta-quadrant-borders
 ~ beta-quadrant-borders
")))
    (unwind-protect
        (with-current-buffer buffer
          (goto-char (point-min))
          (forward-line 6)                        ; line 7: "-| alpha-delta-..."
          (should (= 16 (concept-diff--find-line-number-in-snapshot))))
      (kill-buffer buffer))))

;;; ---------------------------------------------------------------------------
;;; changes-from-last-snapshot
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-changes-middle-add-lists-block-focus ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (goto-char (point-min))
    (forward-line 15)                                ; before line 16
    (insert "| alpha-gamma-quadrant-borders\n")
    (let ((changes (concept-map-changes-from-last-snapshot)))
      (should (equal (car changes) '(13)))
      (should (equal (cadr changes) '(13))))))

;;; ---------------------------------------------------------------------------
;;; Partial updates: compare counts against a fresh full count
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-partial-middle-add-matches-full ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (goto-char (point-min))
    (forward-line 15)
    (insert "| alpha-gamma-quadrant-borders\n")
    (let ((modified (buffer-string)))
      (setq-local concept-map-network-is-stale t)
      (concept-map-make-partial-network-update nil t)
      (should-not concept-map-network-is-stale)
      (should (equal (concept-test--edge-counts buffer)
                     (concept-test--fresh-edge-counts modified)))
      (should (= 1 (gethash (cons "alpha-quadrant-borders"
                                  "alpha-gamma-quadrant-borders")
                            concept-map-network-edge-counts)))
      (with-current-buffer concept-map-snapshot-buffer
        (should (equal (buffer-string) modified))))))

(ert-deftest concept-test-partial-deletion-matches-full ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (goto-char (point-min))
    (forward-line 14)                                ; line 15: | alpha-beta-quadrant-borders
    (delete-region (point) (progn (forward-line 1) (point)))
    (let ((modified (buffer-string)))
      (setq-local concept-map-network-is-stale t)
      (concept-map-make-partial-network-update nil t)
      (should (equal (concept-test--edge-counts buffer)
                     (concept-test--fresh-edge-counts modified)))
      (should-not (gethash (cons "alpha-quadrant-borders"
                                 "alpha-beta-quadrant-borders")
                           concept-map-network-edge-counts))
      (should (= 1 (gethash (cons "alpha-quadrant-borders"
                                  "alpha-delta-quadrant-borders")
                            concept-map-network-edge-counts)))
      (should (= 1 (gethash (cons "beta-quadrant-borders"
                                  "alpha-beta-quadrant-borders")
                            concept-map-network-edge-counts))))))

(ert-deftest concept-test-partial-end-of-block-add-matches-full ()
  :expected-result :failed
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (goto-char (point-min))
    (forward-line 6)                                 ; before "~ quadrant-borders"
    (insert "| epsilon-quadrants\n")
    (let ((modified (buffer-string)))
      (setq-local concept-map-network-is-stale t)
      (concept-map-make-partial-network-update nil t)
      (should (equal (concept-test--edge-counts buffer)
                     (concept-test--fresh-edge-counts modified))))))

(ert-deftest concept-test-partial-block-add-at-buffer-start ()
  :expected-result :failed
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (goto-char (point-min))
    (insert "~ zero-quadrant\n| :include\n| alpha-zero-quadrant\n")
    (let ((modified (buffer-string)))
      (setq-local concept-map-network-is-stale t)
      (concept-map-make-partial-network-update nil t)
      (should (equal (concept-test--edge-counts buffer)
                     (concept-test--fresh-edge-counts modified))))))

;;; ---------------------------------------------------------------------------
;;; Dispatch and fallback
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-update-network-falls-back-to-full ()
  :expected-result :failed
  (concept-test--with-map buffer concept-test--quadrants
    (let (full-called)
      (concept-test--with-stub concept-map-make-full-network-update
          (lambda () (setq full-called t))
        (concept-test--with-stub concept-map-make-partial-network-update
            (lambda (&rest _) nil)
          (concept-test--with-stub concept-map-can-do-partial-network-update-p
              (lambda (&optional _) t)
            (concept-map-update-network nil nil t))))
      (should full-called))))

;;; ---------------------------------------------------------------------------
;;; Hooks and staleness
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-after-change-stale-when-snapshot-missing ()
  (concept-test--with-map buffer concept-test--quadrants
    (setq-local concept-map-snapshot-buffer nil)
    (setq-local concept-map-network-is-stale nil)
    (concept-map--after-change)
    (should concept-map-network-is-stale)))

(ert-deftest concept-test-after-change-delegates-to-predicate ()
  (concept-test--with-map buffer concept-test--quadrants
    (let ((snapshot (generate-new-buffer "concept-test-snapshot")))
      (unwind-protect
          (progn
            (setq-local concept-map-snapshot-buffer snapshot)
            (setq-local concept-map-network-is-stale t)
            (concept-test--with-stub concept-map--relationship-block-changed-p
                (lambda () nil)
              (concept-map--after-change))
            (should-not concept-map-network-is-stale)
            (concept-test--with-stub concept-map--relationship-block-changed-p
                (lambda () t)
              (concept-map--after-change))
            (should concept-map-network-is-stale))
        (kill-buffer snapshot)))))

(ert-deftest concept-test-after-change-does-not-run-diff-per-edit ()
  :expected-result :failed
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (let (diff-calls)
      (concept-test--with-stub diff-no-select
          (lambda (&rest _)
            (setq diff-calls (1+ (or diff-calls 0)))
            nil)
        (goto-char (point-max))
        (insert "| epsilon-quadrants\n")
        (concept-map--after-change))
      (should (null diff-calls)))))

(ert-deftest concept-test-post-command-marks-stale-until-graph-complete ()
  (concept-test--with-map buffer concept-test--quadrants
    (setq-local concept-map-network-graph nil)
    (setq-local concept-map-network-is-stale nil)
    (concept-map--post-command)
    (should concept-map-network-is-stale)
    (concept-test--full-update buffer)
    (setq-local concept-map-network-is-stale nil)
    (concept-map--post-command)
    (should-not concept-map-network-is-stale)))

(ert-deftest concept-test-after-save-schedules-when-stale ()
  (concept-test--with-map buffer concept-test--quadrants
    (let (scheduled)
      (concept-test--with-stub concept-map--schedule-network-update
          (lambda () (setq scheduled t))
        (setq-local concept-map-network-is-stale t)
        (concept-map--after-save)
        (should scheduled)
        (setq scheduled nil)
        (setq-local concept-map-network-is-stale nil)
        (concept-map--after-save)
        (should-not scheduled)
        (setq-local concept-map-network-is-stale t)
        (concept-test--with-stub concept-map--schedule-network-update
            (lambda () (setq scheduled t))
          (setq-local concept-map-should-update-stale-network nil)
          (concept-map--after-save)
          (should-not scheduled))))))

(ert-deftest concept-test-long-idle-schedule-gate ()
  (concept-test--with-map buffer concept-test--quadrants
    (let (scheduled)
      (concept-test--with-stub concept-map--schedule-network-update
          (lambda () (setq scheduled t))
        (setq-local concept-map-network-is-stale t)
        (set-buffer-modified-p t)
        (concept-map--schedule-network-update-after-long-idle)
        (should-not scheduled)
        (set-buffer-modified-p nil)
        (concept-map--schedule-network-update-after-long-idle)
        (should scheduled)
        (setq scheduled nil)
        (setq-local concept-map-should-update-stale-network nil)
        (concept-map--schedule-network-update-after-long-idle)
        (should-not scheduled)))))

(ert-deftest concept-test-hooks-installed-and-removed ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-map--setup-network-updating-hooks)
    (should (memq 'concept-map--after-change after-change-functions))
    (should (memq 'concept-map--post-command post-command-hook))
    (should (memq 'concept-map--after-save after-save-hook))
    (should (memq 'concept-map--cancel-network-update-timer kill-buffer-hook))
    (should (memq 'concept-map--kill-snapshot-and-diff-buffer kill-buffer-hook))
    (should (memq 'concept-map--cancel-network-update-after-long-idle-timer
                  kill-buffer-hook))
    (concept-map--tear-down-network-updating-hooks)
    (should-not (memq 'concept-map--after-change after-change-functions))
    (should-not (memq 'concept-map--post-command post-command-hook))
    (should-not (memq 'concept-map--after-save after-save-hook))
    (should-not (memq 'concept-map--cancel-network-update-timer kill-buffer-hook))))

;;; ---------------------------------------------------------------------------
;;; Timers and scheduled updates
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-schedule-network-update-cancels-previous ()
  (concept-test--with-map buffer concept-test--quadrants
    (let ((old-timer (run-with-idle-timer 999 nil #'ignore))
          (new-timer (run-with-idle-timer 999 nil #'ignore))
          cancelled
          recorded-args)
      (unwind-protect
          (progn
            (setq-local concept-map--network-update-timer old-timer)
            (concept-test--with-stub cancel-timer
                (lambda (timer) (setq cancelled timer))
              (concept-test--with-stub run-with-idle-timer
                  (lambda (&rest arguments)
                    (setq recorded-args arguments)
                    new-timer)
                (concept-map--schedule-network-update)))
            (should (eq cancelled old-timer))
            (should (equal (nth 0 recorded-args)
                           concept-map-wait-time-before-network-update))
            (should (eq (nth 2 recorded-args)
                        #'concept-map--run-scheduled-network-update))
            (should (eq (nth 3 recorded-args) buffer))
            (should (eq concept-map--network-update-timer new-timer)))
        (cancel-timer old-timer)
        (cancel-timer new-timer)))))

(ert-deftest concept-test-scheduled-update-runs-full-when-graph-missing ()
  (concept-test--with-map buffer concept-test--quadrants
    (let ((timer (run-with-idle-timer 999 nil #'ignore))
          full-called)
      (unwind-protect
          (progn
            (setq-local concept-map--network-update-timer timer)
            (setq-local concept-map-network-graph nil)
            (concept-test--with-stub concept-map-grammar-parses-p
                (lambda () t)
              (concept-test--with-stub concept-map-make-full-network-update
                  (lambda () (setq full-called t))
                (concept-map--run-scheduled-network-update buffer)))
            (should full-called)
            (should-not concept-map--network-update-timer))
        (cancel-timer timer)))))

(ert-deftest concept-test-scheduled-update-runs-partial ()
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (setq-local concept-map-network-is-stale t)
    (let ((timer (run-with-idle-timer 999 nil #'ignore))
          update-args)
      (unwind-protect
          (progn
            (setq-local concept-map--network-update-timer timer)
            (concept-test--with-stub concept-map-grammar-parses-p
                (lambda () t)
              (concept-test--with-stub concept-map-update-network
                  (lambda (&rest arguments)
                    (setq update-args arguments))
                (concept-map--run-scheduled-network-update buffer)))
            (should (equal update-args '(nil nil t)))
            (should-not concept-map--network-update-timer))
        (cancel-timer timer)))))

(ert-deftest concept-test-scheduled-update-clears-timer-on-invalid-syntax ()
  :expected-result :failed
  (concept-test--with-map buffer concept-test--quadrants
    (let ((timer (run-with-idle-timer 999 nil #'ignore)))
      (unwind-protect
          (progn
            (setq-local concept-map--network-update-timer timer)
            (concept-test--with-stub concept-map-grammar-parses-p
                (lambda () nil)
              (concept-map--run-scheduled-network-update buffer))
            (should-not concept-map--network-update-timer))
        (cancel-timer timer)))))

(ert-deftest concept-test-scheduled-update-honors-buffer-local-flag ()
  :expected-result :failed
  (concept-test--with-map buffer concept-test--quadrants
    (let ((other-buffer (concept-test--make-buffer concept-test--quadrants))
          full-called)
      (unwind-protect
          (progn
            (setq-local concept-map-should-update-stale-network nil)
            (setq-local concept-map-network-graph nil)
            (with-current-buffer other-buffer
              (concept-test--with-stub concept-map-grammar-parses-p
                  (lambda () t)
                (concept-test--with-stub concept-map-make-full-network-update
                    (lambda () (setq full-called t))
                  (concept-map--run-scheduled-network-update buffer))))
            (should-not full-called))
        (concept-test--cleanup other-buffer)))))

;;; ---------------------------------------------------------------------------
;;; Buffer lifecycle and isolation
;;; ---------------------------------------------------------------------------

(ert-deftest concept-test-kill-buffer-kills-snapshot ()
  (let ((buffer (concept-test--make-buffer concept-test--quadrants))
        snapshot)
    (unwind-protect
        (progn
          (concept-test--full-update buffer)
          (setq snapshot (buffer-local-value 'concept-map-snapshot-buffer buffer))
          (with-current-buffer buffer
            (add-hook 'kill-buffer-hook
                      #'concept-map--kill-snapshot-and-diff-buffer
                      nil t))
          (kill-buffer buffer)
          (should-not (buffer-live-p snapshot)))
      (when (buffer-live-p buffer) (kill-buffer buffer))
      (when (buffer-live-p snapshot) (kill-buffer snapshot)))))

(ert-deftest concept-test-kill-buffer-cancels-timer ()
  (let ((buffer (concept-test--make-buffer concept-test--quadrants))
        (timer (run-with-idle-timer 999 nil #'ignore))
        cancelled)
    (unwind-protect
        (progn
          (with-current-buffer buffer
            (setq-local concept-map--network-update-timer timer)
            (add-hook 'kill-buffer-hook
                      #'concept-map--cancel-network-update-timer
                      nil t))
          (concept-test--with-stub cancel-timer
              (lambda (candidate) (setq cancelled candidate))
            (kill-buffer buffer))
          (should (eq cancelled timer)))
      (when (buffer-live-p buffer) (kill-buffer buffer))
      (cancel-timer timer))))

(ert-deftest concept-test-snapshot-buffers-are-per-map ()
  (let ((first (concept-test--make-buffer concept-test--quadrants))
        (second (concept-test--make-buffer "~ tiny\n| :include\n| alpha-tiny\n"))
        first-snapshot
        second-snapshot)
    (unwind-protect
        (progn
          (concept-test--full-update first)
          (concept-test--full-update second)
          (setq first-snapshot
                (buffer-local-value 'concept-map-snapshot-buffer first)
                second-snapshot
                (buffer-local-value 'concept-map-snapshot-buffer second))
          (should (buffer-live-p first-snapshot))
          (should (buffer-live-p second-snapshot))
          (should-not (eq first-snapshot second-snapshot))
          (with-current-buffer first-snapshot
            (should (string-match-p "alpha-quadrant-borders" (buffer-string))))
          (with-current-buffer second-snapshot
            (should (string-match-p "alpha-tiny" (buffer-string)))))
      (concept-test--cleanup first)
      (concept-test--cleanup second))))

;;; ---------------------------------------------------------------------------
;;; Realistic edits that push counts to 0 and 2
;;; ---------------------------------------------------------------------------

(defun concept-test--apply-partial-update (buffer)
  "Mark BUFFER stale and run the incremental update path."
  (with-current-buffer buffer
    (setq-local concept-map-network-is-stale t)
    (concept-map-make-partial-network-update nil t)))

(ert-deftest concept-test-partial-shared-child-removal-frees-twin ()
  "Removing alpha-beta-quadrant-borders from only `beta-quadrant-borders'
should drop that edge (1 → 0) without touching the twin under
`alpha-quadrant-borders'."
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (concept--goto-line 19)                 ; | alpha-beta-quadrant-borders
    (delete-region (point) (progn (forward-line 1) (point)))
    (concept-test--apply-partial-update buffer)
    (should-not (gethash (cons "beta-quadrant-borders"
                               "alpha-beta-quadrant-borders")
                         concept-map-network-edge-counts))
    (should (= 1 (gethash (cons "alpha-quadrant-borders"
                                "alpha-beta-quadrant-borders")
                          concept-map-network-edge-counts)))
    (should (equal (concept-test--edge-counts buffer)
                   (concept-test--fresh-edge-counts (buffer-string))))))

(ert-deftest concept-test-partial-duplicate-child-makes-count-2 ()
  "A repeated child line inside one block should double that edge (1 → 2)."
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (concept--goto-line 6)                  ; before | delta-quadrants
    (insert "| alpha-quadrants\n")
    (concept-test--apply-partial-update buffer)
    (should (= 2 (gethash (cons "quadrants" "alpha-quadrants")
                          concept-map-network-edge-counts)))
    (should (equal (concept-test--edge-counts buffer)
                   (concept-test--fresh-edge-counts (buffer-string))))))

(ert-deftest concept-test-partial-move-shared-child-between-parents ()
  "Moving alpha-beta-quadrant-borders from `beta-quadrant-borders' into
`quadrants' in one edit should remove one edge (1 → 0), add another
(0 → 1), and leave the untouched parents alone."
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (concept--goto-line 19)
    (delete-region (point) (progn (forward-line 1) (point)))
    (concept--goto-line 6)
    (insert "| alpha-beta-quadrant-borders\n")
    (concept-test--apply-partial-update buffer)
    (should (= 1 (gethash (cons "quadrants"
                                "alpha-beta-quadrant-borders")
                          concept-map-network-edge-counts)))
    (should-not (gethash (cons "beta-quadrant-borders"
                               "alpha-beta-quadrant-borders")
                         concept-map-network-edge-counts))
    (should (= 1 (gethash (cons "alpha-quadrant-borders"
                                "alpha-beta-quadrant-borders")
                          concept-map-network-edge-counts)))
    (should (equal (concept-test--edge-counts buffer)
                   (concept-test--fresh-edge-counts (buffer-string))))))

(ert-deftest concept-test-partial-focus-removal-merges-blocks ()
  "Deleting `~ beta-quadrant-borders' and its `| :include' folds its data
lines into the previous block.  `alpha-beta-quadrant-borders' then has
count 2 under `alpha-quadrant-borders', and `beta-gamma-quadrant-borders'
appears there with count 1, while the old `beta-quadrant-borders' edges
are gone."
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (concept--goto-line 17)                 ; ~ beta-quadrant-borders
    (delete-region (point) (progn (forward-line 2) (point)))
    (concept-test--apply-partial-update buffer)
    (should (= 2 (gethash (cons "alpha-quadrant-borders"
                                "alpha-beta-quadrant-borders")
                          concept-map-network-edge-counts)))
    (should (= 1 (gethash (cons "alpha-quadrant-borders"
                                "beta-gamma-quadrant-borders")
                          concept-map-network-edge-counts)))
    (should-not (gethash (cons "beta-quadrant-borders"
                               "alpha-beta-quadrant-borders")
                         concept-map-network-edge-counts))
    (should (equal (concept-test--edge-counts buffer)
                   (concept-test--fresh-edge-counts (buffer-string))))))

(ert-deftest concept-test-partial-focus-rename-rekeys-edges ()
  "Renaming a focus line moves its outgoing edge keys."
  (concept-test--with-map buffer concept-test--quadrants
    (concept-test--full-update buffer)
    (concept--goto-line 17)
    (re-search-forward "beta-quadrant-borders")
    (replace-match "beta-quadrant-rims")
    (concept-test--apply-partial-update buffer)
    (should-not (gethash (cons "beta-quadrant-borders"
                               "alpha-beta-quadrant-borders")
                         concept-map-network-edge-counts))
    (should (= 1 (gethash (cons "beta-quadrant-rims"
                                "alpha-beta-quadrant-borders")
                          concept-map-network-edge-counts)))
    (should (equal (concept-test--edge-counts buffer)
                   (concept-test--fresh-edge-counts (buffer-string))))))

(ert-deftest concept-test-count-duplicate-lines-baseline ()
  "Sanity check for a full count of an already-duplicated buffer."
  (let ((buffer (concept-test--make-buffer concept-test--quadrants)))
    (unwind-protect
        (progn
          (with-current-buffer buffer
            (concept--goto-line 6)
            (insert "| alpha-quadrants\n")
            (concept-test--full-update buffer))
          (should (= 2 (buffer-local-value 'concept-map-network-edge-counts
                                           buffer)
                      (gethash (cons "quadrants" "alpha-quadrants")
                               (buffer-local-value
                                'concept-map-network-edge-counts buffer)))))
      (concept-test--cleanup buffer))))

(provide 'concept-map-network-tests)
;;; concept-map-network-update-test.el ends here
