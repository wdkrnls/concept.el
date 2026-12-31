;;; concept.el --- Plain-text conceptual knowledge editor for Emacs -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Free Software Foundation, Inc.

;; Author: Kyle Andrews <kyle.c.andrews@gmail.com>, Protesilaos <info@protesilaos.com>
;; Maintainer: Kyle Andrews <kyle.c.andrews@gmail.com>
;; URL: https://github.com/wdkrnls/concept.el
;; Version: 0.1.0
;; Package-Requires: ((emacs  "30.1")
;;                    (consult "3.6"))

;; This file is NOT part of GNU Emacs.

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; `concept.el' provides a plain-text conceptual knowledge editor for Emacs. In
;; short, it allows users to construct concept maps. The theory of concept
;; mapping it builds on top of is based on ideas from the psychologists David
;; Ausibel and Joseph D. Novak. The latter building on top of the former's work
;; studying how best students can learn for understanding, as opposed to for
;; memorization: what they call 'Meaningful Learning'. Novak, in particular,
;; focused much of his research in educational psychology on exploring how David
;; Ausibel's ideas pertained to concept maps. He along with Gowin further
;; investigated how concept maps fit wholistically into the overall educational
;; process of learning a mathematical, technical or scientific
;; discipline. Together with what he calls a "Vee" diagram, concept maps form
;; the backbone of the verbal component of learning for understanding and
;; mastery.
;;
;; Novak-style concept maps can be concstructed using the non-free program
;; `cmaptools' (https://cmap.ihmc.us/cmaptools/) his team developed. Maps
;; created by `cmaptools' and similar graphics-first editors focus exclusively
;; on developing visualizable summaries of the relationships between high level
;; abstract concepts. The details which invite concept formation in the first
;; place are left off the map.
;;
;; In Novak's conception of concept mapping, their use is limited to the
;; reflective and consolidation period of learning after consuming standard
;; educational materials including what Dr. Ausibel calls 'Advanced Organizers'
;; which teach students new material in a way that relates it as tightly as
;; possible with what the target audience already knows.
;;
;; Note that the authors of `concept.el' have never used `cmaptools'. We are
;; basing our assessment of it entirely off of the pictures we have seen of
;; concept maps produced by that software as well as the description of the
;; concept maps included in Novak's books and papers such as "Learning how to
;; Learn" (published in 1984).
;;
;; `concept.el' assumes a far wider role for concept maps that what most concept
;; map editors aspire to achieve. It sees concept mapping as more of an
;; ontological engineering project. It expects that concept maps will naturally
;; become far larger and more comprehensive over time than what can feasibly be
;; shown in a single diagram. This is quite natural. No collection of useful
;; concepts is an island. All such concepts are deeply related to each other at
;; some level. This package is designed to help the concept mapper
;; systematically discover those relationships.
;;
;; It aims to keep concept maps tied to the concrete pieces of knowledge from
;; which we can infer their existence. The core design philosophy of
;; `concept.el' keeps in mind that understanding usually happens fastest when
;; starting from the most abstract yet familiar or relatable idea, which is then
;; illustrated by moving to more and more concrete ideas. Less familiar but
;; often more abstract ideas can really only be easily grasped when their more
;; specific instances are illustrated by many reference to many examples
;; described at a high level within the concept map along with greater depth
;; beyond it. Therefore, ideas are seen as a pairing of conceptual relationship
;; blocks and expository resource blocks. The more unfamiliar the idea, the more
;; adding additional resource blocks help concept mappers understand
;; them. Similarly, abstractly unrelatable ideas, are best understanding by
;; linking them fully with their less abstract descendants.
;;
;; Understanding is attained from this process of walking up and down these
;; hierarchies of abstractness. Learning for understanding is a necessarily
;; recursive and agglomerative process that must happen inside a human
;; mind. However, it doesn't have to be done solely by the human mind. As
;; concept maps grow in complexity, `concept.el' provides users with powerful
;; tools for supporting through them the assimilation, reflection, subsumption,
;; reorganization, and extension. There are many facilities provided by
;; `concept.el' for quickly adding new concepts, relating them to other
;; concepts, and grounding them in concrete facts along with explicit examples,
;; and external references.
;;
;; Over time concept maps can become enormous in scope. To keep concept maps
;; from growing unwieldy, there are many tools in the package for probing them
;; from within Emacs. In particular, `concept.el' provides powerful features for
;; searching through related ideas, but to understand them, the user needs a bit
;; of theory. Let's consider ideas actually are. What makes two ideas more or
;; less related?  Related ideas should have concepts in common, especially their
;; subjects (also called focus concepts), but also their objects (also called
;; data concepts) and the relationships shared between them. Think of an idea as
;; a paragraph, not just any paragraph, but a paragraph focused towards picking
;; out the most salient conceptual aspects relevant to the situation for which
;; the idea makes sense. `concept.el' provides two small query "languages" for
;; finding related ideas. These are presented through live previews via two
;; search interfaces built on top of `consult.el'
;; (https://github.com/minad/consult). These make it feasible during review to
;; quickly refresh yourself of all the notes you've made which match a query.
;;
;; The first query language builds up a list of substrings which should match
;; inside the set of concepts involved in the idea. The order doesn't
;; matter. What matters is whether the idea contains concepts with those
;; substrings. Each different substring is separated by a semicolon `;'. The
;; second query language is based on lists of subject~relationship~object
;; triples separated by a colon `:'. The triple syntax enables tighter, richer
;; queries, but their development is also necessarily more involved than with
;; the semicolon syntax. These features can be discovered by reading the source
;; code, below.
;;
;; Concept maps in `concept.el' hold ideas related to a single topic or field of
;; study and are placed in one large text file, usually with a `.map'
;; extension. This file follows a specific and regular text format. It contains
;; only plain text, but supports a rich interaction model including a
;; hyper-linking capability which already works for a wide variety of file
;; formats and which can be readily extended to handle more: both those that are
;; understood by Emacs, along with those that are not. Emacs has deep support
;; for interacting with and controlling external computational processes, and
;; leveraging that capability is well in-scope for this package.

;; The main goal people have in mind when creating concept maps is better
;; individual and collective understanding. For a better memory, the use of
;; spaced-repetition tools including hybrid ones like `gnosis.el'
;; (https://thanosapollo.org/projects/gnosis/) will be much more effective. It
;; is a simple matter to make references from your concept map to themata in
;; `org-mode' files. Similarly, it's feasible to make hyperlinks from your
;; `org-mode' files to your relevant concept maps. By this device, concept maps
;; may be readily composed with these other tools.
;;
;; From a cognitive point of view following Ausibel's theory, memorization is
;; not the goal of learning. Deep understanding and mastery are the goals, and
;; maximally meaningful learning is the fastest way to attain them. New
;; understanding comes from integrating new concepts in with old ones so that
;; both sets of concepts become more deeply understood. Concepts only integrate
;; with each other through the ideas which hold sets of conceptual relationships
;; that jointly leverage those concepts. Ideas are the benzene rings of
;; understanding. Sets of ideas relating to the same concepts form the overall
;; molecules of understanding. Ideas give resonance to the mind, beyond what the
;; overall conceptual relationship network holds. There are many layers to
;; understanding, and all of them are in scope for `concept.el'. However,
;; memorization is not in scope. Use another tool for that.
;;
;; Other kinds of data are relevant when naming more complicated concepts. In
;; general, names for concepts, as far as `concept.el' is concerned, have three
;; parts: categories, core concepts, and definitions. All three can be
;; manipulated computationally. Categories like `paper' in `paper-bags' can be
;; extended combinatorially. Bags can be paper bags or plastic bags. Paper bags
;; can be either white paper bags or brown paper bags. Of course, many such
;; colors are possible, and depending on the situation, more or fewer concepts
;; may be needed. In Alaska, the Inuit have many words for the various kinds of
;; snow, while in a tropical country which gets no snow, one word for snow is
;; enough. It all depends on what you are trying to learn which shapes in what
;; depth you are trying to learn it.
;;
;; You can also think about combinatorial structures with definitions. There are
;; people who wear glasses, and among those people, there are people who wear
;; sunglasses, people who wear reading glasses, and people who wear glasses in
;; order to safely drive a vehicle. Such people tend to be near-sighted. In each
;; case the shared preposition is `who-wear' so you have the prefix
;; `people-who-wear-' and then the options presented above are
;; `reading-glasses', `sun-glasses', and `prescription-glasses'. People who wear
;; prescription glasses might also wear `prescription-sun-glasses'. That is a
;; whole additional layer of hierarchy than might be originally considered.
;;
;; Finally, there are combinatorial structures in core concepts
;; themselves. There are situations where you consider multiple core concepts at
;; once like with protected groups in federal law. For example, there are
;; `christians-and-muslims' who hold the belief that Jesus had divine power,
;; while Abrahamic religions are a broader category. The concept of
;; `christians-jews-and-muslims' can also be interesting in and of itself. There
;; are other Abrahamic religions, for example, such as Samaritan Isralites and
;; believers in the Druze faith, but it may be more important to focus on those
;; particular three (those with the most adherents) as a concept in and of
;; itself.
;;
;; Working with these sorts of combinatorial structures is so common when
;; dealing with large concept maps, that `concept.el' provides extensive support
;; for manipulting them. In doing so, the concept mapper must provide additional
;; information to Emacs in the form of lists of lists of strings: one list for
;; each combinatorial grouping. There are two of these related to combinatorial
;; concept expansion: one for teaching Emacs what groups are in the same
;; category like `prescription-glasses', and `reading-glasses', and there is
;; another list with which the concept mapper can specify exclusions across
;; multiple groups like `sun-glasses' and `reading-glasses'. It makes sense to
;; talk about prescription sun glasses, but it doesn't make sense to talk about
;; reading sun glasses. No one wears sun glasses while reading. It just doesn't
;; make sense.
;;
;; Another use case for lists of lists of strings is serializing search queries,
;; for usage across multiple editing sessions, especially in the context of a
;; particular project. Yet another use case for them is in using triples to
;; redefine what is in scope for a conceptual relationship network
;; analysis. `concept.el' must then necessarily provide extensive support for
;; such lists. As such, they can support many classes of data and will support
;; many more. These data sets can be loaded from external data sets into concept
;; map resource blocks or into configuration variables for relevant concept map
;; editing feature extensions which make sense for concept mappers working on
;; maps beyond the author's current understanding.
;;
;; Another goal for the editing tools is to make the behavior of resource blocks
;; be fully customizable by users based on the needs of their own concept
;; maps. As such, these will become as composable as possible. We believe, that
;; variables holding lists of lists of strings can enable a lot of this. The
;; authors have a particular sense of style, which others are encouraged to
;; share, but support is provided so they are not forced to completely share. Of
;; course, such support can only extend so far as fits within the scope and
;; philosophy of the large concept mapping framework the package has been
;; designed to implement.
;;
;; There is an example concept map included in this package repository which can
;; be used to illustrate the features of the package and eventually will be used
;; to test many of it features. The search features, especially, need extensive
;; testing. However, so do the network analysis features, the template expansion
;; features, and so do the hyper-linked action "following" features. Finally,
;; the (e.g., canonical and alphabetical) sorting features need a lot of testing
;; as well, and the randomization features can help with that.

;;; Code:

(require 'seq)
(require 'hippie-exp)
(require 'subr-x)
(require 'help-fns)
(require 'outline)
(require 'peg)
(require 'imenu)
(require 'man)
(require 'mailcap)
(require 'xml)
(require 'eww)
(require 'pulse)
(require 'easymenu)
(require 'ansi-color)
(require 'url-parse)
(require 'url-util)
(require 'diff)
(require 'transient)
(require 'find-func)

(defvar concept--consult-available-at-load
  (require 'consult nil t))

(defvar concept--canprove-available-at-load
  (require 'canprove nil t))

(defvar concept--touring-available-at-load
  (require 'touring nil t))

(defvar concept--guts-available-at-load
  (require 'guts nil t))

(defvar concept--elpher-avaiable-at-load
  (require 'elpher nil t))

(defvar concept--osm-available-at-load
  (require 'osm nil t))

(defvar concept--dictionary-available-at-load
  (require 'dictionary nil t))

;;; Reference for internal resources

(defconst concept-package-directory
  (or (and load-file-name
           (file-name-directory load-file-name))
      (locate-library "concept")))

;;;; Visual interface to concept maps

(defgroup concept nil
  "Customization group for Concept mode."
  :group 'text
  :prefix "concept-")

(defface concept-subject
  '((t :inherit outline-1 :height 1.2 :weight normal))
  "Face for a focus concept starting a new relationship block."
  :group 'concept)

(defface concept-object
  '((t :inherit default))
  "Face for a data concept in an relationship block."
  :group 'concept)

(defface concept-feature
  '((t :inherit font-lock-string-face))
  "Face for an attribute group keyword."
  :group 'concept)

(defface concept-thought
  '((t :inherit shadow))
  "Face for the beginning of an expository piece of data."
  :group 'concept)

(defface concept-example
  '((t :inherit outline-2 :height 1.2 :weight normal))
  "Face for the beginning of a new resource block."
  :group 'concept)

(defface concept-relationship
  '((t :inherit font-lock-constant-face))
  "Face for a keyword starting a new relationship group."
  :group 'concept)

(defface concept-attribute
  '((t :inherit default))
  "Face for a piece of expository data."
  :group 'concept)

;; For face names, check `M-x list-faces-display'.
(defconst concept-mode-font-lock-keywords
  '(("^\\(@\\) \\(.*\\)"
     (1 'concept-example t)
     (2 'concept-example t))
    ("^\\(~\\) \\(.*\\)"
     (1 'concept-subject t)
     (2 'concept-subject t))
    ("^| \\(.+\\)"
     (1 'concept-object))
    ("^\\(|\\) \\({.*}\\|\\[.*\\]\\|‘.*’\\)"
     (1 'concept-thought t)
     (2 'concept-attribute t))
    ("^| \\([^ \t\n:]+:[ \t]*$\\)"
     (1 'concept-feature t))
    ("^| \\(:.+\\)"
     (1 'concept-relationship t)))
  "Fontification of CONCEPT files.")

(defconst concept-heading-alist
  '(("~" . 1)
    ("@" . 2))
  "Heading symbols for `outline-heading-alist'.")

(defvar concept-string-list-config-regexp
  "^@[^~ ]+\\(~[^~ ]+\\)?$"
  "Regular expression for detecting valid configuration strings.
This applies to the standard list interfaces.")

(defvar concept-subject-or-object-line-regexp
  "^[~|] +[^][:{‘~\n\t ][^~\n\t ]*[^]}’:.~-\n\t ] *$"
  "Regular expression for detecting valid subject or object concepts.")

(defvar concept-object-name-regexp
  "^| +\\([^][:{}‘’ ]+\\) *$"
  "Regular expression for detecting only object concepts.
These are not subject (focus) concepts. They were called data
concepts. They are intimately tied to relationship groups.")

(defvar concept-attribute-group-line-regexp
  "^| +[^][{}‘’ ]+: *$"
  "Regular expression which detects attribute group (keyword) lines.")

(defvar concept-attribute-group-line-lite-regexp
  "^| +[^:]+: *$"
  "Regular expression which detects attribute group (keyword) lines quickly.")

(defvar concept-attribute-group-name-regexp
  "^| +\\([^: ]+\\): *$"
  "Regular expression which detects and extracts attribute group keywords.")

(defvar concept-subject-name-regexp
  "^~ +\\(.+\\) *$"
  "Regular expression for detecting subject concepts.
These are subject concepts. They were called focus concepts.")

(defvar concept-subject-line-regexp
  "^~ +[^: ]+ *$"
  "Regular expression to detect subject lines quickly.")

(defvar concept-object-line-regexp
  "^| +[^][{}‘’: ]+ *$"
  "Regular expression to detect object lines.
The main thing to rule out are other data lines. Exposition lines are
particularly tricky. `C-\[-key-strokes' is an interesting
counterexample. This fails the current regular expression, but seems
like it should be valid. I just don't want a recursive descent parser to
be needed to determine whether this is a valid data concept or
not. Perhaps, this could be replaced with the classifier used on the
defun `concept-map-complexity-status'? It doesn't require a fancy parser
and still works for this counterexample.")

(defvar concept-resource-line-regexp
  "^@ +[^: ]+ *$"
  "Regular expression for detecting what looks like resource lines.")

(defvar concept-temporary-line-regexp
  "^[^@|~].*[^ \t\n].*$"
  "Regular expression for detecting temporary block lines.")

(defvar concept-relationship-name-regexp
  "^| +:\\([^:~ ]+\\) *$"
  "Regular expression for extracting relationship names.")

(defvar concept-relationship-group-line-regexp
  "^| +:[^][{}‘’ ]+ *$"
  "Regular expression for detecting relationship lines.")

(defvar concept-relationship-group-line-lite-regexp
  "^| +:[^:~ ]+ *$"
  "Regular expression for detecting relationship lines.")

(defvar concept-next-relationship-group-line-regexp
  "^| +:[^ ]+"
  "Regular expression for jumpint to the next relationship line efficiently.")

(defvar concept-next-keyword-line-lite-regexp
  "^| +[^:~ ]+:"
  "Regular expression for jumping to the next relationship line efficiently.")

(defvar concept-attribute-group-keyword-regexp
  "^| +\\([^: ]+\\): *$"
  "Regular expression for detecting keyword lines.")

(defvar concept-resource-name-regexp
  "^@ +\\(.+\\) *$"
  "Regular expression for extracting resource names from resource lines.")

(defvar concept-group-name-restriction-regexp
  "[^][{}‘’:~ ]"
  "Regular expression to match parts of group names or concepts in concept maps.")

(defvar concept-group-name-regexp
  (concat "^[^^: -,;]" concept-group-name-restriction-regexp "+[[:alnum:]]$")
  "Regular expression to match any kind .")

(defun concept-read-string-with-completion (prompt candidates &optional initial-input history default-value inherit-input-method)
  (let ((complete
         (lambda ()
           (interactive)
           (completion-in-region
            (line-beginning-position)
            (line-end-position)
            candidates))))
    (minibuffer-with-setup-hook
        (lambda ()
          ;; Make this minibuffer's keymap private.
          (use-local-map (copy-keymap (current-local-map)))
          (define-key (current-local-map) (kbd "TAB") complete)
          (define-key (current-local-map) (kbd "<tab>") complete))
      (read-string prompt initial-input history default-value inherit-input-method))))

(defun concept--imenu-create-index ()
  "Create an imenu index"
  (let ((concepts      nil)
        (relationships nil)
        (keywords      nil)
        (resources     nil))
    (goto-char (point-min))
    (while (re-search-forward concept-subject-name-regexp nil t)
      (let ((name (string-trim (substring-no-properties (match-string 1)))))
        (unless (assoc name concepts)
          (push (cons name (match-beginning 0)) concepts))))
    (goto-char (point-min))
    (while (re-search-forward concept-object-name-regexp nil t)
      (let ((name (string-trim (substring-no-properties (match-string 1)))))
        (unless (assoc name concepts)
          (push (cons name (match-beginning 0)) concepts))))
    (goto-char (point-min))
    (while (re-search-forward concept-relationship-name-regexp nil t)
      (let ((name (string-trim (substring-no-properties (match-string 1)))))
        (unless (assoc name relationships)
          (push (cons name (match-beginning 0)) relationships))))
    (goto-char (point-min))
    (while (re-search-forward concept-attribute-group-name-regexp nil t)
      (let ((name (string-trim (substring-no-properties (match-string 1)))))
        (unless (assoc name keywords)
          (push (cons name (match-beginning 0)) keywords))))
    (goto-char (point-min))
    (while (re-search-forward concept-resource-name-regexp nil t)
      (let ((name (string-trim (substring-no-properties (match-string 1)))))
        (unless (assoc name resources)
          (push (cons name (match-beginning 0)) resources))))
    (let ((alphabet-sort
           (lambda (a b)
             (string< (downcase (car a))
                      (downcase (car b))))))
      `(("Concepts" . ,(sort concepts alphabet-sort))
        ("Relationships" . ,(sort relationships alphabet-sort))
        ("Keywords"      . ,(sort keywords      alphabet-sort))
        ("Resources"     . ,(sort resources     alphabet-sort))))))

(defun concept--inspect-imenu-index ()
  "Inspect the imenu index by writing it to a temporary buffer"
  (interactive)
  (let ((index-data (concept--imenu-create-index)))
    (with-current-buffer (get-buffer-create "*Concept Imenu Index*")
      (erase-buffer)
      (insert "=== Imenu Index Data ===\n\n")
      (dolist (section index-data)
        (let ((section-name (car section))
              (items (cdr section)))
          (insert (format "--- %s ---\n" section-name))
          (dolist (item items)
            (insert (format "  Name: %S\n  Pos:  %d\n\n" (car item) (cdr item))))
          (insert "\n")))
      (goto-char (point-min)))
    (display-buffer "*Concept Imenu Index*")))

(defun concept-current-line ()
  "Get the current line of text from the buffer."
  (if (concept-current-line-blank-p)
      ""
    (string-trim-right (thing-at-point 'line t))))

(defun concept--concept-word-count (name)
  (with-temp-buffer
    (insert name)
    (count-words (point-min) (point-max))))

(defun concept-word-count ()
  "Count the number of words in the concept name at point."
  (when (concept-on-concept-line)
    (save-excursion
      (end-of-line)
      (re-search-backward "[[:alnum:]]")
      (concept--concept-word-count (thing-at-point 'sexp t)))))

(defun concept-goto-nth-idea (N &optional total)
  "Navigate to the Nth idea in the concept map."
  (when (null total)
    (setq total (concept-map-idea-count)))
  (let ((n total))
    (unless (and (< N n) (<= 0 N))
      (user-error "Supplied indexes are out of range."))
    (concept--goto-first-heading)
    (dotimes (_ N)
      (concept-goto-next-concept-block))))

(defun concept-goto-nth-resource (N &optional total)
  "Navigate to the Nth resource in the relationship block."
  (when (null total)
    (setq total (concept-resource-block-count)))
  (let ((n total))
    (unless (and (< N n) (<= 0 N))
      (user-error "Supplied indexes are out of range."))
    (concept-goto-first-resource-block-in-idea)
    (dotimes (_ N)
      (concept-goto-next-resource))))

(defun concept-goto-nth-relationship-group (N &optional total)
  "Navigate to the Nth relationship group in the relationship block."
  (when (null total)
    (setq total (concept-relationship-group-count)))
  (let ((n total))
    (unless (and (< N n) (<= 0 N))
      (user-error "Supplied indexes are out of range."))
    (concept-goto-first-relationship-group-in-block)
    (dotimes (_ N)
      (concept-goto-next-relationship))))

(defun concept-goto-nth-attribute-group (N &optional total)
  "Navigate to the Nth attribute group in the resource block."
  (when (null total)
    (setq total (concept-resource-keyword-count)))
  (let ((n total))
    (unless (and (< N n) (<= 0 N))
      (user-error "Supplied indexes are out of range."))
    (concept-goto-first-attribute-group-in-block)
    (dotimes (_ N)
      (concept-goto-next-attribute))))

(defun concept-goto-nth-data-concept (N &optional total)
  "Navigate to the Nth data concept in the relationship block."
  (when (null total)
    (setq total (concept-relationship-group-concept-count)))
  (let ((n total))
    (unless (and (< N n) (<= 0 N))
      (user-error "Supplied indexes are out of range."))
    (concept-goto-first-data-concept-in-relationship-group)
    (dotimes (_ N)
      (concept-goto-next-concept))
    (end-of-line)))

(defun concept-goto-nth-exposition-line (N &optional total)
  "Navigate to the Nth data concept in the relationship block."
  (when (null total)
    (setq total (concept-attribute-group-data-count)))
  (let ((n total))
    (unless (and (< N n) (<= 0 N))
      (user-error "Supplied indexes are out of range."))
    (concept-goto-first-exposition-line-in-attribute-group)
    (dotimes (_ N)
      (concept-goto-next-exposition))
    (end-of-line)))

(defun concept-current-idea-index ()
  "Determine the index of the current idea."
  (save-excursion
    (concept-goto-current-focus)
    (let ((i 0))
      (beginning-of-line)
      (while (not (bobp))
        (outline-backward-same-level 1)
        (setq i (1+ i)))
      i)))

(defun concept-move-idea-up (N)
  "Move the current idea up N times."
  (let ((i (concept-current-idea-index)))
    (unless (and (<= 0 N) (< N (1+ i)))
      (user-error "Supplied indexes are out of range."))
    (when (< 0 N)
      (outline-move-subtree-up N))))

(defun concept-move-idea-down (N &optional total)
  "Move the current idea down N times."
  (when (null total)
    (setq total (concept-map-idea-count)))
  (let ((i (concept-current-idea-index))
        (n total))
    (unless (and (<= 0 N) (< N (- n i)))
      (user-error "Supplied indexes are out of range."))
    (when (< 0 N)
      (outline-move-subtree-down N))))

(defun concept-exchange-ideas (i j)
  "Exchange two arbitrary ideas in a concept map."
  (let ((n (concept-map-idea-count)))
    (unless (and (< i n) (< j n)
                 (<= 0 i) (<= 0 j))
      (user-error "Supplied indexes are out of range."))
    (catch 'done
      (cond ((= i j)
             (throw 'done 'identity))
            ((< i j)
             (let ((d (- j i)))
               (concept-goto-nth-idea j n)
               (concept-move-idea-up d)
               (concept-goto-nth-idea (1+ i) n)
               (concept-move-idea-down (1- d) n)))
            (t
             (let ((d (- i j)))
               (concept-goto-nth-idea i n)
               (concept-move-idea-up d)
               (concept-goto-nth-idea (1+ j) n)
               (concept-move-idea-down (1- d) n)))))))

(defun concept-move-resource-down (&optional times)
  "Move the current resource group down."
  (interactive)
  (when (concept-in-resource-block)
    (concept-goto-current-resource)
    (when (null times)
      (setq times 1))
    (when (< times 0)
      (user-error "TIMES must be positive."))
    (dotimes (_ times)
      (outline-move-subtree-down 1))))

(defun concept-move-resource-up (&optional times)
  "Move the current resource group up."
  (interactive)
  (when (concept-in-resource-block)
    (concept-goto-current-resource)
    (when (null times)
      (setq times 1))
    (when (< times 0)
      (user-error "TIMES must be positive."))
    (dotimes (_ times)
      (outline-move-subtree-up 1))))

(defun concept-exchange-resources (i j)
  "Exchange two arbitrary resources under an idea."
  (let ((n (concept-resource-block-count)))
    (unless (and (< i n) (< j n)
                 (<= 0 i) (<= 0 j))
      (user-error "Supplied indexes are out of range."))
    (catch 'done
      (cond ((= i j)
             (throw 'done 'identity))
            ((< i j)
             (let ((d (- j i)))
               (concept-goto-nth-resource j n)
               (concept-move-resource-up d)
               (concept-goto-nth-resource (1+ i) n)
               (concept-move-resource-down (1- d))))
            (t
             (let ((d (- i j)))
               (concept-goto-nth-resource i n)
               (concept-move-resource-up d)
               (concept-goto-nth-resource (1+ j) n)
               (concept-move-resource-down (1- d))))))))

(defun concept-exchange-data-concepts (i j)
  "Exchange two arbitrary data concepts in a relationship group."
  (let ((n (concept-relationship-group-concept-count)))
    (when (< 1 n)
      (unless (and (< i n) (< j n)
                   (<= 0 i) (<= 0 j))
        (user-error "Supplied indexes are out of range."))
      (catch 'done
        (cond ((= i j)
               (throw 'done 'identity))
              ((< i j)
               (let ((d (- j i)))
                 (concept-goto-nth-data-concept j n)
                 (concept-exchange-concept-up d)
                 (concept-goto-nth-data-concept (1+ i) n)
                 (concept-exchange-concept-down (1- d))))
              (t
               (let ((d (- i j)))
                 (concept-goto-nth-data-concept i n)
                 (concept-exchange-concept-up d)
                 (concept-goto-nth-data-concept (1+ j) n)
                 (concept-exchange-concept-down (1- d)))))))))

(defun concept-exchange-attribute-data (i j)
  "Exchange two arbitrary pieces of attribute data in an attribute group."
  (let ((n (concept-attribute-group-data-count)))
    (when (< 1 n)
      (unless (and (< i n) (< j n)
                   (<= 0 i) (<= 0 j))
        (user-error "Supplied indexes are out of range."))
      (catch 'done
        (cond ((= i j)
               (throw 'done 'identity))
              ((< i j)
               (let ((d (- j i)))
                 (concept-goto-nth-exposition-line j n)
                 (concept-exchange-exposition-up d)
                 (concept-goto-nth-exposition-line (1+ i) n)
                 (concept-exchange-exposition-down (1- d))))
              (t
               (let ((d (- i j)))
                 (concept-goto-nth-exposition-line i n)
                 (concept-exchange-exposition-up d)
                 (concept-goto-nth-exposition-line (1+ j) n)
                 (concept-exchange-exposition-down (1- d)))))))))

(defun concept-exchange-relationship-groups (i j)
  "Exchange two arbitrary relationship groups in a relationship block."
  (let ((n (concept-relationship-group-count)))
    (when (< 1 n)
      (unless (and (< i n) (< j n)
                   (<= 0 i) (<= 0 j))
        (user-error "Supplied indexes are out of range."))
      (catch 'done
        (cond ((= i j)
               (throw 'done 'identity))
              ((< i j)
               (let ((d (- j i)))
                 (concept-goto-nth-relationship-group j n)
                 (concept-move-relationship-group-up d)
                 (concept-goto-nth-relationship-group (1+ i) n)
                 (concept-move-relationship-group-down (1- d))))
              (t
               (let ((d (- i j)))
                 (concept-goto-nth-relationship-group i n)
                 (concept-move-relationship-group-up d)
                 (concept-goto-nth-relationship-group (1+ j) n)
                 (concept-move-relationship-group-down (1- d)))))))))

(defun concept-exchange-attribute-groups (i j)
  "Exchange two arbitrary attribute groups in a resource block."
  (let ((n (concept-resource-keyword-count)))
    (when (< 1 n)
      (unless (and (< i n) (< j n)
                   (<= 0 i) (<= 0 j))
        (user-error "Supplied indexes are out of range."))
      (catch 'done
        (cond ((= i j)
               (throw 'done 'identity))
              ((< i j)
               (let ((d (- j i)))
                 (concept-goto-nth-attribute-group j n)
                 (concept-move-attribute-up d)
                 (concept-goto-nth-attribute-group (1+ i) n)
                 (concept-move-attribute-down (1- d))))
              (t
               (let ((d (- i j)))
                 (concept-goto-nth-attribute-group i n)
                 (concept-move-attribute-up d)
                 (concept-goto-nth-attribute-group (1+ j) n)
                 (concept-move-attribute-down (1- d)))))))))

(defun concept-shuffle-ideas ()
  "Randomly shuffle all the ideas in the buffer."
  (interactive)
  (concept--goto-first-heading)
  (let ((n (concept-map-idea-count)))
    (dolist (i (number-sequence 1 (1- n)))
      (let ((j (random i)))
        (concept-exchange-ideas i j))))
  (concept--goto-first-heading))

(defun concept-shuffle-resources ()
  "Randomly shuffle all the ideas in the buffer."
  (interactive)
  (concept-goto-first-resource-block-in-idea)
  (let ((n (concept-resource-block-count)))
    (dolist (i (number-sequence 1 (1- n)))
      (let ((j (random i)))
        (concept-exchange-resources i j))))
  (concept-goto-first-resource-block-in-idea))

(defun concept-randomize-ideas ()
  "Randomly shuffle all the ideas in the buffer.
See also `concept-shuffle' ideas."
  (interactive)
  (when (concept-on-focus-line)
    (concept-shuffle-ideas)))

(defun concept-randomize-resources ()
  "Randomly shuffle all the ideas in the buffer.
See also `concept-shuffle' ideas."
  (interactive)
  (when (concept-on-resource-line)
    (concept-shuffle-resources)))

(defun concept-randomize-data-concepts ()
  "Randomly shuffle all the data concepts in the current relationship block."
  (interactive)
  (when (concept-on-data-concept-line)
    (concept-goto-first-data-concept-in-relationship-group)
    (let ((n (concept-relationship-group-concept-count)))
      (when (< 1 n)
        (dolist (i (number-sequence 1 (1- n)))
          (let ((j (random i)))
            (concept-exchange-data-concepts i j))))
      (concept-goto-first-data-concept-in-relationship-group))))

(defun concept-randomize-attribute-data ()
  "Randomly shuffle all the attribute data in the current attribute group."
  (interactive)
  (when (concept-on-exposition-line)
    (concept-goto-first-exposition-line-in-attribute-group)
    (let ((n (concept-attribute-group-data-count)))
      (when (< 1 n)
        (dolist (i (number-sequence 1 (1- n)))
          (let ((j (random i)))
            (concept-exchange-attribute-data i j))))
      (concept-goto-first-exposition-line-in-attribute-group))))

(defun concept-randomize-relationship-groups ()
  "Randomly shuffle all the relationship groups in the current relationship block."
  (interactive)
  (when (concept-in-relationship-block)
    (concept-goto-first-relationship-group-in-block)
    (let ((n (concept-relationship-group-count)))
      (when (< 1 n)
        (dolist (i (number-sequence 1 (1- n)))
          (let ((j (random i)))
            (concept-exchange-relationship-groups i j))))
      (concept-goto-first-relationship-group-in-block))))

(defun concept-randomize-attribute-groups ()
  "Randomly shuffle all the attribute groups in the current resource block."
  (interactive)
  (when (concept-in-resource-block)
    (concept-goto-first-attribute-group-in-block)
    (let ((n (concept-resource-keyword-count)))
      (when (< 1 n)
        (dolist (i (number-sequence 1 (1- n)))
          (let ((j (random i)))
            (concept-exchange-attribute-groups i j))))
      (concept-goto-first-attribute-group-in-block))))

(defun concept--common-substring-of-length (strings source length)
  "Return a common substring of LENGTH, or nil.
STRINGS should include SOURCE as its first element. SOURCE should be the
shortest string."
  (let ((candidates (make-hash-table :test #'equal))
        (source-length (length source)))
    ;; Initially, every substring of SOURCE is a candidate.
    (dotimes (start (1+ (- source-length length)))
      (puthash (substring source start (+ start length)) t candidates))
    ;; Retain only candidates found in each remaining string.
    (dolist (string (cdr strings))
      (let ((found (make-hash-table :test #'equal))
            (string-length (length string)))
        (when (>= string-length length)
          (dotimes (start (1+ (- string-length length)))
            (let ((part (substring string start (+ start length))))
              (when (gethash part candidates)
                (puthash part t found)))))
        (setq candidates found)))
    ;; Return any surviving candidate.
    (catch 'result
      (maphash
       (lambda (candidate _value)
         (throw 'result candidate))
       candidates)
      nil)))

(defun concept--longest-common-substring (strings)
  "Return a longest substring common to every string in STRINGS.
Comparison is exact and case-sensitive.  Return nil for an empty input
list, and the empty string if no nonempty substring is shared."
  (cond
   ((null strings) nil)
   ((null (cdr strings))
    (car strings))
   (t
    ;; Put the shortest string first, which minimizes candidates.
    (setq strings
          (sort (copy-sequence strings)
                (lambda (a b)
                  (< (length a) (length b)))))
    (let* ((source (car strings))
           (low 0)
           (high (1+ (length source)))
           answer)
      ;; Find the largest length for which a common substring exists.
      (while (< (1+ low) high)
        (let* ((middle (/ (+ low high) 2))
               (candidate
                (concept--common-substring-of-length
                 strings source middle)))
          (if candidate
              (setq low middle
                    answer candidate)
            (setq high middle))))
      (or answer "")))))

(defun concept--closest-buffer-by-longest-common-substring (string)
  "Switch to the buffer with a name containing the longest common substring with string."
  (let* ((lwr (downcase string))
         (bufs (mapcar #'buffer-name (buffer-list)))
         (lcss (mapcar (lambda (x) (length (concept--longest-common-substring (list lwr (downcase x))))) bufs))
         (lbuf (seq-position lcss (seq-max lcss))))
    (nth lbuf bufs)))

(defun concept-switch-to-buffer-with-longest-common-substring (string)
  "Switch to the buffer with a name containing the longest common substring with string."
    (switch-to-buffer (concept--closest-buffer-by-longest-common-substring string)))

(defvar concept-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "M-N")   #'outline-move-subtree-down)
    (define-key map (kbd "M-n")   #'outline-next-visible-heading)
    (define-key map (kbd "C-M-n") #'outline-forward-same-level)
    (define-key map (kbd "M-P")   #'outline-move-subtree-up)
    (define-key map (kbd "C-M-p") #'outline-backward-same-level)
    (define-key map (kbd "M-p")   #'outline-previous-visible-heading)
    map)
  "Keymap for `concept-mode'.
It provides bindings for quickly navigating concepts and examples.")

(defvar concept-mode-line-map
  (let ((map (make-sparse-keymap)))
    (define-key map [mode-line mouse-3] #'concept-mode-popup-menu)
    (define-key map [mode-line mouse-1] #'concept-map-update-network)
    map))

(easy-menu-define concept-mode-editing-menu concept-mode-map
  "Search menu for `concept-mode'."
  '("Search"
    ["Relationship Search" concept-consult-search-concept-blocks
     :help "Perform an interactive search across conceptually related ideas."]
    ["Resource Search" concept-consult-search-resource-blocks
     :help "Perform an interactive search across related resources."]))

(easy-menu-define concept-mode-editing-menu concept-mode-map
  "Batch editing menu for `concept-mode'."
  '("Map Cleanup"
    ["Text Clean-up" concept-map-cleanup
     :help "Perform some relatively safe automatic text cleanups for concept maps."]
    ["Check Syntax" concept-map-check-parse
     :help "Parse the buffer and move the cursor to the first syntax error if there is one."]))

(easy-menu-define concept-mode-network-menu concept-mode-map
  "Network menu for `concept-mode'."
  '("Network"
    ["Dependency Cycles" concept-map-find-network-cycle
     :help "Check for dependency cycles in the concept map network."]
    ["Find Hypernym" concept-map-find-network-hypernym
     :help "Find the most general ancestor concept of starting CONCEPT."]
    ["Find Hyponym" concept-map-find-network-hyponym
     :help "Find the most specific descendant concept of starting CONCEPT."]
    ["Find Path" concept-map-find-network-path
     :help "Find path (if it exists) between START and GOAL."]
    ["Parse Map" concept-map-check-parse
     :help "Check for syntax mistakes in map."]
    ["Update Network" concept-map-update-network
     :help "Force the current state of the buffer to sync with the graph representation."]
    "---"
    ["Export To Table" concept-map-export-to-table
     :help "Export the whole concept map to a TSV buffer."]
    ["Export To GEXF" concept-map-export-to-gexf
     :help "Export the concept map to GEXF format."]))

(defvar concept-mode-popup-menu
  (let ((map (make-sparse-keymap "Concept Pop-up Mode")))
    (define-key map [find-cycle]
                '(menu-item "Detect Cycles" concept-map-find-network-cycle))
    (define-key map [find-path]
      '(menu-item "Path Lookup" concept-map-find-network-path))
    (define-key map [separator-1]
      '(menu-item "--"))
    (define-key map [check-parse]
      '(menu-item "Parse Buffer" concept-map-check-parse))
    map))

(defun concept-mode-popup-menu (event)
  "Display the concept mode menu."
  (interactive "e")
  (popup-menu concept-mode-popup-menu event))

(defvar concept-mode-line-entry
  '(:eval
    (propertize
     "CONCEPT"
     'face (concept-mode-line-face)
     'mouse-face 'mode-line-highlight
     'help-echo "Left-click to update; right-click for Concept commands"
     'keymap concept-mode-line-map)))

(defun concept-find-relationship-block-extent (&optional positions)
  "Find the line number pair which bounds the relationship block.
If POSITIONS is supplied, give the character positions in the buffer
rather than the line numbers."
  (let ((result
         (save-excursion
           (concept-goto-current-focus)
           (beginning-of-line)
           (let ((beg (point)))
             (concept-goto-next-block-boundary)
             (backward-char)
             (let ((end (point)))
               (cons beg end))))))
    (if positions
        result
      (cons (line-number-at-pos (car result))
            (line-number-at-pos (cdr result))))))

(defun concept-find-resource-block-extent (&optional positions)
  "Find the line number pair which bounds the resource block.
If POSITIONS is supplied, give the character positions in the buffer
rather than the line numbers."
  (when (concept-in-resource-block)
    (let ((result
           (save-excursion
             (concept-goto-current-resource)
             (beginning-of-line)
             (let ((beg (point)))
               (concept-goto-next-block-boundary)
               (backward-char)
               (let ((end (point)))
                 (cons beg end))))))
      (if positions
          result
        (cons (line-number-at-pos (car result))
              (line-number-at-pos (cdr result)))))))

(defun concept-find-overlapping-relationship-blocks (line-numbers)
  "Process a list of LINE-NUMBERS and return a (hopefully much) smaller
number of new line numbers corresponding to focus lines in the snapshot
and editing buffer which would presumably need recounting if this were
used to accomplish an incremental update of the concept map relationship
network."
  (delete-dups
   (mapcar (lambda (n)
             (if (< n 0)
                 (with-current-buffer concept-map-snapshot-buffer
                   (concept--goto-line (abs n))
                   (- (car (concept-find-relationship-block-extent))))
               (with-current-buffer concept-map-concept-buffer
                 (goto-line n)
                 (car (concept-find-relationship-block-extent)))))
           line-numbers)))

(defun concept-read-local-variables ()
  "Read `local-variables' resource blocks through the end of the buffer."
  (interactive)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This can only read local variables in concept-mode buffers."))
  (save-excursion
    (goto-char (point-min))
    (let ((case-fold-search nil)
          (seen (make-hash-table :test #'eq))
          (approved enable-local-eval))
      (while (re-search-forward "^@ local-variables *$" nil t)
        (forward-line 1)
        (while (and (concept-in-resource-block)
                    (string= "local-variables"
                             (concept-current-resource-name)))
          (unless (concept-on-attribute-line)
            (user-error "Malformed local-variable name at line %d"
                        (line-number-at-pos)))
          (let* ((name (concept-current-attribute))
                 (symbol (intern name)))
            (unless (= 1 (concept-attribute-group-data-count))
              (user-error "Expected only single values for variable: %s"
                          name))
            (when (gethash symbol seen)
              (user-error "The variable `%s' is specified more than once"
                          name))
            (puthash symbol t seen)
            (forward-line 1)
            (let ((value (concept-current-exposition)))
              (unless (eq approved t)
                (setq approved
                      (pcase enable-local-eval
                        ('nil
                         (user-error "Evaluation of local-variable forms is disabled"))
                        ('t t)
                        ('maybe
                         (unless (y-or-n-p
                                  "Evaluate local-variable forms in this buffer? ")
                           (user-error "Evaluation declined"))
                         (setq-local enable-local-eval t)
                         t)
                        (_
                         (user-error "Unexpected enable-local-eval value: %S"
                                     enable-local-eval)))))
              (set (make-local-variable symbol)
                   (eval (read value))))
            (forward-line 1))))
      (when (called-interactively-p 'interactive)
        (let* ((keys (mapcar #'symbol-name (hash-table-keys seen)))
               (n (length keys)))
          (message
           (cond ((< 1 n)
                  (concat (format "Set %d local variables: " n)
                          (mapconcat #'identity (butlast keys) ", ")
                          (format " and %s." (car (last keys)))))
                 ((= 0 n)
                  (message "No new local variables were set or modified."))
                 (t
                  (message "Set local variable: %s" (car keys))))))))))

(define-derived-mode concept-mode text-mode "CONCEPT"
  "Major mode for CONCEPT buffers."
  :keymap concept-mode-map
  (define-key concept-mode-map [menu-bar text] #'undefined)
  ;; Then enable `outline-minor-mode' to start folding the headings.
  (setq-local outline-regexp "^[~@]"
	      outline-heading-alist concept-heading-alist)
  (setq-local font-lock-defaults '(concept-mode-font-lock-keywords))
  (outline-minor-mode)
  (setq outline-minor-mode-cycle t)
  (setq imenu-generic-expression nil
        imenu-sort-function nil
        imenu-max-items 1000000
        imenu-create-index-function 'concept--imenu-create-index)
  (setq vertico-sort-override '((imenu . nil))
        vertico-sort-override-function 'identity)
  (add-to-list 'completion-category-overrides
        '((imenu (display-sort-function . nil))
          (styles . basic)))
  ;; Add directly to the complete mode line.
  (setq-local minor-mode-alist
            (copy-tree minor-mode-alist))
  (dolist (mode '(org-table-mode auto-revert-tail-mode hide-ifdef-mode auto-fill-mode))
    (setq minor-mode-alist
          (assq-delete-all mode minor-mode-alist)))
  (setq-local mode-name concept-mode-line-entry)
  ;; (setq-local mode-line-format
  ;;             (append mode-line-format
  ;;                     (list concept-mode-line-entry)))
  (concept-read-local-variables))

(add-to-list 'auto-mode-alist '("\\.map\\'" . concept-mode))

(defun concept-replace-shared-affix (&optional arg)
  "Replace the shared prefix or suffix throughout the current relationship block.
Replaces the shared suffix by default; with prefix ARG (\\[universal-argument])
replaces the shared prefix instead."
  (interactive "P")
  (if arg
      (concept-replace-shared-prefix)
    (concept-replace-shared-suffix)))

(defun concept--affix-words (affix)
  "Return the number of hyphen-separated words in AFFIX."
  (length (split-string affix "-" t)))

(defun concept--pick-by-coverage (candidates coverage)
  "Return the winning affix among CANDIDATES (AFFIX . COUNT).
Only affixes carried by at least two concept names are considered.
Eligible candidates reach COVERAGE of the maximum count; the longest wins,
ties broken by higher count.  Return nil when nothing qualifies."
  (let ((shared (concept--shared-candidates candidates)))
    (when shared
      (let* ((max-count (apply #'max (mapcar #'cdr shared)))
             (threshold (ceiling (- (* coverage max-count) 1e-6)))
             (eligible  (seq-filter (lambda (c) (>= (cdr c) threshold)) shared)))
        (car (car (sort (copy-sequence eligible)
                        (lambda (a b)
                          (let ((wa (concept--affix-words (car a)))
                                (wb (concept--affix-words (car b))))
                            (cond ((/= wa wb) (> wa wb))
                                  (t (> (cdr a) (cdr b)))))))))))))

(defun concept--affix-transitions (candidates)
  "Return ((COVERAGE . AFFIX) ...) descending, at points where the winner changes.
Only affixes carried by at least two concept names are considered; nil if none."
  (let ((shared (concept--shared-candidates candidates)))
    (when shared
      (let* ((max-count (apply #'max (mapcar #'cdr shared)))
             (counts    (seq-sort #'> (delete-dups (mapcar #'cdr shared))))
             (prev nil) result)
        (dolist (c counts)
          (let* ((coverage (/ c (float max-count)))
                 (winner   (concept--pick-by-coverage shared coverage)))
            (unless (equal winner prev)
              (push (cons coverage winner) result)
              (setq prev winner))))
        (nreverse result)))))

(defun concept--vote-table (votes)
  "Return (AFFIX . COUNT) candidates from the list of strings VOTES."
  (mapcar (lambda (g) (cons (car g) (length (cdr g))))
          (seq-group-by #'identity votes)))

(defun concept--affix-candidates (entries orientation)
  "Return (AFFIX . COUNT) candidates for ORIENTATION among ENTRIES.
ORIENTATION is `prefix' or `suffix'.  The focus concept votes with its
whole name and with its hyphen-boundary affixes; each `:include' concept
votes with its hyphen-boundary affixes only."
  (let* ((focus    (concept--focus-name))
         (splitter (if (eq orientation 'prefix)
                       #'concept--entry-hyphen-prefixes
                     #'concept--entry-hyphen-suffixes))
         (votes    (append (list focus)
                           (funcall splitter focus)
                           (seq-mapcat splitter (mapcar #'car entries)))))
    (concept--vote-table votes)))

(defun concept--join-english (items)
  "Join ITEMS into an English list, e.g. \"a, b, and c\"."
  (cond ((null items) "")
        ((null (cdr items)) (car items))
        ((null (cddr items)) (format "%s and %s" (car items) (cadr items)))
        (t (format "%s, and %s"
                   (mapconcat #'identity (butlast items) ", ")
                   (car (last items))))))

(defun concept--format-coverage (coverage)
  "Format COVERAGE with up to two decimals, trimming trailing zeros."
  (let ((s (format "%.2f" coverage)))
    (setq s (replace-regexp-in-string "0+\\'" "" s))
    (if (string-suffix-p "." s) (concat s "0") s)))

(defun concept-describe-shared-affix (&optional arg)
  "Echo the coverage values at which the shared affix winner changes.
Describes suffixes by default; with prefix ARG (\\[universal-argument])
describes prefixes instead.  Bind `concept-preferred-affix-coverage' to
a listed value to select that particular winner."
  (interactive "P")
  (unless (concept-in-relationship-block)
    (user-error "Not in a relationship block"))
  (let* ((orientation (if arg 'prefix 'suffix))
         (entries     (concept--include-entries))
         (kind        (if (eq orientation 'prefix) "Prefix" "Suffix")))
    (unless entries
      (user-error "No `:include' relationship group in this block"))
    (let ((transitions (concept--affix-transitions
                        (concept--affix-candidates entries orientation))))
      (unless transitions
        (user-error "No shared %s candidates found" (downcase kind)))
      (message "%s transitions at %s."
               kind
               (concept--join-english
                (mapcar (lambda (tr)
                          (format "%s (%s)"
                                  (concept--format-coverage (car tr))
                                  (cdr tr)))
                        transitions))))))

(defun concept--shared-candidates (candidates)
  "Return CANDIDATES (AFFIX . COUNT) carried by at least two concept names."
  (seq-filter (lambda (c) (>= (cdr c) 2)) candidates))

(define-derived-mode concept-map-lcs-list-mode tabulated-list-mode "Concept-LCS"
  "Major mode for listing latest common subsumer candidates.
Columns are set up per query by `concept-map--lcs-display', so this mode
only installs the display conventions."
  (setq tabulated-list-padding 2))

(defun concept-map-root-table-drill-down ()
  "Open a root table for the submap immediately below the concept on this row."
  (interactive)
  (let ((root (tabulated-list-get-id))
        (source (bound-and-true-p concept-map-concept-buffer)))
    (unless (stringp root)
      (user-error "No concept on this row"))
    (unless (buffer-live-p source)
      (user-error "The source concept map buffer is gone"))
    (let ((children (with-current-buffer source
                      (when (hash-table-p concept-map-network-graph)
                        (gethash root concept-map-network-graph)))))
      (unless children
        (user-error "`%s' has no concept submap below it" root)))
    (concept-map-show-root-concepts source root)))

(defun concept-map-kill-root-table-buffers (&optional no-confirm)
  "Kill every buffer that is in `concept-map-root-table-mode'.
With prefix argument NO-CONFIRM, kill them without asking."
  (interactive "P")
  (let* ((buffers (seq-filter
                   (lambda (buf)
                     (with-current-buffer buf
                       (derived-mode-p 'concept-map-root-table-mode)))
                   (buffer-list)))
         (n (length buffers)))
    (when (zerop n)
      (user-error "No root table buffers to kill"))
    (when (and (not no-confirm)
               (> n 1)
               (not (yes-or-no-p
                     (format "Kill %d root table buffers? " n))))
      (user-error "Aborted"))
    (dolist (buf buffers)
      (ignore-errors (kill-buffer buf)))
    (message "Killed %d root table buffer%s" n (if (= n 1) "" "s"))))

(define-derived-mode concept-map-root-table-mode tabulated-list-mode
  "Concept-Root-Table"
  "Major mode for browsing root concepts by multiplicity.

\\<concept-map-root-table-mode-map>
\\[concept-map-root-table-jump-to-root] jumps to the focus line of the
concept on this row.  \\[concept-map-root-table-drill-down] opens a
table of the roots of the submap immediately below it."
  (setq tabulated-list-format
        (vector (list "Root" 40 t)
                (list "Ideas" 8
                      (apply-partially #'concept-map--column-number-lessp 1)
                      :right-align t)
                (list "Direct" 8
                      (apply-partially #'concept-map--column-number-lessp 2)
                      :right-align t)
                (list "Descendants" 12
                      (apply-partially #'concept-map--column-number-lessp 3)
                      :right-align t)
                (list "Relationships" 14
                      (apply-partially #'concept-map--column-number-lessp 4)
                      :right-align t)))
  (setq tabulated-list-sort-key (cons "Ideas" t))
  (setq-local revert-buffer-function #'concept-map--root-table-revert)
  (tabulated-list-init-header)
  (define-key concept-map-root-table-mode-map
              (kbd "f") #'concept-map-root-table-jump-to-root)
  (define-key concept-map-root-table-mode-map
              (kbd "SPC") #'concept-map-root-table-jump-to-root)
  (define-key concept-map-root-table-mode-map
            (kbd "Q") #'concept-map-kill-root-table-buffers)
  (define-key concept-map-root-table-mode-map
    (kbd "RET") #'concept-map-root-table-drill-down))

(declare-function concept-map-show-root-concepts "concept" (&optional source scope))

(defvar-local concept-map-root-table-scope nil
  "When non-nil, the concept whose submap this table shows.")

;;;; Sorting Concept maps

(defun concept--goto-first-heading ()
  "Go back to the first heading in the region."
  (goto-char (point-min))
  (condition-case err
      (when (not (concept-on-focus-line))
        (concept-goto-next-concept-block-or-stay))
    (error
     (re-search-forward "^~")
     (beginning-of-line))))

(defun concept--current-heading-text ()
  "Text for the currently selected line.

If there are no lines in the region or if the selected line is
not a heading, then this should return nil."
  (when (outline-on-heading-p)
    (buffer-substring-no-properties
     (line-beginning-position)
     (line-end-position))))

(defun concept--next-heading-text ()
  "Text for the line after this one.

If there is no next heading in the region after the currently
selected line then this will return nil.

(eobp) might be helpful here.
"
  (let ((beginning (point)))
    (save-excursion
      (condition-case nil
	  (outline-forward-same-level 1)
	(error nil))
      (when (and
	     (< beginning (point))
	     (outline-on-heading-p))
	(concept--current-heading-text)))))

(defun concept-last-focus ()
  "Navigate to the next focus block"
  (save-excursion
    (concept-goto-current-focus)
    (condition-case err
        (progn (concept-goto-previous-concept-block)
               (concept-current-focus))
      (error nil))))

(defun concept-next-focus ()
  "Navigate to the next focus block"
  ;; TODO: this looks similar to concept-goto-next-focus and seems redundant
  (save-excursion
    (concept-goto-current-focus)
    (condition-case err
        (progn (outline-forward-same-level 1)
               (concept-current-focus))
      (error nil))))

(defun concept-next-resource ()
  "Navigate to the next resource block in the current idea."
  (when (concept-in-resource-block)
    (save-excursion
      (concept-goto-current-resource)
      (condition-case err
          (progn (outline-forward-same-level 1)
                 (concept-current-resource))
        (error nil)))))

(defun concept-map-idea-count ()
  "Count the number of ideas in a concept map."
  (save-excursion
    (goto-char (point-min))
    (how-many "^~")))

(defun concept-reverse-ideas ()
  "Reverse the order of all the ideas in the buffer."
  (interactive)
  (let ((n (concept-map-idea-count)))
    (when (< 1 n)
      (dotimes (m (1- n))
        (concept--goto-first-heading)
        (dotimes (j (- n m 1))
          (outline-move-subtree-down 1))))))

(defun concept-reverse-data-concepts ()
  "Reverse the order of all the data concepts in the relationship group."
  (interactive)
  (when (and (concept-on-data-line)
             (concept-in-relationship-block))
    (let ((n (concept-relationship-group-concept-count)))
      (when (< 1 n)
        (dotimes (m (1- n))
          (concept-goto-first-data-concept-in-relationship-group)
          (dotimes (j (- n m 1))
            (concept-exchange-concept-down)))))))

(defun concept-reverse-relationship-groups ()
  "Reverse the order of all the relationship groups in the block."
  (interactive)
  (when (concept-on-relationship-line)
    (let ((n (concept-relationship-group-count)))
      (when (< 1 n)
        (dotimes (m (1- n))
          (concept-goto-first-relationship-group-in-block)
          (dotimes (j (- n m 1))
            (concept-move-relationship-group-down)))))))

(defun concept-reverse-attribute-groups ()
  "Reverse the order of all the attribute groups in the resource block."
  (interactive)
  (when (concept-on-attribute-line)
    (let ((n (concept-resource-keyword-count)))
      (when (< 1 n)
        (dotimes (m (1- n))
          (concept-goto-first-attribute-group-in-block)
          (dotimes (j (- n m 1))
            (concept-move-attribute-down)))))))

(defun concept-reverse-resources ()
  "Reverse the order of all the resource blocks included in the current idea."
  (interactive)
  (when (concept-on-resource-line)
    (let ((n (concept-resource-block-count)))
      (when (< 1 n)
        (dotimes (m (1- n))
          (concept-goto-first-resource-block-in-idea)
          (dotimes (j (- n m 1))
            (outline-move-subtree-down 1)))))))

(defun concept-attribute-group-data-count ()
  "Return the number of exposition lines in the current attribute group."
  (cond ((concept-on-attribute-line)
         (length (concept-get-attribute-data)))
        ((concept-on-exposition-line)
         (save-excursion
           (concept-goto-previous-attribute-boundary)
           (end-of-line)
           (length (concept-get-attribute-data))))))

(defun concept-reverse-attribute-data ()
  "Reverse the order of the attribute data included in the current
 attribute group."
  (interactive)
  (when (concept-on-exposition-line)
    (let ((n (concept-attribute-group-data-count)))
      (when (< 1 n)
        (dotimes (m (1- n))
          (concept-goto-first-exposition-line-in-attribute-group)
          (dotimes (j (- n m 1))
            (concept-exchange-exposition-down)))))))

(defun concept-on-exposition-line ()
  (save-excursion
    (beginning-of-line)
    (or (looking-at-p "| +{[^}]*} *$")
        (looking-at-p "| +‘[^‘]*’ *$")
        (and (looking-at-p "|[ ]*\\[")
             (progn (goto-char (line-end-position))
                    (skip-chars-backward " ")
                    (eq (char-before) ?\]))))))

(defun concept-on-first-relationship-line ()
  "Test if the current position is on the first relationship line in the
 relationship block."
  (and (concept-on-relationship-line)
       (save-excursion
         (forward-line -1)
         (concept-on-focus-line))))

(defun concept-on-first-attribute-line ()
  "Test if the current position is on the first attribute line in the
 resource block."
  (and (concept-on-attribute-line)
       (save-excursion
           (forward-line -1)
         (concept-on-resource-line))))

(defun concept-reverse-order-dwim (arg)
  "Reverse the order of the thing at point."
  (interactive "P")
  (if (null arg)
      (cond ((concept-on-data-concept-line)
             (concept-reverse-data-concepts))
            ((concept-on-attribute-line)
             (concept-reverse-attribute-groups))
            ((concept-on-exposition-line)
             (concept-reverse-attribute-data))
            ((concept-on-relationship-line)
             (concept-reverse-relationship-groups))
            ((concept-on-resource-line)
             (concept-reverse-resources))
            ((concept-on-focus-line)
             (concept-reverse-ideas)))
    (concept--goto-first-heading)
    (while (not (or (eobp)
                    (concept-on-last-line-p)))
      (when (or (concept-on-first-concept)
                (concept-on-first-relationship-line)
                (concept-on-first-data-concept-line)
                (concept-on-first-attribute-line)
                (concept-on-exposition-line))
        (concept-reverse-order-dwim nil)
        (concept-go-one-group-down)
        (when (and (not (concept-on-last-line-p))
                   (or (concept-current-line-blank-p)
                       (concept-on-blank-line)))
          (user-error "Landed on a blank line in the middle of reversing the order of the file. Aborting!"))))
    (concept--goto-first-heading)))

(defun concept-randomize-dwim (arg)
  "Randomize the order of the thing at point."
  (interactive "P")
  (if (null arg)
      (cond ((concept-on-data-concept-line)
             (concept-randomize-data-concepts))
            ((concept-on-attribute-line)
             (concept-randomize-attribute-groups))
            ((concept-on-relationship-line)
             (concept-randomize-relationship-groups))
            ((concept-on-resource-line)
             (concept-randomize-resources))
            ((concept-on-exposition-line)
             (concept-randomize-attribute-data))
            ((concept-on-focus-line)
             (concept-randomize-ideas)))
    (concept--goto-first-heading)
    (concept-randomize-dwim nil)
    (while (not (or (eobp)
                    (concept-on-last-line-p)))
      (when (and (not (concept-on-focus-line))
                 (or (concept-on-first-relationship-line)
                     (concept-on-first-data-concept-line)
                     (concept-on-first-attribute-line)
                     (concept-on-exposition-line)))
        (concept-randomize-dwim nil))
      (concept-go-one-group-down)
      (when (and (not (concept-on-last-line-p))
                 (or (concept-current-line-blank-p)
                     (concept-on-blank-line)))
        (user-error "Landed on a blank line in the middle of randomizing the file. Aborting!")))
    (concept--goto-first-heading)))

(defun concept-string-lessp-with-length-tie-break (a b &optional length-a length-b)
  "Test of A is less than B in terms of lexicographic (alphabetic) order.
By default the length of a section is the number of characters which are needed to represent it."
  (when (null length-a)
    (setq length-a 0))
  (when (null length-b)
    (setq length-b 0))
  (or (string< (downcase a) (downcase b))
      (and (string= a b)
           (< length-a length-b))))

(defun concept-idea-length ()
  "Compute the number of characters in the current idea."
  (save-excursion
    (concept-goto-current-focus)
    (let ((beg (line-beginning-position)))
      (outline-end-of-subtree)
      (let ((end (point)))
        (- end beg)))))

(defun concept-next-idea-length ()
  "Compute the number of characters in the next idea."
  (save-excursion
    (concept-goto-next-focus)
    (concept-idea-length)))

(defun concept-resource-length ()
  "Compute the number of characters in the current resource."
  (when (concept-in-resource-block)
    (save-excursion
      (concept-goto-current-resource)
      (let ((beg (line-beginning-position)))
        (outline-end-of-subtree)
        (let ((end (point)))
          (- end beg))))))

(defun concept-next-resource-length ()
  "Compute the number of characters in the current resource."
  (when (concept-in-resource-block)
    (save-excursion
      (concept-goto-current-resource)
      (condition-case no-more-resources
          (progn
            (outline-forward-same-level 1)
            (end-of-line)
            (concept-resource-length))
        (error nil)))))

(defun concept-relationship-group-length ()
  "Compute the number of characters in the current relationship group."
  (when (or (concept-on-data-concept-line)
            (concept-on-relationship-line))
    (save-excursion
      (when (concept-on-data-concept-line)
        (concept-goto-last-relationship))
      (let ((beg (line-beginning-position)))
        (forward-line)
        (concept-goto-next-relationship-boundary)
        (backward-char)
        (let ((end (point)))
          (- end beg))))))

(defun concept-next-relationship-group-length ()
  "Compute the number of characters in the next relationship group."
  (when (or (concept-on-data-concept-line)
            (concept-on-relationship-line))
    (save-excursion
      (concept-goto-next-relationship-boundary)
      (when (concept-on-relationship-line)
        (concept-relationship-group-length)))))

(defun concept-attribute-group-length ()
  "Compute the number of characters in the current attribute group."
  (when (or (concept-on-exposition-line)
            (concept-on-attribute-line))
    (save-excursion
      (when (concept-on-exposition-line)
        (concept-goto-last-attribute))
      (let ((beg (line-beginning-position)))
        (forward-line)
        (concept-goto-next-attribute-boundary)
        (backward-char)
        (let ((end (point)))
          (- end beg))))))

(defun concept-next-attribute-group-length ()
  "Compute the number of characters in the next attribute group."
  (when (or (concept-on-exposition-line)
            (concept-on-attribute-line))
    (save-excursion
      (concept-goto-next-attribute-boundary)
      (when (concept-on-attribute-line)
        (concept-attribute-group-length)))))

(defun concept-data-concept-length ()
  "Compute the number of characters in the current data concept."
  (when (concept-on-data-concept-line)
    (length (concept-current-concept))))

(defun concept-exposition-length ()
  "Compute the number of characters in the current relationship group."
  (when (concept-on-exposition-line)
    (length (concept-current-exposition))))

(defun concept-next-exposition-length ()
  "Compute the number of characters in the current relationship group."
  (when (concept-on-exposition-line)
    (save-excursion
      (forward-line)
      (when (concept-on-exposition-line)
        (concept-exposition-length)))))

(defun concept-next-data-concept-length ()
  "Compute the number of characters in the next data concept."
  (when (concept-on-data-concept-line)
    (save-excursion
      (forward-line)
      (when (concept-on-data-concept-line)
        (concept-data-concept-length)))))

(defvar concept-large-concept-map-idea-threshold
  500
  "Threshold for deciding if a concept map is big or not.
Ideas in large concept map probably cannot be sorted efficiently using
bubble sort.")

(defvar concept-map-bubble-sort-maximum-iterations
  10001
  "Default maximum iterations for bubble sort.")

(defun concept-idea-partial-sort (&optional max-iter)
    "Interactive tool for automatically reordering concepts or examples.
This clears the buffer undo history, so please be careful when you do
this!

Emacs provides `outline-forward-same-level' and
`outline-move-subtree-down' procedures out of the box. These are enough
to implement a naive sorting algorithm for interactively reordering
concepts in lexicographic order."
  (interactive)
  (setq max-iter (or max-iter concept-map-bubble-sort-maximum-iterations))
  (concept--goto-first-heading)
  (let ((result
         (let ((swapped nil)
               (n (concept-map-idea-count))
               (buffer-undo-list t)
               (iter max-iter))
           (when (<= concept-large-concept-map-idea-threshold n)
             (message "This is a large map with %d ideas. Undo history will be cleared." n))
           (catch 'done
             (while (< 0 iter)
               (let ((a        (concept-current-focus))
                     (length-a (concept-idea-length))
                     (b        (concept-next-focus))
                     (length-b (concept-next-idea-length)))
                 (cond
                  ((or (null a) (null b))
                   (if (null swapped)
                       (throw 'done
                              (list 'sorted (- max-iter iter) n))
                     (setq swapped nil)
                     (concept--goto-first-heading)))
                  ((concept-string-lessp-with-length-tie-break
                    a b length-a length-b)
                   (outline-forward-same-level 1))
                  (t
                   (setq swapped t)
                   (outline-move-subtree-down 1))))
               (setq iter (1- iter)))
             (list 'iterations-exhausted (- max-iter iter) n)))))
    (when (<= concept-large-concept-map-idea-threshold (nth 2 result))
      (setq buffer-undo-list nil))
    (pcase (car result)
      ('sorted
       (message
        "Bubble sort completed in %d iterations on %d ideas."
        (nth 1 result)
        (nth 2 result)))
      ('iterations-exhausted
       (message
        "Bubble sort stopped after %d iterations on %d ideas."
        (nth 1 result)
        (nth 2 result))))))

(defun concept-resource-partial-sort (&optional max-iter)
  "Interactive tool for automatically reordering resource blocks.

Emacs provides `outline-forward-same-level' and
`outline-move-subtree-down' procedures out of the box. These are
enough to implement a naive sorting algorithm for interactively
reordering resource blocks alphabetically."
  (interactive)
  (when (null max-iter)
    (setq max-iter concept-map-bubble-sort-maximum-iterations))
  (let ((n (concept-resource-block-count)))
    (catch 'done
      (cond ((< n 2)
             (throw 'done 'sorted))
            (t
             (concept-goto-first-resource-block-in-idea)
             (let ((swapped nil))
               (while (< 0 max-iter)
                 (let ((a (concept-current-resource))
                       (length-a (concept-resource-length))
	               (b (concept-next-resource))
                       (length-b (concept-next-resource-length)))
                   (cond
                    ((null b)
                     (when (null swapped)
                       (throw 'done 'sorted))
                     (setq swapped nil)
	             (concept-goto-first-resource-block-in-idea))
                    ((concept-string-lessp-with-length-tie-break a b length-a length-b)
                     (outline-forward-same-level 1))
                    (t
                     (setq swapped t)
	             (outline-move-subtree-down 1))))
                 (setq max-iter (1- max-iter)))
               (throw 'done 'iterations-exhausted)))))))

(defun concept-goto-last-line-in-relationship-block ()
  "Navigate to the last data concept in a relationship block."
  (when (concept-in-relationship-block)
    (let ((n (concept-relationship-count)))
      (when (and (concept-on-focus-line)
                 (< 0 n))
        (forward-line))
      (while (concept-on-data-line)
        (forward-line))
      (when (< 0 n)
        (forward-line -1))
    (end-of-line))))

(defun concept-goto-first-data-concept-in-relationship-group ()
  "Navigate back to the first data concept in the group."
  (when (and (concept-in-relationship-block)
             (concept-on-data-line))
    (when (concept-on-data-concept-line)
      (concept-goto-last-relationship))
    (forward-line)))

(defun concept-goto-last-data-concept-in-relationship-group ()
  "Navigate to the last data concept in the group."
  (when (and (concept-in-relationship-block)
             (concept-on-data-line))
    (concept-goto-next-relationship-boundary)
    (backward-char)))

(defun concept-goto-final-exposition-line-in-attribute-group ()
  "Navigate to the last exposition line in the group."
  (when (and (concept-in-resource-block)
             (concept-on-exposition-line))
    (concept-goto-next-attribute-boundary)
    (backward-char 2)))

(defun concept-data-concept-partial-sort (&optional max-iter)
  "Interactive tool for automatically reordering concepts.
The commands `concept-exchange-concept-up' and
`concept-exchange-concept-down' are enough to implement a naive sorting
algorithm for interactively reordering concepts seeking a canonical
ordering. A canonical ordering is useful for avoiding semantically
spurious diffs, e.g., in commits to version control systems. It is also
useful for reducing the difficulty of refactoring concept maps. It
places ideas with similar names next to each other."
  (interactive "P")
  (when (and (concept-in-relationship-block)
             (not (concept-on-focus-line))
             (or (< 1 (concept-relationship-group-concept-count))
                 (end-of-line)))
    (when (null max-iter)
      (setq max-iter concept-map-bubble-sort-maximum-iterations))
    (concept-goto-first-data-concept-in-relationship-group)
    (let ((line (line-number-at-pos (point))))
      (catch 'done
        (let ((i 0)
              (swapped nil))
          (while (< i max-iter)
            (let ((a (concept-current-concept))
                  (length-a (concept-data-concept-length))
	          (b (concept-next-data-concept))
                  (length-b (concept-next-data-concept-length)))
              (cond
               ((concept-on-last-line-in-block-p)
                (when (null swapped)
                  (throw 'done 'sorted))
                (setq swapped nil)
                (concept-goto-first-data-concept-in-relationship-group))
               ((concept-string-lessp-with-length-tie-break a b length-a length-b)
	        (concept-goto-next-data-concept))
               (t
                (setq swapped t)
	        (concept-exchange-concept-down))))
            (setq i (1+ i)))))
      (concept--goto-line line)
      (end-of-line))))

(defun concept-exposition-partial-sort (&optional max-iter)
  "Interactive tool for automatically reordering concepts.
The commands `concept-exchange-exposition-up' and
`concept-exchange-exposition-down' are enough to implement a naive
sorting algorithm for interactively reordering concepts seeking a
canonical ordering. A canonical ordering is useful for avoiding
semantically spurious diffs, e.g., in commits to version control
systems. It is also useful for reducing the difficulty of refactoring
concept maps. It places ideas with similar names next to each other."
  (interactive "P")
  (when (and (concept-in-resource-block)
             (not (concept-on-resource-line))
             (or (< 1 (concept-attribute-group-data-count))
                 (end-of-line)))
    (when (null max-iter)
      (setq max-iter concept-map-bubble-sort-maximum-iterations))
    (concept-goto-first-exposition-line-in-attribute-group)
    (let ((line (line-number-at-pos (point))))
      (catch 'done
        (let ((i 0)
              (swapped nil))
          (while (< i max-iter)
            (let ((a (concept-current-exposition))
                  (length-a (concept-exposition-length))
	          (b (concept-next-exposition))
                  (length-b (concept-next-exposition-length)))
              (cond
               ((concept-on-last-line-in-block-p)
                (when (null swapped)
                  (throw 'done 'sorted))
                (setq swapped nil)
                (concept-goto-first-exposition-line-in-attribute-group))
               ((concept-string-lessp-with-length-tie-break a b length-a length-b)
	        (concept-goto-next-exposition))
               (t
                (setq swapped t)
	        (concept-exchange-exposition-down))))
            (setq i (1+ i)))))
      (concept--goto-line line)
      (end-of-line))))

(defun concept-map-toggle-automatic-network-updates ()
  "Toggle automatic network updating temporarily.
Disable automatic network updating by turning off the minor mode."
  (interactive)
  (if concept-map-should-update-stale-network
      (progn
        (setq concept-map-should-update-stale-network nil)
        (message "Automatic network updates temporarily disabled!"))
    (progn
      (setq concept-map-should-update-stale-network t)
      (when (concept-map--relationship-block-changed-p)
        (concept-map--schedule-network-update))
      (message "Automatic network updates enabled!"))))

(defun concept--split-string-by-bare-tilde (str)
  "Split STR by ~, but don't split at ~ inside [~]."
  (let ((result '())
        (current "")
        (in-brackets nil)
        (i 0))
    (while (< i (length str))
      (let ((char (substring str i (1+ i))))
        (cond
          ;; Toggle bracket state
          ((string= char "[")
           (setq in-brackets t)
           (setq current (concat current char)))
          ((string= char "]")
           (setq in-brackets nil)
           (setq current (concat current char)))
          ;; Split only if separator and NOT in brackets
          ((and (string= char "~") (not in-brackets))
           (push current result)
           (setq current ""))
          ;; Otherwise accumulate
          (t
           (setq current (concat current char))))
        (setq i (1+ i))))
    ;; Don't forget the last part
    (push current result)
    (reverse result)))

(defun concept-add-concept ()
  "Add new concept line to a concept map file."
  (interactive)
  (beginning-of-line)
  (open-line 1)
  (insert "~ "))

(defun concept-add-data ()
  "Add new line of data to a concept map file."
  (interactive)
  (beginning-of-line)
  (open-line 1)
  (insert "| "))

(defun concept-current-line-empty-p ()
  "Check whether the current line is blank."
  (save-excursion
    (beginning-of-line)
    (looking-at-p "[[:blank:]]*$")))

(defun concept-on-last-line-p ()
  (save-excursion
    (end-of-line)
    (= (point) (point-max))))

(defun concept-add-new-data (arg)
  "Add new line of data to a concept map below the current line.

Note: see also `concept-add-data-below' which I wrote after forgetting
this."
  (interactive "P")
  (if (concept-on-last-line-p)
      (progn
        (end-of-line)
        (newline)
        (insert "| "))
    (when (not (concept-current-line-empty-p))
      (forward-line))
    (beginning-of-line)
    (open-line 1)
    (insert "| ")
    (when arg (insert ":include"))))

(defun concept-on-first-line-p ()
  (= 1 (line-number-at-pos (point))))

(defun concept-on-first-concept ()
  "Test if the concept is the first concept in the file."
  (and (concept-on-focus-line)
       (save-excursion
         (beginning-of-line)
         (not (re-search-backward "^~" nil t)))))

(defun concept-on-last-concept ()
  "Test if the concept is the last concept in the file."
  (and (concept-on-concept-line)
       (save-excursion
         (end-of-line)
         (not (re-search-forward "^[~|]" nil t)))))

(defun concept-on-first-resource ()
  "Test if the resource is the first concept in the file."
  (and (concept-on-resource-line)
       (save-excursion
         (beginning-of-line)
         (not (re-search-backward "^@" nil t)))))

(defun concept-on-last-resource ()
  "Test if the resource line is the last resource in the file."
  (and (concept-on-resource-line)
       (save-excursion
         (end-of-line)
         (not (re-search-forward "^@" nil t)))))

(defun concept-on-data-line ()
  "Test if the current line is a data line.
A data line starts with a vertical bar."
  (string-match-p "^|" (concept-current-line)))

(defun concept-on-blank-line ()
  "Test if the current line is a partially blank line.
This still expects it to be part of the concept.el world. This differs
from `concept-current-line-blank-p' in that it expects a concept map
line with a prefix character like `|' or `@' or `~'. That other one
would work on any buffer with trailing blank characters."
  (string-match-p "^[|@~] *$" (concept-current-line)))

(defun concept-last-concept ()
  "Get the last concept before the current position if on a data line."
  (let ((is-data (concept-on-data-line))
        (is-focus (concept-on-focus-line))
        (is-resource (concept-on-resource-line)))
    (if (or is-data is-resource)
      (save-excursion
        (re-search-backward "^~")
        (beginning-of-line)
        (forward-char 2)
        (buffer-substring-no-properties (point) (line-end-position)))
      (when is-focus
        (save-excursion
          (while (not (and (concept-in-relationship-block)
                           (concept-on-data-line)))
            (re-search-backward "^| ")
            (beginning-of-line))
          (when (concept-on-data-line)
            (forward-char 2)
            (buffer-substring-no-properties (point) (line-end-position))))))))

(defun concept-last-relationship ()
  "Get the last concept before the current position if on a data line."
  (let ((is-data (concept-on-data-line))
        (in-block (concept-in-relationship-block)))
    (when (and is-data in-block)
      (save-excursion
        (when (re-search-backward ":[^ ]+" nil t)
          (beginning-of-line)
          (re-search-forward ":")
          (string-trim (buffer-substring-no-properties (point) (line-end-position))))))))

(defun concept-next-relationship ()
  "Get the next relationship as a string after the current point."
  (let ((is-data (concept-on-data-line))
        (in-block (concept-in-relationship-block)))
    (when (and is-data in-block)
      (save-excursion
        (when (re-search-forward "^| :[^ ]+" nil t)
          (re-search-backward ":")
          (forward-char)
          (string-trim (buffer-substring-no-properties (point) (line-end-position))))))))

(defun concept-next-concept (&optional arg)
  "Get the next concept from the current position if on a data line.
This procedure takes an option argument ARG which advances multiple concepts at a time."
  (when (not arg)
    (setq arg 1))
  (when (and (concept-in-relationship-block)
             (or (concept-on-focus-line)
                 (concept-on-data-line)))
    (save-excursion
      (let ((i 0)
            (conc nil))
        (while (< i arg)
          (when (re-search-forward "^~" nil t)
            (setq i (1+ i))
            (forward-char 1)
            (setq conc (buffer-substring-no-properties (point) (line-end-position)))))
        conc))))

(defun concept-last-data-concept ()
  "Get the last concept before the current position if on a data line."
  (when (concept-in-relationship-block)
    (save-excursion
      (forward-line -1)
      (beginning-of-line)
      (when (and (not (concept-on-relationship-line)))
        (forward-char 2)
        (buffer-substring-no-properties (point) (line-end-position))))))

(defun concept-last-data-concept ()
  "Get the last concept before the current position if on a data line."
  (cond ((concept-in-resource-block)
         (save-excursion
           (concept-goto-current-focus)
           (concept-goto-next-resource)
           (forward-line -1)
           (end-of-line)
           (concept-current-concept)))
        ((concept-in-relationship-block)
         (save-excursion
           (forward-line -1)
           (beginning-of-line)
           (when (and (not (concept-on-relationship-line)))
             (forward-char 2)
             (buffer-substring-no-properties (point) (line-end-position)))))))

(defun concept-insert-concept-as-data ()
  "Repeat the current concept in focus as a data concept."
  ;; TODO: Document the difference between this and the -2 variant
  (interactive)
  (let ((last-concept (concept-last-concept)))
    (when last-concept
      (when (concept-on-data-line)
        (insert last-concept)))))

(defun concept-insert-focus-as-new (arg)
  "Repeat the current concept in focus as data.
With numeric prefix N, keep the last N parts; with -N, keep the
first N parts; with a plain \\[universal-argument], prompt for N
and drop the first N parts."
  (interactive "P")
  (unless (or (concept-on-resource-line)
              (concept-on-relationship-line)
              (concept-on-attribute-line))
    (let* ((drop         (and (consp arg)
                              (read-number "Drop first N parts: " 1)))
           (last-concept (if (or (concept-on-first-line-p)
                                 (concept-on-first-concept))
                             (concept-next-concept)
                           (concept-last-concept)))
           (last-part    (when last-concept
                           (if drop
                               (string-join
                                (nthcdr drop
                                        (string-split last-concept "-" t " +"))
                                "-")
                             (concept-remove-part
                              last-concept
                              (if (numberp arg) arg 0))))))
      (when last-concept
        (when (or (concept-on-data-line)
                  (concept-on-focus-line))
          (unless (and (concept-on-exposition-line)
                       (not (concept-inside-delimiters-p)))
            (insert last-part)))))))

(defun concept-insert-next-concept-as-data ()
  "Repeat the current concept in focus as a data concept."
  (interactive)
  (let ((next-concept (concept-next-concept)))
    (when next-concept
      (end-of-line)
      (insert next-concept))))

(defun concept-insert-next-concept-as-data-2 (arg)
  "Repeat the current concept in focus as a data concept.
With a prefix argument, take just the part of the concept which is
relevant."
  (interactive "P")
  (let ((next-concept (concept-next-concept))
        (k (if (numberp arg) arg 0)))
    (when next-concept
      (let ((next-part (concept-remove-part next-concept k)))
        (end-of-line)
        (insert next-part)))))

(defun concept-insert-concept-after-next-as-data ()
  "Repeat the current concept in focus as a data concept."
  (interactive)
  (let ((next-concept (concept-next-concept)))
    (when next-concept
      (end-of-line)
      (insert next-concept))))

(defun concept-insert-last-concept-as-focus ()
  "Insert the last concept mentioned into the current focus."
  (interactive)
  (let ((last-concept (concept-last-concept)))
    (when last-concept
      (end-of-line)
      (insert last-concept))))

(defun concept-insert-last-concept-as-focus-2 (arg)
  "Insert the last concept mentioned into the current focus."
  (interactive "P")
  (let ((last-concept (concept-last-concept))
        (k            (if (numberp arg) arg 0)))
    (when last-concept
      (let ((last-part    (concept-remove-part last-concept k)))
        (end-of-line)
        (insert last-part)))))

(defun concept-insert-next-concept-as-focus (arg)
  "Insert the next concept mentioned into the current focus."
  (interactive "P")
  (let ((next-concept (concept-next-concept))
        (k            (if (numberp arg) arg 0)))
    (when next-concept
      (let ((next-part    (concept-remove-part next-concept k)))
        (end-of-line)
        (insert next-part)))))

(defun concept-insert-last-concept-as-data ()
  "Repeat the last related data concept again as the starting text
for a new data concept

This happens in two ways:

1. When the line is currently blank then it inserts the previous
   concept leaving the cursor at the beginning.
2. When the line already has text, then it inserts the previous
   concept at the current point.

Note that I am not currently checking that the current point is valid.
That is up to the user at the moment!"
  (interactive)
  (let ((last-concept (concept-last-data-concept)))
    (when last-concept
      (let ((is-blank-line (concept-on-blank-line)))
        (when is-blank-line
          (end-of-line)
          (insert last-concept)
          (search-backward " ")
          (forward-char 1))
        (when (not is-blank-line)
          (insert last-concept))))))

(defun concept-remove-part (concept n)
  "Remove part of a concept following the convention."
  (let* ((parts (string-split concept "-" t " +"))
         (k     (length parts)))
    (if (or (eq n 0) (<= k (abs n)))
        concept
      (if (< n 0)
          (string-join (take (abs n) parts) "-")
        (string-join (reverse (take n (reverse parts))) "-")))))

(defun concept-add-concept-as-new ()
  "Append text to an existing concept at point.
Choose the new concept from initially ordered list of all concept."
  (interactive)
  (when (not (or (concept-on-resource-line)
                 (concept-on-relationship-line)
                 (concept-on-attribute-line)
                 (and (concept-on-exposition-line)
                      (not (concept-inside-delimiters-p)))))
    (let* ((choices (concept-find-all-concepts))
           (vertico-sort-function nil)
           (pick (completing-read
                  "Concept: "
                  choices
                  nil t nil)))
      (when (< 0 (length pick))
        (insert pick)
        (delete-horizontal-space)))))

(defun concept-insert-last-concept-as-new (arg)
  "Repeat the last related data concept again as the starting text
for a new concept.

This happens in two ways:

1. When the line is currently blank then it inserts the previous
   concept leaving the cursor at the beginning.
2. When the line already has text, then it inserts the previous
   concept at the current point.

Note that I am not currently checking that the current point is valid.
That is up to the user at the moment!

This version takes an optional argument for number to insert just the
tail end of the match. This can be helpful in some situations. It also
gives some leniency in the case you are editing a \\='new\\=' first data
concept in a relationship group where you already had another one
previously. In that case the command inserts the next data concept and
calls it the last data concept. Since this function is only used for
interactive editing by a user, this makes sense.

With a plain \\[universal-argument], prompt for N and drop the first
N parts instead of keeping the last N."
  (interactive "P")
  (unless (or (concept-on-resource-line)
              (concept-on-attribute-line)
              (and (concept-on-exposition-line)
                   (not (concept-inside-delimiters-p)))
              (concept-on-relationship-line))
    (let* ((drop         (and (consp arg)
                              (read-number "Drop first N parts: " 1)))
           (last-concept (or (and (concept-on-first-concept)
                                  (concept-next-focus))
                             (concept-last-data-concept)
                             (or (and (< 1 (concept-relationship-group-concept-count))
                                      (if (concept-on-last-concept)
                                          (concept-last-concept)
                                        (concept-next-data-concept)))
                                 (concept-next-focus))))
           (k            (if (numberp arg) arg 0)))
      (when last-concept
        (let ((is-blank-line (concept-on-blank-line))
              (last-part (if drop
                             (string-join
                              (nthcdr drop
                                      (string-split last-concept "-" t " +"))
                              "-")
                           (concept-remove-part last-concept k))))
          (when is-blank-line
            (end-of-line)
            (insert last-part)
            (search-backward " ")
            (forward-char 1))
          (when (not is-blank-line)
            (insert last-part)))))))

(defun concept-repeat-current-block ()
  "Repeat the current block again."
  (interactive)
  (let ((phrase (thing-at-point 'sexp t)))
    (save-excursion
      (outline-next-visible-heading 1)
      (beginning-of-line)
      (backward-char)
      (let ((p (point)))
        (re-search-backward "^[~@]")
        (kill-ring-save (point) p)
        (goto-char p)
        (newline)
        (yank)))
    (outline-next-visible-heading 1)
    (search-forward phrase nil t)
    (end-of-line)))

(defun concept-current-line-blank-p ()
  "Test if the current line is a blank line."
  (save-excursion
    (beginning-of-line)
    (looking-at-p "^[[:blank:]]*$")))

(defun concept-repeat-concept-as-focus ()
  "Repeat the current data concept as a focus concept.

This considers two distinct situations. Either the current line is the
last line in the current block, or it is not. If it is the last line,
then move down a line and yank the current relationship there. If it is
not the last line, then navigate to the next focus concept, go back a
line and then place the new focus concept before it. There is a slight
rub here as it's very possible for new concept maps to be editing the
last relationship block: in which case there is not next focus
concept. In that case, navigate to the last line and the file and if it
is blank, insert it. Otherwise, make a new line and insert it."
  (interactive)
  (let ((line-move-visual nil))
    (when (and
           (concept-in-relationship-block)
           (concept-on-data-line)
           (not (concept-on-relationship-line)))
      (beginning-of-line)
      (kill-ring-save (point) (line-end-position))
    ;;; When on the last line we make a new line
      (when (concept-in-relationship-block)
        (let ((has-next-focus (re-search-forward "^~" nil t)))
          (when (not has-next-focus)
            (end-of-line)
            (while (not (concept-current-line-blank-p))
              (if (concept-on-last-line-p)
                  (newline)
                (progn
                  (forward-line)
                  (end-of-line)))))))
      (forward-line -1)
      (end-of-line)
      (newline)
      (yank)
      (beginning-of-line)
      (delete-char 1)
      (insert "~")
      (end-of-line))))

(defun concept-repeat-focus-concept ()
  "Repeat the current focus concept on the next line."
  (interactive)
  (let ((line-move-visual nil))
    (when (concept-in-relationship-block)
      (concept-goto-current-focus)
      (beginning-of-line)
      (kill-ring-save (point) (line-end-position))
      (end-of-line)
      (let ((has-next-focus (re-search-forward "^~" nil t)))
        (when (not has-next-focus)
          (while (not (concept-current-line-blank-p))
            (if (concept-on-last-line-p)
                (newline)
              (forward-line)))))
      (forward-line -1)
      (end-of-line)
      (newline)
      (yank)
      (beginning-of-line)
      (delete-char 1)
      (insert "~")
      (end-of-line))))

(defun concept-fork-dwim ()
  "Create new blocks from the current block.
See also `concept-repeat-dwim' which repeats stuff at the same level of
the current data."
  (interactive)
  (cond ((concept-on-focus-line)
         (concept-repeat-focus-concept))
        ((concept-on-relationship-line)
         (cond ((= 1 (concept-relationship-group-count))
                (concept-repeat-current-block)
                (outline-end-of-subtree))
               ((save-excursion
                  (forward-line -1)
                  (concept-on-data-concept-line))
                (beginning-of-line)
                (let ((focus (concept-current-focus)))
                  (open-line 1)
                  (insert "~ " focus)))
               ((and (save-excursion
                       (forward-line -1)
                       (concept-on-focus-line))
                     (save-excursion
                       (forward-line)
                       (concept-goto-next-relationship-boundary)
                       (not (concept-on-focus-line))))
                (let ((focus (concept-current-focus)))
                  (concept-goto-next-relationship-boundary)
                  (when (concept-on-relationship-line)
                    (open-line 1)
                    (insert "~ " focus))))))
        ((concept-in-resource-block)
         (let ((resource (concept-current-resource-name)))
           (outline-end-of-subtree)
           (insert "\n@ " resource)))
        ((concept-on-data-concept-line)
         (let ((next-concept (concept-next-focus)))
           (concept-goto-next-relationship-boundary)
           (insert "~ " next-concept "\n")
           (backward-char)))
        (t (message "Not sure what to do yet!"))))

(defun concept-kill-concept-or-resource-data ()
  (end-of-line)
  (backward-sexp)
  (kill-line))

(defun concept-copy-data-dwim ()
  "Copy the data associated with a concept map element at point.
Unlike `concept-kill-data-dwim', this doesn't remove any data."
  (interactive)
  (save-excursion
    (cond ((and (concept-on-exposition-line)
                (concept-inside-delimiters-p))
           (let* ((opening (concept-current-delimiter))
                  (closing (concept-closing-delimiter opening))
                  (beg (search-backward opening (line-beginning-position) t))
                  (end (search-forward closing (line-end-position) t)))
             (copy-region-as-kill (1+ beg) (1- end))))
          ((concept-on-relationship-line)
           (end-of-line)
           (backward-sexp)
           (copy-region-as-kill (point) (line-end-position)))
          ((concept-on-attribute-line)
           (beginning-of-line)
           (re-search-forward "[ ]+")
           (let ((end (save-excursion
                        (search-forward ":" (line-end-position) t))))
             (copy-region-as-kill (point) (if end (1- end) (point-max)))))
          ((or (concept-on-concept-line)
               (concept-on-resource-line))
           (end-of-line)
           (backward-sexp)
           (copy-region-as-kill (point) (line-end-position)))))
  (message "Data copied to kill ring: %s"
           (replace-regexp-in-string
            "\n+" " "
            (truncate-string-to-width
             (string-trim (current-kill 0))
             60 nil nil " ... (truncated)"))))

(defun concept-kill-data-dwim ()
  "Kill just the data associated with a concept map element.
Unlike `concept-kill-dwim', this leaves the conceptual element entry in
place."
  (interactive)
  (cond ((and (concept-on-exposition-line)
              (concept-inside-delimiters-p))
         (let* ((opening (concept-current-delimiter))
                (closing (concept-closing-delimiter opening))
                (beg (search-backward opening (line-beginning-position) t))
                (end (search-forward closing (line-end-position) t)))
           (kill-region (1+ beg) (1- end))
           (backward-char)))
        ((concept-on-relationship-line)
         (end-of-line)
         (backward-sexp)
         (kill-line))
        ((concept-on-attribute-line)
         (beginning-of-line)
         (re-search-forward "[ ]+")
         (zap-up-to-char 1 ?\:))
        ((or (concept-on-concept-line)
             (concept-on-resource-line))
         (concept-kill-concept-or-resource-data))))

(defun concept-kill-all-resources ()
  "Kill all resources associated with the current idea."
  (interactive)
  (when (not (or (concept-in-relationship-block) (concept-in-resource-block)))
    (user-error "The cursor is not inside a valid idea!"))
  (if (= 0 (concept-resource-block-count))
      (user-error "The current idea has no resources attached to it!")
    (concept-goto-first-resource-block-in-idea)
    (let (beg end)
      (setq beg (line-beginning-position))
      (concept-goto-current-focus)
      (concept-end-of-subtree)
      (setq end (point))
      (kill-region beg end)
      (delete-line)
      (forward-line -1)
      (end-of-line))))

(defun concept-kill-dwim (arg)
  "Kill whole concept map elements.
When you don't want to kill the whole concept map element, call
`concept-kill-data-dwim' instead."
  (interactive "P")
  (when (derived-mode-p 'concept-mode)
    (cond ((concept-on-focus-line)
           (kill-region (line-beginning-position) (save-excursion (outline-end-of-subtree) (point)))
           (kill-line)
           (end-of-line))
          ((concept-on-relationship-line)
           (kill-region (line-beginning-position) (save-excursion (concept-goto-next-relationship-boundary) (point)))
           (forward-line -1)
           (end-of-line))
          ((concept-on-data-concept-line)
           (if arg
               (progn
                 (while (concept-on-data-concept-line)
                   (kill-whole-line)))
             (kill-whole-line))
           (when (not (concept-on-data-concept-line))
             (forward-line -1))
           (end-of-line))
          ((concept-on-resource-line)
           (if arg
               (concept-kill-all-resources)
             (concept-kill-resource)))
          ((concept-on-attribute-line)
           (kill-region
            (line-beginning-position)
            (save-excursion
              (concept-goto-next-attribute-boundary)
              (point)))
           (if arg
               (progn
                 (previous-line)
                 (end-of-line)
                 (when (concept-on-exposition-line)
                   (backward-char)))
             (let ((resource-line-end (save-excursion
                                        (concept-goto-last-resource)
                                        (end-of-line)
                                        (point))))
               (or (re-search-backward concept-attribute-group-line-regexp resource-line-end t)
                   (goto-char resource-line-end)))
             (end-of-line)))
          ((concept-on-exposition-line)
           (if arg
               (while (concept-on-exposition-line)
                 (kill-whole-line))
             (kill-whole-line))
           (if (and (concept-on-exposition-line)
                    (save-excursion
                      (forward-line -1)
                      (concept-on-attribute-line))
                    (save-excursion
                      (forward-line)
                      (not (concept-on-exposition-line))))
               (progn (end-of-line)
                      (backward-char))
             (forward-line -1)
             (end-of-line)
             (when (concept-on-exposition-line)
               (backward-char))))
          ((concept-in-temporary-block)
           (concept-kill-temporary-block-region))
          (t (kill-whole-line)
             (end-of-line)))))

(defun concept-relationship-block-has-blank-lines ()
  "Test whether the current relationship block has any blank lines."
  (when (concept-in-relationship-block)
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (catch 'found
        (while (concept-on-data-line)
          (when (concept-on-blank-line)
            (throw 'found t))
          (forward-line))))))

(defun concept-on-blank-exposition-line ()
  (and (concept-on-exposition-line)
       (string-match-p "^[[:space:]]*$" (concept-current-exposition))))

(defun concept-goto-next-blank-attribute-data ()
  "Navigate to the next blank attribute data line."
  (while (not (concept-on-blank-exposition-line))
    (forward-line))
  (beginning-of-line)
  (re-search-forward "[| ]+" (line-end-position) t)
  (forward-char))

(defun concept-goto-first-blank-line-in-block ()
  (if (concept-in-relationship-block)
      (concept-goto-current-focus)
    (concept-goto-current-resource))
  (concept-goto-next-blank-line))

(defun concept-insert-relationship-group-after* (relationship)
  (if (concept-on-blank-line)
      (end-of-line)
    (concept-insert-relationship-group relationship)))

(defun concept-insert-keyword-block-after* (keyword)
  (unless (concept-on-blank-exposition-line)
    (concept-goto-next-attribute-boundary)
    (backward-char)
    (concept-insert-keyword-block keyword)))

(defun concept-insert-relationship-group-at-end* (relationship)
  "Insert a new relationship group at the end of the relationship block.
Do this unless there is a blank data line. If there is, then go to the
first one of those instead of adding a new relationship."
  (when (concept-in-relationship-block)
    (if (concept-relationship-block-has-blank-lines)
        (concept-goto-first-blank-line-in-block)
      (concept-goto-last-line-in-relationship-block)
      (concept-insert-relationship-group relationship))))

(defun concept-resource-block-has-blank-data ()
  "Test whether the resource block has any blank data lines."
  (when (concept-in-resource-block)
    (save-excursion
      (concept-goto-current-resource)
      (forward-line)
      (catch 'found
        (while (and (not (eobp)) (concept-on-data-line))
          (when (concept-on-blank-exposition-line)
            (throw 'found t))
          (forward-line))))))

(defun concept-goto-first-blank-data-in-resource-block ()
  "Navigate to the first blank data line in the resource block."
  (when (concept-in-resource-block)
    (concept-goto-current-resource)
    (forward-line)
    (concept-goto-next-blank-attribute-data)))

(defun concept-insert-keyword-block-at-beginning* (keyword)
  "Insert a new relationship group at the beginning of the relationship
block. Do this unless there is a blank data line in the block. If there
is, then go to the first one of those instead of adding a new
relationship."
  (when (concept-in-resource-block)
    (if (concept-resource-block-has-blank-data)
        (concept-goto-first-blank-data-in-resource-block)
      (concept-goto-current-resource)
      (concept-insert-keyword-block keyword))))

(defun concept-insert-keyword-block-at-end* (keyword)
  "Insert a new relationship group at the end of the relationship block.
Do this unless there is a blank data line. If there is, then go to the
first one of those instead of adding a new relationship."
  (when (concept-in-resource-block)
    (if (concept-resource-block-has-blank-data)
        (concept-goto-first-blank-data-in-resource-block)
      (concept-end-of-subtree)
      (concept-insert-keyword-block keyword))))

(defun concept-repeat-dwim (arg)
  "Repeat what I mean to repeat.
This largely operates below the current line."
  (interactive "p")
  (let ((inhibit-message t))
    (cond ((concept-on-focus-line)
           (concept-repeat-focus-concept))
          ((concept-on-relationship-line)
           (let ((rel (concept-current-relationship))
                 (rels (concept-get-concept-block-relationships)))
             (cond ((and (string= "take" rel)
                         (not (member "give" rels)))
                    (concept-insert-relationship-group-at-end* "give"))
                   ((and (string= "give" rel)
                         (not (member "make" rels)))
                    (concept-insert-relationship-group-at-end* "make"))
                   ((and (string= "give" rel)
                         (not (member "take" rels)))
                    (concept-insert-relationship-group-at-end* "take"))
                   ((and (string= "have" rel)
                         (not (member "hold" rels)))
                    (concept-insert-relationship-group-at-end* "hold"))
                   ((and (string= "include" rel)
                         (not (member "have" rels)))
                    (concept-insert-relationship-group-at-end* "have"))
                   (t
                    (concept-insert-relationship-group-at-end* "include")))))
          ((concept-on-exposition-line)
           (let ((key (concept-current-attribute))
                 (keys (concept-resource-block-keys)))
             (cond ((and (string= "question" key)
                         (not (member "answer" keys)))
                    (concept-insert-keyword-block-after* "answer"))
                   ((and (member key (list "line" "search-phrase"))
                         (not (or (member "file-name" keys)
                                  (member "file" keys)))
                         (member "emacs-package" keys))
                    (concept-insert-keyword-block-after* "file-name"))
                   ((and (string= "emacs-package" key)
                         (not (member "file-name" keys)))
                    (concept-insert-keyword-block-after* "file-name"))
                   ((and (string= "shell-command" key)
                         (not (member "dont-run" keys)))
                    (concept-insert-keyword-block-after* "dont-run"))
                   ((and (string= "shell-command" key)
                         (member "dont-run" keys)
                         (not (member "prompt" keys)))
                    (concept-insert-keyword-block-after* "prompt"))
                   ((and (string= "file-name" key)
                         (not (member "emacs-package" keys)))
                    (concept-insert-keyword-block-after* "emacs-package"))
                   ((and (not (member "search-phrase" keys))
                         (member key (list "man" "file-name" "info")))
                    (concept-insert-keyword-block-after* "search-phrase"))
                   (t
                    (concept-insert-keyword-block-after* "note")))))
          ((concept-on-resource-line)
           (let ((resource (concept-current-resource)))
             (outline-end-of-subtree)
             (when (not (concept-current-line-empty-p))
               (newline))
             (insert "@ " resource)))
          ((concept-on-attribute-line)
           (let ((key (concept-current-attribute)))
             (cond ((string= key "question")
                    (concept-insert-keyword-block-at-end* "answer"))
                   (t
                    (concept-insert-keyword-block-at-end* "note")))))
          ((concept-on-data-concept-line)
           (if (eq arg 1)
               (concept-repeat-concept-as-focus)
             (let ((rel (concept-current-relationship))
                   (rels (concept-get-concept-block-relationships)))
               (cond ((and (string= rel "take")
                           (not (member "give" rels)))
                      (concept-insert-relationship-group-after* "give"))
                     ((and (string= rel "include")
                           (not (member "have" rels)))
                      (concept-insert-relationship-group-after* "have"))
                     ((and (string= rel "have")
                           (not (member "hold" rels)))
                      (concept-insert-relationship-group-after* "hold"))
                     (t (concept-insert-relationship-group-after* "include"))))))
          (t
           (concept-repeat-concept-as-focus)))))

(defun concept-add-data-below ()
  "Add a new data line above the current line."
  (interactive)
  (when (and (concept-on-data-line)
             (not (concept-on-relationship-line))
             (not (concept-on-attribute-line)))
    (end-of-line)
    (newline)
    (insert "| ")))

(defun concept-add-dwim (arg)
  "Add what I mean to add.
This largely operates above the current line unless the prefix arg is
supplied, in which case it goes below."
  (interactive "p")
  (beginning-of-line)
  (let ((p (thing-at-point 'symbol t)))
    (cond ((concept-on-first-line-p)
           (beginning-of-line)
           (open-line 1)
           (insert "~ "))
          ((concept-on-resource-line)
           (if (eq 1 arg)
               (progn
                 (beginning-of-line)
                 (open-line 1)
                 (insert "@ "))
             (concept-insert-keyword-block-at-beginning* "note")))
          ((and (concept-on-focus-line)
                (eq 1 arg))
           (concept-add-concept))
          ((concept-in-relationship-block)
           (if (eq 1 arg)
               (concept-add-data)
             (concept-add-new-data nil)))
          ((concept-on-attribute-line)
           (cond ((eq 1 arg)
                  (if (concept-resource-block-has-blank-data)
                      (concept-goto-first-blank-data-in-resource-block)
                    (concept-add-data)
                    (concept-insert-keyword-block "note")
                    (forward-line -2)
                    (kill-whole-line)
                    (forward-line 2)
                    (backward-char 2)))
                 (t
                  (concept-insert-keyword-block-after* "note"))))
          ((concept-on-blank-exposition-line)
           (beginning-of-line)
           (re-search-forward "[^| ]" (line-end-position) t))
          ((concept-on-exposition-line)
           (if (concept-resource-block-has-blank-data)
               (concept-goto-first-blank-data-in-resource-block)
             (if (/= 1 arg)
                 (concept-add-new-data nil)
               (concept-add-data))
             (insert "{}")
             (backward-char)))
          ((not (or (concept-in-resource-block)
                    (concept-in-relationship-block)))
           (if (eq 1 arg)
               (beginning-of-line)
             (end-of-line))
           (open-line 1)
           (when (not (eq 1 arg))
               (forward-line)))
          (t (if (eq 1 arg)
                 (concept-add-data)
               (concept-add-new-data nil))))))

(defun concept-toggle-attribute-relationship ()
  "Toggle between an attribute and a relationship.
An attribute has a colon at the end of the statement. A
relationship has a colon at the beginning of the statement."
  (when (concept-on-data-line)
    (save-excursion
    (let ((is-relationship (concept-on-relationship-line))
          (is-attribute (concept-on-attribute-line))
          (beg (line-beginning-position))
          (end (line-end-position)))
      (when is-relationship
        (replace-regexp-in-region ":" "" beg end)
        (end-of-line)
        (insert ":")
        (replace-regexp-in-region " +:" ":" beg end))
      (when is-attribute
        (replace-regexp-in-region ":" "" beg end)
        (replace-regexp-in-region "[|] *" "| :" beg end))))))

(defun concept-looks-like-concept ()
  (or (concept-on-focus-line)
      (concept-on-data-concept-line)
      (concept-on-resource-line)
      (string-match-p concept-subject-or-object-line-regexp (concept-current-line))))

(defun concept-toggle-focus-data ()
  "Toggle between concept focus and data in a concept map file."
  (when (concept-looks-like-concept)
    (save-excursion
      (beginning-of-line)
      (if (concept-current-line-blank-p)
          (insert "|")
        (let ((p (string (char-after (point)))))
          (if (equal "|" p)
              (progn
                (delete-char 1)
                (insert "~"))
            (progn
              (delete-char 1)
              (insert "|"))))))))

(defun concept-on-attribute-or-relationship-line ()
  "Test if the current line is an attribute or relationship line."
  (or (concept-on-attribute-line)
      (concept-on-relationship-line)))

(defun concept-toggle-context ()
  (interactive)
  (save-excursion
    (if (concept-on-attribute-or-relationship-line)
        (concept-toggle-attribute-relationship)
      (concept-toggle-focus-data))))

(defun concept-cycle-context-0 ()
  "Rotate the sigil used to identify the meaning of the line in a concept map file."
  (interactive)
  (save-excursion
    (beginning-of-line)
    (let ((p (thing-at-point 'symbol t)))
      (cond ((equal "|" p)
             (delete-char 1)
             (insert "~"))
            ((equal "~" p)
             (delete-char 1)
             (insert "@"))
            ((equal "@" p)
             (delete-char 1)
             (insert "|"))))))

(defun concept-cycle-relationships ()
  "Cycle between possible relationships."
  (when (concept-on-relationship-line)
    (let* ((relationships (concept-find-all-relationships))
           (current       (concept-current-relationship))
           (list-pos      (seq-position relationships current))
           (N             (length relationships)))
      (end-of-line)
      (backward-sexp)
      (kill-line)
      (insert (nth (if (eq list-pos (1- N)) 0 (1+ list-pos)) relationships))
      (end-of-line))))

(defun concept-cycle-context ()
  "Rotate the sigil used to identify the meaning of the line in a concept map file."
  (interactive)
  (save-excursion
    (beginning-of-line)
    (let ((beg (line-beginning-position))
          (end (line-end-position))
          (fst (string (char-after (line-beginning-position)))))
      (when (or (concept-on-focus-line)
                (and (concept-on-data-line) (concept-on-concept-line))
                (concept-on-resource-line)
                (and (concept-in-resource-block)
                     (concept-on-data-line)
                     (or (concept-on-blank-line)
                         (concept-on-concept-or-resource-looking-line))))
        (cond ((equal "|" fst)
               (delete-char 1)
               (insert "@"))
              ((equal "~" fst)
               (delete-char 1)
               (insert "|"))
              ((equal "@" fst)
               (delete-char 1)
               (insert "~"))
              (t
               (insert "|")
               (newline))))
      (when (concept-on-relationship-line)
        (concept-cycle-relationships))
      (when (concept-on-exposition-line)
        (concept-cycle-expression-brackets)
        (end-of-line)
        (backward-char)))))

(defun concept--count-hyphens-per-string (strings)
  "Return a list containing the number of hyphens in each string in STRINGS."
  (seq-map
   (lambda (string)
     (seq-count
      (lambda (character)
        (eq character ?-))
      string))
   strings))

(defun concept-word-length (string)
  "Measure the length of a concept by how many `words' it has."
  (1+ (seq-count (lambda (c) (eq c ?\-)) string)))

(defun concept--max-words (list-of-strings)
  (1+ (seq-max (concept--count-hyphens-per-string list-of-strings))))

(defun concept--prefix-before-include (string includes &optional offset)
  "Return the part of STRING before its first INCLUDE substring match.
Optionally move the ending of the substring by a fixed OFFSET."
  (catch 'found
    (dolist (include includes)
      (when (string-match (regexp-quote include) string)
        (let ((beg (match-beginning 0)))
          (when (< 0 beg)
            (throw 'found (substring string 0 (+ offset (match-beginning 0))))))))))

(defun concept--insert-into (list pos element)
  "Insert ELEMENT into LIST at zero-based POS."
  (if (= pos 0)
      (cons element list)
    (let ((prev (nthcdr (1- pos) list)))
      (unless prev
        (error "Position out of range"))
      (setcdr prev (cons element (cdr prev)))
      list)))

(defun concept-make-tempel-solo-relationship-template (core-def X)
  (format "~ %s\n| :include\n| %s-%s"
          core-def X core-def))

(defun concept-make-tempel-inner-solo-relationship-template (core-def X &optional pos)
  (when (null pos)
    (setq pos 0))
  (when (stringp pos)
    (setq pos (string-to-number pos)))
  (let* ((parts (string-split core-def "-"))
         (new-def (mapconcat #'identity (concept--insert-into parts pos X) "-")))
    (format "~ %s\n| :include\n| %s"
            core-def new-def)))

(defun concept--make-singular (name)
  (if (string-suffix-p "s" name)
      (substring name 0 (1- (length name)))
    name))

(defun concept-expand-list-relationships (subject relationship &rest objects)
  "Expand a list of things into a relationship block.
These are general not obviously related concepts where you just
enumerate the relationships."
  (concat (format "~ %s" subject)
          (format "\n| :%s" relationship)
          "\n| "
          (mapconcat
           (lambda (object)
             (string-replace " " "-" object))
           objects
           "\n| ")))

(defun concept-expand-list-relationships-harness (data)
  "Template harness around `concept-expand-list-relationships'."
  (let* ((args (concept-funcall-with-string-args #'list data))
         (n    (length args)))
    (if (< n 3)
        (format "Please supply 3 or more arguments! Only %d have been supplied so far." n)
      (concept-funcall-with-string-args
       #'concept-expand-list-relationships
       data))))

(defun concept-expand-feature-relationships (concept relationship &rest features)
  "Construct a relationship block with FEATURES of a CONCEPT.
Given the concept `cats', this makes relationship blocks holding
relationships like `cat-furr' and `cat-claws'."
  (let* ((singular (concept--make-singular concept)))
    (concat (format "~ %s\n| :%s\n"
                    concept relationship)
            "| "
            (mapconcat (lambda (feature)
                         (format "%s-%s" singular feature))
                       features
                       "\n| "))))

(defconst concept--number-to-english-ones
  ["zero" "one" "two" "three" "four" "five" "six"
   "seven" "eight" "nine" "ten" "eleven" "twelve"
   "thirteen" "fourteen" "fifteen" "sixteen"
   "seventeen" "eighteen" "nineteen"]
  "English names for numbers from zero to nineteen.")

(defconst concept--number-to-english-tens
  [nil nil "twenty" "thirty" "forty" "fifty"
       "sixty" "seventy" "eighty" "ninety"]
  "English names for tens-prefixes.
Non-negative numbers less than 19 have no tens prefixes. This is the
reason the first two entries of the vector are nil. The first entry
concerns the numbers 0-9 while the second concerns the numbers 10-19.")

(defconst concept--number-to-english-scales
  ["" "thousand" "million" "billion" "trillion"
   "quadrillion" "quintillion" "sextillion"
   "septillion" "octillion" "nonillion" "decillion"
   "undecillion" "duodecillion" "tredecillion"
   "quattuordecillion" "quindecillion"
   "sexdecillion" "septendecillion" "octodecillion"
   "novemdecillion" "vigintillion"]
  "The large number names for numbers said in english.
These apply to numbers with values greater than or equal to: (exp 10 (*
3 i)).")

(defun concept--number-to-english-under-1000 (n)
  "Spell out non-negative integer N, where N is less than 1000."
  (let (parts)
    (when (>= n 100)
      (setq parts
            (append parts
                    (list (concat
                           (aref concept--number-to-english-ones (/ n 100))
                           "-hundred"))))
      (setq n (% n 100))
      (when (< 0 n)
        (setq parts (append parts (list "and")))))
    (when (>= n 20)
      (setq parts
            (append parts
                    (list (aref concept--number-to-english-tens (/ n 10)))))
      (setq n (% n 10)))
    (when (> n 0)
      (setq parts
            (append parts
                    (list (aref concept--number-to-english-ones n)))))
    (mapconcat #'identity parts "-")))

(defun concept-number-to-english (n)
  "Spell non-negative integer N in English, through decillion."
  (unless (and (integerp n) (>= n 0))
    (error "Expected a non-negative integer: %S" n))
  (if (= n 0)
      "zero"
    (let ((group-index 0)
          parts)
      (while (> n 0)
        (let ((group (% n 1000)))
          (when (< 0 group)
            (when (<= (length concept--number-to-english-scales) group-index)
              (error "Number exceeds supported scale names!"))
            (setq parts
                  (cons (concat
                         (if (and (= group-index 0)
                                  (< 0 (/ n 1000))
                                  (<  group 100))
                             "and-"
                           "")
                         (concept--number-to-english-under-1000 group)
                         (if (= group-index 0)
                             ""
                           (concat "-"
                                   (aref concept--number-to-english-scales
                                         group-index))))
                        parts)))
        (setq n (/ n 1000)
              group-index (1+ group-index))))
      (mapconcat #'identity parts "-"))))

(defconst concept--number-to-english-values
  '(("zero"      . 0)
    ("one"       . 1)
    ("two"       . 2)
    ("three"     . 3)
    ("four"      . 4)
    ("five"      . 5)
    ("six"       . 6)
    ("seven"     . 7)
    ("eight"     . 8)
    ("nine"      . 9)
    ("ten"       . 10)
    ("eleven"    . 11)
    ("twelve"    . 12)
    ("thirteen"  . 13)
    ("fourteen"  . 14)
    ("fifteen"   . 15)
    ("sixteen"   . 16)
    ("seventeen" . 17)
    ("eighteen"  . 18)
    ("nineteen"  . 19)
    ("twenty"    . 20)
    ("thirty"    . 30)
    ("forty"     . 40)
    ("fifty"     . 50)
    ("sixty"     . 60)
    ("seventy"   . 70)
    ("eighty"    . 80)
    ("ninety"    . 90)))

(defconst concept--number-to-english-scale-values
  '(("thousand"    . 1000)
    ("million"     . 1000000)
    ("billion"     . 1000000000)
    ("trillion"    . 1000000000000)
    ("quadrillion" . 1000000000000000)
    ("quintillion" . 1000000000000000000)
    ("sextillion"  . 1000000000000000000000)
    ("septillion"  . 1000000000000000000000000)
    ("octillion"   . 1000000000000000000000000000)
    ("nonillion"   . 1000000000000000000000000000000)
    ("decillion"   . 1000000000000000000000000000000000)))

(defun concept-english-to-number (words)
  "Convert hyphenated English number WORDS to a non-negative integer."
  (unless (stringp words)
    (error "Expected a string: %S" words))
  (let ((tokens (split-string (downcase words) "[- \t\n]+" t))
        (total 0)
        (current 0))
    (dolist (word tokens)
      (cond
       ((equal word "and"))
       ((equal word "hundred")
        (setq current (* (max current 1) 100)))
       ((assoc word concept--number-to-english-scale-values)
        (setq total
              (+ total
                 (* (max current 1)
                    (cdr (assoc word concept--number-to-english-scale-values)))))
        (setq current 0))
       ((assoc word concept--number-to-english-values)
        (setq current
              (+ current (cdr (assoc word concept--number-to-english-values)))))
       (t
        (error "Unrecognized number word: %s" word))))
    (+ total current)))

(defconst concept--roman-numerals
  '((1000 . "M")
    (900 . "CM")
    (500 . "D")
    (400 . "CD")
    (100 . "C")
    (90 . "XC")
    (50 . "L")
    (40 . "XL")
    (10 . "X")
    (9 . "IX")
    (5 . "V")
    (4 . "IV")
    (1 . "I"))
  "Simplified roman numeral lookup table.")

(defun concept-number-to-roman (n)
  "Convert positive integer N to a Roman numeral using repeated M's."
  (unless (and (integerp n) (<= 1 n))
    (error "Expected a positive integer: %S" n))
  (let ((remaining n)
        (result "")
        (values concept--roman-numerals))
    (dolist (entry values)
      (while (<= (car entry) remaining)
        (setq result (concat result (cdr entry))
              remaining (- remaining (car entry)))))
    result))

(defun concept-roman-to-number (roman)
  "Convert a standard Roman numeral string ROMAN to an integer."
  (unless (and (stringp roman) (> (length roman) 0))
    (error "Expected a non-empty Roman numeral string: %S" roman))
  (let* ((roman (upcase roman))
         (values '((?I . 1) (?V . 5) (?X . 10) (?L . 50)
                   (?C . 100) (?D . 500) (?M . 1000)))
         (i 0)
         (total 0))
    (while (< i (length roman))
      (let* ((current (cdr (assq (aref roman i) values)))
             (next (if (< (1+ i) (length roman))
                       (cdr (assq (aref roman (1+ i)) values))
                     0)))
        (unless current
          (error "Invalid Roman numeral character: %c" (aref roman i)))
        (unless (or (= next 0)
                    (assq (aref roman (1+ i)) values))
          (error "Invalid Roman numeral character: %c"
                 (aref roman (1+ i))))
        (if (< current next)
            (setq total (- total current))
          (setq total (+ total current)))
        (setq i (1+ i))))
    (unless (equal roman (concept-number-to-roman total))
      (error "Not a standard Roman numeral: %s" roman))
    total))

(defconst concept--english-ordinal-irregular
  '(("one"         . "first")
    ("two"         . "second")
    ("three"       . "third")
    ("five"        . "fifth")
    ("eight"       . "eighth")
    ("nine"        . "ninth")
    ("twelve"      . "twelfth")
    ("twenty"      . "twentieth")
    ("thirty"      . "thirtieth")
    ("forty"       . "fortieth")
    ("fifty"       . "fiftieth")
    ("sixty"       . "sixtieth")
    ("seventy"     . "seventieth")
    ("eighty"      . "eightieth")
    ("ninety"      . "ninetieth")
    ("hundred"     . "hundredth")
    ("thousand"    . "thousandth")
    ("million"     . "millionth")
    ("billion"     . "billionth")
    ("trillion"    . "trillionth")
    ("quadrillion" . "quadrillionth")
    ("quintillion" . "quintillionth")
    ("sextillion"  . "sextillionth")
    ("septillion"  . "septillionth")
    ("octillion"   . "octillionth")
    ("nonillion"   . "nonillionth")
    ("decillion"   . "decillionth")))

(defun concept-english-to-ordinal-english (words)
  "Convert cardinal number WORDS to its ordinal form."
  (let* ((parts (split-string (downcase words) "-"))
         (last-word (car (last parts)))
         (irregular (assoc last-word concept--english-ordinal-irregular)))
    (unless parts
      (error "Expected a non-empty number string"))
    (setcar (last parts)
            (if irregular
                (cdr irregular)
              (concat last-word "th")))
    (mapconcat #'identity parts "-")))

(defun concept-ordinal-english-to-english (words)
  "Convert ordinal number WORDS to its cardinal form."
  (let* ((parts (split-string (downcase words) "-"))
         (last-word (car (last parts)))
         (irregular (rassoc last-word concept--english-ordinal-irregular))
         (cardinal
          (cond
           (irregular (car irregular))
           ((string-suffix-p "th" last-word)
            (substring last-word 0 -2))
           (t (error "Unrecognized ordinal word: %s" last-word)))))
    (unless parts
      (error "Expected a non-empty ordinal number string"))
    (setcar (last parts) cardinal)
    (mapconcat #'identity parts "-")))

(defun concept-number-to-ordinal-string (n)
  "Return non-negative integer N as an ordinal string, e.g. 2nd."
  (unless (and (integerp n) (>= n 0))
    (error "Expected a non-negative integer: %S" n))
  (let ((suffix
         (if (and (<= 11 (% n 100))
                  (<= (% n 100) 13))
             "th"
           (pcase (% n 10)
             (1 "st")
             (2 "nd")
             (3 "rd")
             (_ "th")))))
    (format "%d%s" n suffix)))

(defun concept--pad-number (number width)
  "Pad a number with leading zeros to keep the same length string."
  (format (format "%%0%dd" width) number))

(defun concept-expand-ordered-relationships (subject &optional relationship category from count width roman word rank)
  "Construct a relationship block with ordered subjects.
The focus concept is SUBJECT. The relationship is RELATIONSHIP, which is
optional and will be `include' if not supplied. An optional CATEGORY can
be included as well which puts a prefix on the on generated data
concepts. The CATEGORY variable is useful for situations like:
`type-II-civilizations' on the Kardashev scale. Here CATEGORY is `type'.

This supports the most common ways of expressing numbers in English (and
Roman). Passing ROMAN will make roman numbers. Passing WORD will
transform numbers into words. Passing rank will turn numbers into
strings. If WORD and RANK are both non-nil, then the rank will be given
in english ordinal form like: ninetieth. Otherwise, numbers are given
using Arabic numerals. These can have zero padding if WIDTH is supplied
a positive integer. This can be useful when preserving order in lists
with more than 10 elements. Counting begins at 1 by default, unless FROM
is supplied another non-negative number like 0. This is useful for
passing in scientific laws such as: `zeroth-laws-of-thermodynamics'."
  (when (null relationship)
    (setq relationship "include"))
  (when (and roman word)
    (user-error "Cannot specify both words and roman numerals at the same time!"))
  (when (and roman rank)
    (user-error "Roman numerals do not support ranking!"))
  (when (null count)
    (setq count 1))
  (when (< count 1)
    (setq count 1))
  (when (null from)
    (setq from 1))
  (let ((max-number (+ from count -1)))
    (when (and (null width) (not (or roman word)))
      (setq width (length (number-to-string max-number))))
    (concat
     (format "~ %s\n| :%s\n" subject relationship)
     (let ((idx (number-sequence from max-number)))
       (mapconcat
        (lambda (i)
          (if rank
              (if category
                  (format "| %s-%s-%s"
                          (if word
                              (concept-english-to-ordinal-english
                               (concept-number-to-english i))
                            (concept-number-to-ordinal-string i))
                          category
                          subject)
                (format "| %s-%s"
                        (if word
                            (concept-english-to-ordinal-english
                             (concept-number-to-english i))
                          (concept-number-to-ordinal-string i))
                        subject))
            (if category
                (format "| %s-%s-%s"
                        category
                        (cond (roman (concept-number-to-roman i))
                              (word (concept-number-to-english i))
                              (t (concept--pad-number i width)))
                        subject)
              (format "| %s-%s"
                      (cond (roman (concept-number-to-roman i))
                            (word  (concept-number-to-english i))
                            (t (concept--pad-number i width)))
                      subject))))
        idx
        "\n")))))

(defun concept-expand-ordered-relationships-harness (data)
  "Helper function for building a tempel template for ordered lists given DATA."
  (concept-funcall-with-string-args #'concept-expand-ordered-relationships data))

(defun concept-expand-sibling-relationships (parent subject relationship &rest objects)
  "Construct a relationship block with shared PARENT and RELATIONSHIP, a
primary SUBJECT, and one or more OBJECTS."
  (concat (format "~ %s-%s\n| :%s"
                  parent subject relationship)
          "\n| "
          (mapconcat
           (lambda (object)
             (format "%s-%s" parent object))
           objects
           "\n| ")))

(defun concept-expand-categorized-relationships (concept relationship &rest categories)
  "Construct a relationship block with outer defined classes.
Compare this with `concept-expand-categorized-inner-relationships'. See
also `concept-consult-yank-from-categories' which auto-completes those
category groups that already exist."
  (concat
   (format "~ %s\n| :%s"
           concept relationship)
   "\n| "
   (mapconcat
    (lambda (category)
      (format "%s-%s" category concept))
    categories
    "\n| ")))

(defun concept-expand-defined-relationships (concept relationship preposition feature &rest attributes)
  ""
  (concat
   (format "~ %s\n| :%s"
           concept relationship)
   "\n| "
   (mapconcat
    (lambda (attribute)
      (format "%s-%s-%s-%s"
              concept preposition attribute feature))
    attributes
    "\n| ")))

(defun concept-expand-related-relationships (concept relationship category &rest qualification)
  "Construct a relationship block with inner defined classes."
  (concat
   (format "~ %s\n| :%s"
           concept relationship)
   "\n| "
   (mapconcat
    (lambda (category)
      (format "%s-%s-%s" category extension concept))
    categories
    "\n| ")))

(defun concept-expand-qualified-relationships (subject relationship object category &rest qualifiers)
  "Expand qualified relationship blocks."
  (concat
   (format "~ %s\n| :%s\n"
           subject relationship)
   "| "
   (mapconcat
    (lambda (qualifier)
      (format "%s-%s-%s"
              qualifier category object))
    qualifiers
    "\n| ")))

(defun concept--combinations (items n)
  "Return all combinations of N items from ITEMS, preserving their order."
  (cond
   ((= n 0) (list nil))
   ((or (< n 0) (< (length items) n)) nil)
   (t
    (append
     (mapcar (lambda (combination)
               (cons (car items) combination))
             (concept--combinations (cdr items) (1- n)))
     (concept--combinations (cdr items) n)))))

(defun concept--first-duplicate (strings)
  "Return the first string in STRINGS that appears more than once, or nil."
  (let ((seen (make-hash-table :test #'equal))
        duplicate)
    (while (and strings (not duplicate))
      (let ((string (pop strings)))
        (if (gethash string seen)
            (setq duplicate string)
          (puthash string t seen))))
    duplicate))

(defvar-local concept-combinatorial-groups-list
    nil
  "List of lists of strings from the same combinatorial group.
For example, hot and cold are from the same group of temperature
qualities. Likewise, still and running are qualities of liquid water.
In this example, a valid value for this variable would be:

   `(list (list \"hot\" \"cold\") (list \"still\" \"running\"))'

Then when you call `concept-expand-combinatorial-relationships' with
these categories it will automatically exclude cold-hot relationship
categories leaving you with only the intuitively reasonable
combinations.

The data inside of this variable should conform to the specifications of
either `concept--list-of-nonempty-string-lists-p' or `nil'. This allows
for the inclusion of special data in the string lists which does not
always get displayed, such as `@stash' and `@group~color' for
example. The convention is that these are configuration data types
classified as `cflag', `ckv', or `ctriple'.")

(defvar-local concept-combinatorial-exclusions-list
    nil
  "List of lists of strings which hold explicitly disallowed combinations.
For example, while cold, still, and murky are all in different
combinatorial groups, the combination of all three together can be
explicitly disallowed (since in this case cold still water is less
likely to be murky because the silt and sediment have ample time to
settle.")

(defun concept--shares-only-one-element-from-each-group-p (items groups)
  "Return non-nil if ITEMS has at most one member of each group in GROUPS."
  (not
   (seq-some
    (lambda (group)
      (< 1 (seq-count (lambda (item) (member item group)) items)))
    groups)))

(defun concept--does-not-share-all-elements-of-any-group-p (items groups)
  "Return non-nil if ITEMS does not contain every member of any group in GROUPS."
  (not
   (seq-some
    (lambda (group)
      (seq-every-p (lambda (item) (member item items)) group))
    groups)))

(defun concept-is-valid-combination-p (combination)
  "Test if COMBINATION is valid according to the contents of
`concept-combinatorial-groups-list'."
  (and
   (concept--shares-only-one-element-from-each-group-p
    combination
    concept-combinatorial-groups-list)
   (concept--does-not-share-all-elements-of-any-group-p
    combination
    concept-combinatorial-exclusions-list)))

(defvar-local concept-combinatorial-inclusion-predicate
  #'concept-is-valid-combination-p
  "Inclusion predicate function for keeping meaningful combinatorial pairs.")

(defvar-local concept-combinatorial-less-than-p
    #'string-lessp
  "Default string ordering comparison function for defining the ordering of combinations.")

(defun concept--list-of-nonempty-string-lists-p (x)
  "Test if variable X holds lists of non-empty strings with no spaces."
  (and (not (null x))
       (listp x)
       (seq-every-p
        (lambda (y)
          (and (listp y)
               (< 0 (length y))
               (< 0 (length (concept--clean-list y)))
               (seq-every-p
                (lambda (z)
                  (and (stringp z)
                       (not (string-empty-p z))
                       (not (string-match-p " " z))))
                y)))
        x)))

(define-derived-mode concept-string-group-view-mode tabulated-list-mode
  "String Group Lists"
  "View lists of lists of strings as a table."
  (setq tabulated-list-format
        [("Group" 8 t)
         ("List" 0 nil)])
  (setq tabulated-list-padding 2)
  (tabulated-list-init-header))

(defun concept-view-combinatorial-groups-list ()
  "Display `concept-combinatorial-groups-list' in a tabulated-list buffer."
  (interactive)
  (if (not (null concept-combinatorial-groups-list))
      (let ((table-buffer (get-buffer-create "*Combinatorial Groupings*"))
            (table concept-combinatorial-groups-list)
            (group 0)
            (map-buffer (current-buffer)))
        (with-current-buffer table-buffer
          (concept-string-group-view-mode)
          (setq tabulated-list-entries
                (mapcar
                 (lambda (entries)
                   (setq group (1+ group))
                   (list group
                         (vector (number-to-string group)
                                 (mapconcat #'identity entries " "))))
                 table))
          (tabulated-list-print t))
        (pop-to-buffer table-buffer))
    (message "No combinatorial groupings setup. Table empty!")))

(defun concept-view-combinatorial-exclusions-list ()
  "Display `concept-combinatorial-exclusions-list' in a tabulated-list buffer."
  (interactive)
  (if (not (null concept-combinatorial-exclusions-list))
      (let ((table-buffer (get-buffer-create "*Combinatorial Exclusions*"))
            (table concept-combinatorial-exclusions-list)
            (group 0)
            (map-buffer (current-buffer)))
        (with-current-buffer table-buffer
          (concept-string-group-view-mode)
          (setq tabulated-list-entries
                (mapcar
                 (lambda (entries)
                   (setq group (1+ group))
                   (list group
                         (vector (number-to-string group)
                                 (mapconcat #'identity entries " "))))
                 table))
          (tabulated-list-print t))
        (pop-to-buffer table-buffer))
    (message "No combinatorial exclusions setup. Table empty!")))

(defun concept--clean-list (list)
  "Clean up a list of strings.

This was designed for editing lists of lists of strings."
  (seq-remove
   (lambda (x)
     (or (null x)
         (string-match-p concept-string-list-config-regexp x)))
   (flatten-list list)))

(defun concept--parse-plain-data (string)
  (if (string-prefix-p "@" string)
      (cons nil (substring string 1))
    (cons t string)))

(defun concept--string-list-parse-plain-data (list &optional class)
  "Parse normal data from a string list."
  (when (null class)
    (setq class (concept--string-list-classify-data list)))
  (mapcar
   #'concept--parse-plain-data
   (concept--string-list-filter-class
    list class '(plain word phrase capital))))

(defun concept--string-list-parse-number-data (list &optional class)
  "Parse numbers to strings."
  (when (null class)
    (setq class (concept--string-list-classify-data list)))
  (mapcar
   #'string-to-number
   (mapcar
    (lambda (i)
      (nth i list))
    (concept--string-list-filter-class
     list class
     '(natnum nonpos number)))))

(defun concept--parse-bin-oct-or-hex-data (string)
  "Parse strings containing binary, octal, and hex data into numbers."
  (when (stringp string)
    (cond ((seq-some
            (lambda (pre)
              (string-prefix-p pre string))
            (list "0x" "0X"))
           (concat "#x" (substring string 2)))
          ((seq-some
            (lambda (pre)
              (string-prefix-p pre string))
            (list "0b" "0B"))
           (concat "#b" (substring string 2)))
          ((seq-some
            (lambda (pre)
              (string-prefix-p pre string))
            (list "0o" "0O"))
           (concat "#o" (substring string 2)))
          ((string-prefix-p "0" string)
           (concat "#o" (substring string 1)))
          (t string))))

(defun concept--string-list-parse-bin-oct-or-hex-data (list &optional class)
  "Parse strings containing binary, octal, and hex data into numbers."
  (when (null class)
    (setq class (concept--string-list-classify-data list)))
  (mapcar
   (lambda (x) (eval (read x)))
   (mapcar
    (lambda (i)
      (let ((item (nth i list)))
        (concept--parse-bin-oct-or-hex-data item)))
    (concept--string-list-filter-class
     list class '(bin oct hex)))))

(defun concept--unique-letters-p (text)
  "Return t when TEXT consists only of unique letters."
  (let ((n (length text)))
    (or (= n 1)
        (and (string-match-p "\\`[a-zA-Z]+\\'" text)
             (= n (length (delete-dups (string-to-list text))))))))

(defun concept--sequential-letters-p (text)
  "Return t when TEXT consists only of (possibly out of order) sequential letters.

Examples:

abc -> t
acb -> t
acd -> nil
"
  (and (stringp text)
       (string-match-p "\\`\\(?:[a-z]+\\|[A-Z]+\\)\\'" text)
       (let ((chars (sort (string-to-list text) #'<))
             (ok t))
         (while (and ok (cdr chars))
           (unless (= (cadr chars) (1+ (car chars)))
             (setq ok nil))
           (setq chars (cdr chars)))
         ok)))

(defun concept--palindrome-p (s)
  "Return t when a vector S is symmetrical."
  (let ((i 0)
        (j (1- (length s)))
        (ok t))
    (while (and ok (< i j))
      (unless (= (aref s i) (aref s j))
        (setq ok nil))
      (setq i (1+ i)
            j (1- j)))
    ok))

(defun concept--string-url-p (string)
  "Return non-nil if STRING looks like an absolute HTTP(S) URL."
  (and (stringp string)
       (not (string-match-p "[[:space:]]" string))
       (condition-case nil
           (let ((parsed (url-generic-parse-url string)))
             (and (member (url-type parsed) '("http" "https" "gemini" "gopher"))
                  (url-host parsed)))
         (error nil))))

(defun concept--string-doi-p (string)
  "Return non-nil if STRING looks like a DOI code."
  (and (stringp string)
       (string-match-p "\\`10\\.[0-9]\\{4,9\\}/[-._;()/:A-Za-z0-9%+]+\\'" string)
       t))

(defun concept--date-stamp-p (string)
  "Return non-nil if STRING is a valid YYYY-MM-DD or YYYY/MM/DD date."
  (and (stringp string)
       (string-match
        "\\`\\([0-9]\\{4\\}\\)[/-]\\([0-9]\\{2\\}\\)[/-]\\([0-9]\\{2\\}\\)\\'"
        string)
       (let* ((year  (string-to-number (match-string 1 string)))
              (month (string-to-number (match-string 2 string)))
              (day   (string-to-number (match-string 3 string)))
              (leap-year
               (and (= (% year 4) 0)
                    (or (/= (% year 100) 0)
                        (= (% year 400) 0))))
              (max-day
               (cond
                ((memq month '(1 3 5 7 8 10 12)) 31)
                ((memq month '(4 6 9 11)) 30)
                ((= month 2) (if leap-year 29 28))
                (t 0))))
         (and (<= 1 day max-day)))))

(defun concept--only-time-stamp-p (string)
  "Return t if STRING is a time-only timestamp."
  (and
   (string-match-p
    "\\`\\(?:[01][0-9]\\|2[0-3]\\):[0-5][0-9]\\(?::[0-5][0-9]\\(?:\\.[0-9]+\\)?\\)?\\(?:Z\\|[+-]\\(?:[01][0-9]\\|2[0-3]\\):[0-5][0-9]\\)?\\'"
    string)
   t))

(defun concept--datetime-stamp-p (string)
  "Return t if STRING is a date-time timestamp."
  (when (stringp string)
    (and (string-match-p
          "\\`[0-9]\\{4\\}-[0-9]\\{2\\}-[0-9]\\{2\\}T[0-9]\\{2\\}:[0-9]\\{2\\}:[0-9]\\{2\\}\\(?:\\.[0-9]+\\)?\\(?:Z\\|[+-][0-9]\\{2\\}:[0-9]\\{2\\}\\)\\'"
          string)
         t)))

(defun concept--ipv4-address-p (text)
  "Return non-nil if TEXT is a strict dotted-decimal IPv4 address."
  (when (stringp text)
    (let ((octet "\\(?:25[0-5]\\|2[0-4][0-9]\\|1[0-9][0-9]\\|[1-9]?[0-9]\\)"))
      (and (string-match-p
            (concat "\\`" octet "\\." octet "\\." octet "\\." octet "\\'")
            text)
           t))))

(defun concept--ipv6-address-p (text)
  "Return non-nil if TEXT is a hexadecimal IPv6 address."
  (when (stringp text)
    (let* ((compressed (string-match-p "::" text))
           (bad-compression (string-match-p ":::\\|::.*::" text))
           (separator (and compressed (string-match "::" text)))
           (left (if separator (substring text 0 separator) text))
           (right (if separator (substring text (+ separator 2)) ""))
           (groups (append (unless (string-empty-p left)
                             (split-string left ":"))
                           (unless (string-empty-p right)
                             (split-string right ":"))))
           (valid-groups
            (and groups
                 (let ((ok t))
                   (dolist (group groups)
                     (unless (string-match-p
                              "\\`[[:xdigit:]]\\{1,4\\}\\'" group)
                       (setq ok nil)))
                   ok))))
      (and (not bad-compression)
           valid-groups
           (if compressed
               (< (length groups) 8)
             (= (length groups) 8))))))

(defun concept--sha1-hash-p (text)
  "Return non-nil if TEXT looks like a 40-character SHA-1 digest."
  (and (stringp text)
       (string-match-p "\\`[[:xdigit:]]\\{40\\}\\'" text)
       t))

(defun concept--md5-hash-p (text)
  "Return non-nil if TEXT looks like a 40-character SHA-1 digest."
  (and (stringp text)
       (string-match-p "\\`[[:xdigit:]]\\{42\\}\\'" text)
       t))

(defun concept--string-balanced-p (text)
  "Return non-nil if TEXT has balanced brackets and quotes.

Checks (), [], {}, straight single and double quotes, and curly single
quotes (‘…’). Backslash escapes the next character."
  (when (stringp text)
    (let ((i 0)
          (stack nil)
          (quote-end nil)
          (escaped nil)
          (valid t))
      (while (and (< i (length text)) valid)
        (let ((c (aref text i)))
          (cond
           (escaped
            (setq escaped nil))
           ((= c ?\\)
            (setq escaped t))
           (quote-end
            (when (= c quote-end)
              (setq quote-end nil)))
           ((= c ?')
            (setq quote-end ?'))
           ((= c ?\")
            (setq quote-end ?\"))
           ((= c #x2018) ; ‘
            (setq quote-end #x2019)) ; ’
           ((memq c '(?\( ?\[ ?\{))
            (push c stack))
           ((memq c '(?\) ?\] ?\}))
            (let ((expected (cdr (assq c
                                       '((?\) . ?\()
                                         (?\] . ?\[)
                                         (?\} . ?\{))))))
              (if (eq (car stack) expected)
                  (pop stack)
                (setq valid nil))))))
        (setq i (1+ i)))
      (and valid
           (not escaped)
           (not quote-end)
           (null stack)))))

(defun concept--valid-elisp-symbol-p (text)
  "Return non-nil if TEXT is exactly one readable Emacs Lisp symbol."
  (when (stringp text)
    (with-temp-buffer
      (insert text)
      (emacs-lisp-mode)
      (goto-char (point-min))
      (condition-case nil
          (let ((object (read (current-buffer))))
            (forward-comment (point-max))
            (and (symbolp object) (eobp)))
        (error nil)))))

(defun concept--valid-lisp-expression-p (text)
  "Return non-nil if TEXT contains exactly one readable Lisp expression."
  (when (stringp text)
    (with-temp-buffer
      (insert text)
      (emacs-lisp-mode)
      (goto-char (point-min))
      (condition-case nil
          (progn
            (read (current-buffer))
            (forward-comment (point-max))
            (eobp))
        (error nil)))))

(defun concept--arithmetic-expression-p (text)
  "Return non-nil if TEXT is a complete arithmetic expression."
  (when (stringp text)
    (with-temp-buffer
      (insert text)
      (goto-char (point-min))
      (with-peg-rules
          ((start (and ws expr ws (eob)))
           (expr add)
           (add (and mul (* (and ws (or "+" "-") ws mul))))
           (mul (and unary (* (and ws (or "*" "/") ws unary))))
           (unary (or (and (or "+" "-") ws unary)
                      power))
           (power (and primary (opt (and ws "^" ws unary))))
           (primary (or function-call
                        number
                        (and "(" ws expr ws ")")))
           (function-call
            (and identifier ws "(" ws expr ws ")"))
           (identifier (and identifier-start (* identifier-char)))
           (identifier-start [A-Z a-z ?_])
           (identifier-char [A-Z a-z 0-9 ?_])
           (number (or (and (+ digit) (opt (and "." (* digit))))
                       (and "." (+ digit))))
           (digit [0-9])
           (ws (* (or " " "\t" "\n" "\r"))))
        (peg-run (peg start))))))

(defun concept--algebraic-expression-p (text)
  "Return non-nil if TEXT is an algebraic expression or a single equation."
  (when (stringp text)
    (with-temp-buffer
      (insert text)
      (goto-char (point-min))
      (with-peg-rules
          ((start (and ws (or equation expr) ws (eob)))
           (equation (and expr ws "=" ws expr))
           (expr add)
           (add (and mul (* (and ws (or "+" "-") ws mul))))
           (mul (and unary (* (and ws (or "*" "/") ws unary))))
           (unary (or (and (or "+" "-") ws unary)
                      power))
           (power (and primary (opt (and ws "^" ws unary))))
           (primary (or function-call
                        number
                        identifier
                        (and "(" ws expr ws ")")))
           (function-call
            (and identifier ws "(" ws expr ws ")"))
           (identifier (and identifier-start (* identifier-char)))
           (identifier-start [A-Z a-z ?_])
           (identifier-char [A-Z a-z 0-9 ?_])
           (number (or (and (+ digit) (opt (and "." (* digit))))
                       (and "." (+ digit))))
           (digit [0-9])
           (ws (* (or " " "\t" "\n" "\r"))))
        (peg-run (peg start))))))

(defun concept--string-list-classify-data (list)
  "Classify the string-list data in LIST.

There are many kinds of data recognized by this function."
  (mapcar
   (lambda (string)
     (let ((case-fold-search nil))
       (cond ((string-match-p "^[+=-]$"                     string)   'plus     )
             ((string-match-p "^[._]+$"                     string)   'morse    )
             ((string-match-p "\\`0[xX][[:xdigit:]]+\\'"    string)   'hex      )
             ((string-match-p "\\`#h[[:xdigit:]]+\\'"       string)   'hex      )
             ((concept--sha1-hash-p                         string)   'sha1     )
             ((concept--md5-hash-p                          string)   'md5      )
             ((string-match-p "^[1-9][0-9]*$"               string)   'natnum   )
             ((string-match-p "\\`#o[0-7]+\\'"              string)   'oct      )
             ((string-match-p "\\`0[0-7]+\\'"               string)   'oct      )
             ((string-match-p "\\`0[bB][01]+$"              string)   'bin      )
             ((string-match-p "\\`#b[01]+$"                 string)   'bin      )
             ((string-match-p "^\\(-[1-9][0-9]*\\|0\\)$"    string)   'nonpos   )
             ((string-match-p
               "\\`[+-]?\\(?:[0-9]+\\(?:\\.[0-9]*\\)?\\|\\.[0-9]+\\)\\(?:[eE][+-]?[0-9]+\\)?\\'"
               string)                                                'number   )
             ((and (string-match-p "^[IVXLCDM]+$"           string)
                   (condition-case nil
                       (concept-roman-to-number             string)
                     (error nil)))                                    'roman    )
             ((concept--sequential-letters-p                string)   'letseq   )
             ((concept--unique-letters-p                    string)   'letuniq  )
             ((string-match-p "^[a-z]+$"                    string)   'word     )
             ((and (string-match-p "^[A-Z]+$"               string)
                            (concept--palindrome-p          string)) 'palindrome)
             ((string-match-p "^[A-Z]+$"                    string)   'capital  )
             ((string-match-p "^-[a-zA-Z0-9]+$"             string)   'sflag    )
             ((string-match-p "^--[a-zA-Z0-9-]+$"           string)   'lflag    )
             ((string-match-p "^--[a-zA-Z0-9-]+=$"          string)   'loption  )
             ((string-match-p
               "^\\([a-z]+-\\|[0-9]+-\\|[A-Z]+-\\)*[a-z]+$" string)   'phrase   )
             ((string-match-p
               "\\(?:/\\)?\\(?:[^/ \t\n]+/\\)+[^/ \t\n]+"   string)   'path     )
             ((concept--string-url-p                          string) 'url      )
             ((concept--string-doi-p                        string)   'doi      )
             ((concept--ipv4-address-p                      string)   'ipv4     )
             ((concept--ipv6-address-p                      string)   'ipv6     )
             ((string-match-p "^@+$"                        string)   'at       )
             ((string-match-p "^@[^@~.+/* ]+$"              string)   'cflag    )
             ((string-match-p "^@?[^@~.+/* ]+$"             string)   'plain    )
             ((string-match-p "^[a-zA-Z0-9]+$"              string)   'alnum    )
             ((string-match-p "^@[^@~. ]+~@?[^@~. ]+$"      string)   'ckv      )
             ((string-match-p "^@?[^@~. ]+~@?[^@~. ]+$"     string)   'kv       )
             ((string-match-p
               "^@[^@~. ]+~@?[^@~. ]+~@?[^@~. ]+$"          string)   'ctriple  )
             ((string-match-p
               "^@?[^@~. ]+~@?[^@~. ]+~@?[^@~. ]+$"         string)   'triple   )
             ((string-match-p "^\\(@?[^@~ ]+~\\)+@?[^@~ ]+$" string)  'order    )
             ((concept--date-stamp-p                        string)   'date     )
             ((concept--only-time-stamp-p                   string)   'time     )
             ((concept--datetime-stamp-p                    string)   'datetime )
             ((string-match-p
               "\\`[[:alnum:]_+%'-]+\\(?:\\.[[:alnum:]_+%'-]+\\)*@\\(?:[[:alnum:]]\\(?:[[:alnum:]-]*[[:alnum:]]\\)?\\.\\)+[[:alpha:]]\\{2,\\}\\'"
                                                            string)   'email    )
             ((string-match-p
               "\\`\\(?:100\\(?:\\.0+\\)?\\|\\(?:[0-9]\\|[1-9][0-9]\\)\\(?:\\.[0-9]+\\)?\\)%\\'"
                                                            string)
                                                                      'percent  )
             ((concept--arithmetic-expression-p             string)   'arith    )
             ((concept--algebraic-expression-p              string)   'algebra  )
             ((concept--valid-elisp-symbol-p                string)   'lisp-sym )
             ((concept--valid-lisp-expression-p             string)   'lisp     )
             ((string-match-p "[][(){}‘’]"                  string)
              (if (concept--string-balanced-p string)
                                                                      'balblk
                                                                      'ublblk  ))
             ((string-match-p "[[:space:]]"                 string)   'spaced   )
             (t                                                       'freeform ))))
   list))

(defun concept--parse-kv-data (string)
  (when-let* ((matches (string-match "^\\([^~: ]+\\)~\\([^~: ]*\\)$" string))
              (conf  (substring string (match-beginning 1) (match-end 1)))
              (key   (substring string (match-beginning 2) (match-end 2)))
              (value (substring string (match-beginning 3) (match-end 3))))
    (list (not (string-empty-p conf))
          (if (string-empty-p key)
              nil
            (cons (not (string-prefix-p "@" key)) key))
          (if (string-empty-p value)
              nil
            (cons (not (string-prefix-p "@" value)) value)))))

(defun concept--string-list-custom-parse (list parse keep &optional class)
  "General purpose function for parsing across lists of strings."
  (when (stringp parse)
    (setq parse (intern parse)))
  (unless (functionp parse)
    (user-error "No parse function was supplied. Aborting!"))
  (when (null class)
    (setq class (concept--string-list-classify-data list)))
  (mapcar
   parse
   (mapcar
    (lambda (i)
      (nth i list))
    (concept--string-list-filter-class list class keep))))

(defun concept--string-list-parse-kv-data (list &optional class)
  "Parse key-value data from a string list.
This breaks each record down into a list of three parts: configuration
bit, key, and value."
  (when (null class)
    (setq class (concept--string-list-classify-data list)))
  (mapcar
   #'concept--parse-kv-data
   (mapcar
    (lambda (i)
      (nth i list))
    (concept--string-list-filter-class list class '(ckv kv)))))

(defun concept--parse-ordered-data (string)
  "Parse a piece of ordered data into a list with data slots and bit flags."
  (let ((data (string-split string "~" t "")))
    (mapcar
     (lambda (x)
       (if (string-prefix-p "@" x)
           (cons nil (substring x 1))
         (cons t x)))
     data)))

(defun concept--string-list-filter-class (list class keep)
  "Filter data in a LIST according to it's CLASS given by KEEP.

Both KEEP and CLASS are lists of symbols. CLASS holds all assigned class
symbols for the data in LIST. Thus, CLASS and LIST should be the same
length."
  (seq-filter
   (lambda (i)
     (let ((item (nth i class)))
       (member item keep)))
     (number-sequence 0 (1- (length list)))))

(defun concept--string-list-parse-ordered-data (list &optional class)
  "Filter a list containing ordered data into a list with data slots and bit flags."
  (when (null class)
    (setq class (concept--string-list-classify-data list)))
  (mapcar
   #'concept--parse-ordered-data
   (mapcar
    (lambda (i)
      (nth i list))
    (concept--string-list-filter-class
     list
     class
     '(roman letseq letuniq word capital phrase cflag plain order ctriple triple kv ckv)))))

(defun concept--string-list-options (list &optional class)
  "Filter a list containing ordered data into a list with data slots and bit flags."
  (when (null class)
    (setq class (concept--string-list-classify-data list)))
  (mapcar
   #'concept--parse-ordered-data
   (mapcar
    (lambda (i)
      (nth i list))
    (concept--string-list-filter-class
     list
     class
     '(cflag ckv ctriple)))))

(defun concept--string-list-option-keys (options)
  (mapcar (pcase-lambda (`(,key ,_)) (cdr key)) options))

(defun concept--string-list-option-values (options)
  ;; TODO: needs to be generalized for triples and ordered data.
  (mapcar
   (pcase-lambda (`(,_ ,value)) (cdr value)) options))

(defun concept--string-list-stashed-p (list)
  ;; TODO: should add an argument establishing a pcase for the different data
  ;; types. In the main use case, an @-prefix is enough. However, in general
  ;; that is not the case.
  (and (member "@stash" list) t))

(defun concept--string-list-unstashed-p (list)
  ;; TODO: should add an argument establishing a pcase for the different data
  ;; types. In the main use case, an @-prefix is enough. However, in general
  ;; that is not the case.
  (unless (member "@stash" list) t))

(defun concept--string-list-name (list)
  (if-let* ((options  (concept--string-list-options        list))
            (keys     (concept--string-list-option-keys    options))
            (values   (concept--string-list-option-values  options))
            (has-name (member "group" keys)))
      (nth (seq-position keys "group") values)
    "*unnamed*"))

(defun concept--string-list-push-at (n string list)
  "Push STRING to the beginning of the sublist at position N in LIST."
  (unless (concept--list-of-nonempty-string-lists-p list)
    (user-error "The supplied list is not a list of string-lists!"))
  (let ((cell (and (integerp n)
                   (<= 0 n)
                   (nthcdr n list))))
    (unless cell
      (error "Invalid list index: %S" n))
    (setcar cell (cons string (car cell))))
  list)

(defun concept--string-list-remove-at (n string list)
  "Destructively remove the first STRING from the Nth string list in LIST.
N is zero-based.  Compare strings by contents.  Return LIST."
  (let ((cell (nthcdr n list)))
    (unless (and (integerp n) (>= n 0) cell)
      (error "No string list at index %S" n))
    (let ((strings (car cell)))
      (setcar cell
              (let ((prev nil)
                    (rest strings))
                (while (and rest (not (string= string (car rest))))
                  (setq prev rest
                        rest (cdr rest)))
                (when rest
                  (if prev
                      (setcdr prev (cdr rest))
                    (setq strings (cdr rest))))
                strings))))
  list)

(defun concept--string-list-display-strings (list &optional stashed)
  "Make a string list LIST selectable as a single string.
When STASHED is non-nil, only the stashed strings in the string list are
shown. When nil (the default), only the unstashed strings are shown."
  (if (null list)
      nil
    (unless (concept--list-of-nonempty-string-lists-p list)
      (user-error "The supplied list is not a list of string-lists!"))
    (let* ((stashed-groups (mapcar #'concept--string-list-stashed-p list))
           (any-stashed-p (seq-some #'identity stashed-groups))
           (any-unstashed-p
            (seq-some (lambda (stashed) (not stashed)) stashed-groups))
           (unstashed-groups (mapcar (lambda (stashed) (not stashed)) stashed-groups)))
      (if (or (and (not stashed)
                   (not any-unstashed-p))
              (and stashed
                   (not any-stashed-p)))
          nil
        (concept--clean-list
         (mapcar (lambda (pos)
                   (let ((unstashed-p (nth pos unstashed-groups)))
                     (when-let* ((in-scope (eq stashed (not unstashed-p)))
                                 (group (nth pos list))
                                 (name  (concept--string-list-name group)))
                       (format "%d = [%s] %s"
                               (1+ pos)
                               name
                               (mapconcat
                                #'identity
                                (concept--clean-list group)
                                " ")))))
                 (number-sequence 0 (1- (length list)))))))))

(defun concept--string-list-display-string-index (string)
  (1- (string-to-number (car (split-string string " ")))))

(defun concept--add-group-from-scratch ()
  (condition-case nil
      (let ((crm-separator " "))
        (completing-read-multiple
         "Words/phrases for the new group: " nil))
    (quit nil)))

(defun concept--string-list-has-unstashed-p (list)
  (seq-some (lambda (group) (not (concept--string-list-stashed-p group))) list))

(defun concept--string-list-has-stashed-p (list)
  (seq-some #'concept--string-list-stashed-p list))

(defun concept--edit-groups-list-helper (variable-symbol overwrite class &optional no-modify no-stash no-order limit)
  "Edit a list‑of‑list‑of‑strings stored in VARIABLE‑SYMBOL.

If OVERWRITE is non‑nil, start from an empty list, discarding any
previous data; otherwise start from the current value of the variable to
which VARIABLE-SYMBOL points. CLASS takes a list of expected class
symbols. The strings included in the group which don't match one of the
symbols in CLASS will be discarded except for those which give
configuration options.

If NO-MODIFY is non-nil, then prevent addition, and removal operations
which could modify the macroscopic structure of the data. This does not,
however, prevent editing of existing groups, unless the edit will make
the group empty when the configuration variables are removed. If
NO-STASH is non-nil, then prevent stashing of groups which are currently
out of scope. NO-STASH is useful when, for example, stashing provides
too much extra consideration on the part of the user. This could happen
when NO-MODIFY is non-nil.

Stashing allows the user to remove a group (i.e., a list of strings)
temporarily, rather than permanently. The list of strings is still
there, but it is no longer shown in the list of candidates. Instead it
is shown in the stash area. During an editing session, a user may want
to reconsider the same groupings later and reactivate them, removing
them from the stash area and placing them back in the group candidates
list.

At the implementation level, stashing merely consists of adding a
special string `@stash' to the group list. Removing a list from the
stash area then involves removing this special string from the
list. This can be done with a single call to the elisp procedure:
`remove', even if there is more than one.

NO-ORDER hides the option to re-sort a list of strings. This is useful
when order doesn't matter.

When LIMIT is non-nil, it expects a positive integer defining the
maximum number of groups that are active at one time. The remaining
groups according to the current prioritization are inactive, and while
visible, are not used in any subsequent computation. Newly created
groups are placed at the bottom of the priority list. To make them
active, the user must reprioritize that group to a priority under or at
the LIMIT. Thus, they show up as unstashed groups, and are only ignored
when the data gets used. There will never be a limit applied to the
stashed groups, and they will not show up during prioritization.

Similar to stashing, a group name can be added to the list using a
syntax for specifying key-value pairs combined with the special syntax
for representing configuration data. For the main user interfaces in
`concept.el', the prefix `@' in `@stash' indicates that it is a
configuration value. Similarly, the group can be named by passing in
something like: `@group~hair-color'. The first such name encountered
will take precedence. Related features taking advantage of this approach
may be used to add additional properties in the future.

The key-value pair syntax can be reused as well by data as well,
dropping the tilde prefix. For example: `if~then' describes an
association between the fragments `if' and `then': `if' is the key and
`then' is the value associated with that key. Similarly, `@if~then'
might allow you to specify left negation, while `if~@then' provides
right negation. The meaning of the `@' can be defined in context. This
is merely for future extension purposes which are currently beyond the
scope of `concept.el'.  The main usage of the `@' prefix is for
configuration variables except for inside of concept map searches, where
triples containing `@' use it for performing negative queries.

There is a lot more which can be done with such notation, like
specifying ordering, e.g., `1~2~3~4', but for basic purposes, it can
just be used to enter string fragments separated by spaces. Future
extensions might also permit the definition of newly recognized data
classes.

This function returns the new value or nil if the edit is aborted."
  (unless (symbolp variable-symbol)
    (user-error "Please supply the name of the variable, not its value"))
  (unless (boundp variable-symbol)
    (user-error "Variable %s is not defined" variable-symbol))
  (when (and limit (not (natnump limit)))
    (user-error "Invalid value given for LIMIT argument: %S" limit))
  (let* ((current-value (symbol-value variable-symbol))
         (corrupt-p
          (and (not (null current-value))
               (not (concept--list-of-nonempty-string-lists-p current-value))))
         (warning "The underlying variable has been corrupted!  Save its contents elsewhere if you need them.")
         (dismiss "(Press ANY KEY to dismiss)")
         (groups
          (cond
           (corrupt-p
            (if overwrite
                (progn
                  (message (concat warning " " dismiss))
                  (sit-for concept-message-long-wait-time)
                  (when (y-or-n-p "Delete corrupted data? ")
                    (setq overwrite t)
                    nil))
              (user-error warning)))
           (t
            (if overwrite
                nil
              (copy-tree current-value)))))
         (stashed (mapcar #'concept--string-list-stashed-p groups))
         (any-unstashed-p (seq-some (lambda (x) (not x)) stashed))
         (all-stashed-p (seq-every-p (lambda (x) x) stashed))
         (any-stashed-p (or all-stashed-p (seq-some (lambda (x) x) stashed)))
         (completion-sort-function nil)
         (completion-cycle-threshold most-positive-fixnum)
         (completion-styles '(basic))
         (vertico-sort-function nil)
         (changes overwrite)
         (add     "Add new group")
         (order   "Re-sort groups")
         (edit    "Edit existing group")
         (remove  "Remove an existing group")
         (kill    "Remove all existing groups")
         (stash   "Stash an existing group")
         (unstash "Unstash a stashed group")
         (pack    "Stash all existing groups")
         (unpack  "Unstash all stashed groups")
         (save    "Save changes")
         (abort (if changes "Quit and discard edits" "Quit"))
         (action nil))
    (unless (seq-every-p
             (lambda (group)
               (let ((data-classes (concept--string-list-classify-data group)))
                 (and (seq-some (lambda (data-class) (member data-class class)) data-classes)
                      (seq-every-p (lambda (data-class) (member data-class (append class '(cflag ckv)))) data-classes))))
             groups)
      (user-error "The data in %s is invalid!" (symbol-name variable-symbol)))
    (setq action
          (completing-read
           "Action: "
           (let ((n-groups (length groups)))
             (cond
              ((and groups changes)
               (concept--clean-list
                (list (unless (or no-order (eq 1 n-groups)) order)
                      (when any-unstashed-p edit)
                      (unless no-modify
                        (list add (when any-unstashed-p (list remove kill))
                              (unless (or no-stash all-stashed-p)
                                (list stash pack))
                              (when (or no-stash (null any-stashed-p))
                                (list unstash unpack))))
                      (list save abort))))
              (changes
               (concept--clean-list
                (list (unless no-modify (list add)) save abort)))
              (groups
               (concept--clean-list
                (list (unless (or no-order (eq 1 n-groups)) order)
                      (when any-unstashed-p edit)
                      (unless no-modify
                        (list add (when any-unstashed-p (list remove kill))
                              (unless (or no-stash all-stashed-p)
                                (list stash pack))
                              (unless (or no-stash (not any-stashed-p))
                                (list unstash unpack))))
                      abort)))
              (t
               (concept--clean-list
                (list (unless no-modify add) abort)))))
             nil t))
    (while (not (member action (list save abort)))
      (cond
       ((string= action stash)
        (when-let* ((has-unstashed-p (concept--string-list-has-unstashed-p groups))
                    (choices         (concept--string-list-display-strings groups))
                    (stash-done "Finished stashing")
                    (choice
                     (if choices
                         (completing-read
                          "Group to stash: "
                          (append choices (list stash-done)) nil t)
                       stash-done)))
          (unless (string= choice stash-done)
            (let* ((idx (concept--string-list-display-string-index choice)))
              (concept--string-list-push-at idx "@stash" groups)))))
       ((string= action unstash)
        (when-let* ((choices
                     (concept--string-list-display-strings groups t))
                    (done-unstashing "Finished unstashing")
                    (choice (completing-read
                             "Group to unstash: "
                             (append choices (list done-unstashing)) nil t)))
          (unless (string= choice done-unstashing)
            (let* ((idx (concept--string-list-display-string-index choice)))
              (concept--string-list-remove-at idx "@stash" groups)
              ;; TODO: this is still not becoming unstashed. Why?
              (unless (concept--string-list-unstashed-p (nth idx groups))
                (error "The group is still stashed!"))))))
       ((string= action pack)
        (when-let* ((has-unstashed-p (seq-some concept--string-list-has-unstashed-p groups)))
          (dotimes (idx (length groups))
            (unless (concept--string-list-stashed-p (nth idx groups))
              (concept--string-list-push-at idx "@stash" groups)))))
       ((string= action unpack)
        (dotimes (idx (length groups))
          (when (concept--string-list-stashed-p (nth idx groups))
            (concept--string-list-remove-at idx "@stash" groups))))
       ((string= action order)
        (when-let* ((choices (concept--string-list-display-strings groups nil)))
          (let ((result nil)
                (first-priority t)
                (remaining (copy-sequence choices))
                (stashed
                 (seq-filter #'concept--string-list-stashed-p (copy-tree groups)))
                choice)
            (while remaining
            (setq choice
                  (completing-read
                   (if first-priority "Top Priority: " "Next Priority: ")
                   remaining nil t))
            (when first-priority
              (setq first-priority nil))
            (push choice result)
            (setq remaining (delete choice remaining)))
          (if (eq (length groups) (length result))
              ;; TODO: The new orderings for groups are not getting saved!
              (let* ((idx (mapcar (lambda (x) (1- (string-to-number (car (split-string x))))) result))
                     (new-ordering (mapcar (lambda (i) (nth i groups)) idx)))
                (setq groups new-ordering))
            (message "Prioritization aborted!")))))
       ((string= action add)
        (let* ((add-new "Add new group")
               (unstash "Unstash existing group")
               (unstashed-groups
                (mapcar #'concept--string-list-unstashed-p groups))
               (stashed-p (seq-some (lambda (unstashed-group) (not unstashed-group)) unstashed-groups)))
          (catch 'done
            (when-let* ((group
                         (if stashed-p
                             (let ((choice
                                    (completing-read
                                     "Option: "
                                     (list add-new unstash)
                                     nil t)))
                               (if (string= choice unstash)
                                   (when-let* ((unstash-choice
                                                (completing-read
                                                 "Unstash group: "
                                                 (concept--string-list-display-strings groups t)
                                                 nil t)))
                                     (concept--string-list-remove-at
                                      (1- (string-to-number (car (split-string unstash-choice " "))))
                                      "@stash"
                                      groups)
                                     (throw 'done groups))
                                 (concept--add-group-from-scratch)))
                           (concept--add-group-from-scratch))))
              (setq groups (append groups (list group)))))))
       ((string= action remove)
        (when-let* ((choices
                     (concept--string-list-display-strings groups))
                    (done-removing "Finished deletions")
                    (choice (completing-read
                             "Group to remove: "
                             (append choices (list done-removing)) nil t)))
          (unless (string= choice done-removing)
            (let* ((idx (concept--string-list-display-string-index choice))
                   (new (concept--remove-at idx groups)))
              (setq groups new)))))
       ((string= action kill)
        (when (y-or-n-p "Remove all groups? ")
          (message "All groups have been removed! %s" dismiss)
          (setq groups nil)
          (sit-for concept-message-short-wait-time)))
       ((string= action edit)
        (when-let* ((choices
                     (concept--string-list-display-strings groups))
                    (done-editing "Finished editing")
                    (choice (completing-read
                             "Group to edit: "
                             (append choices (list done-editing)) nil t)))
          (unless (string= choice done-editing)
            (let* ((idx (concept--string-list-display-string-index choice))
                   (old-group (nth idx groups))
                   (replacement
                    (let ((crm-separator "[[:space:]]+"))
                      (completing-read-multiple
                       "Replacement words/phrases: "
                       nil nil nil (mapconcat #'identity old-group " ")))))
              (if (and replacement (seq-some (lambda (s) (not (string-blank-p s))) replacement))
                  (progn
                    (setf (nth idx groups) replacement)
                    (setq changes (not (equal groups (symbol-value variable-symbol)))))
                (message "Group deleted because all its elements have been removed!")
                (setq groups (concept--remove-at idx groups))))))))
      (setq changes (not (equal groups (symbol-value variable-symbol))))
      (setq any-unstashed-p (seq-some #'concept--string-list-unstashed-p groups))
      (setq any-stashed-p (seq-some #'concept--string-list-stashed-p groups))
      (setq all-stashed-p (seq-every-p #'concept--string-list-stashed-p groups))
      (unless (or (null groups)
                  (concept--list-of-nonempty-string-lists-p groups))
        (error "The group data got corrupted somehow!\n %S" groups))
      (setq abort (if changes "Quit and discard edits" "Quit"))
      (setq action
            (completing-read
             "Action: "
             (let ((n-groups (length groups)))
               (cond
                ((and groups changes)
                 (concept--clean-list
                  (list (unless (or no-order (eq 1 n-groups)) order)
                        (when any-unstashed-p edit)
                        (unless no-modify
                          (list add
                                (when any-unstashed-p (list remove kill))
                                (unless (or no-stash (null any-unstashed-p))
                                  (list stash pack
                                        (when any-stashed-p
                                          (list unstash unpack))))))
                        (list save abort))))
                (changes
                 (concept--clean-list
                  (list (unless no-modify (list add)) save abort)))
                (groups
                 (concept--clean-list
                  (list (when any-unstashed-p edit)
                        (unless no-modify
                          (list add (when any-unstashed-p
                                      (list remove kill))
                                (unless no-modify
                                  (when any-unstashed-p (list stash pack)))
                                (when any-stashed-p
                                  (list unstash unpack))))
                        abort)))
                (t
                 (concept--clean-list
                  (list (unless no-modify add) abort)))))
             nil t)))
    (let ((emptied (null groups)))
      (cond
       ((string= action save)
        (set variable-symbol groups)
        (if emptied
            (message "`%s' has been cleared as requested!" variable-symbol)
          (message "Changes to `%s' have been saved!" variable-symbol)))
       ((string= action abort)
        (if changes
            (message "Session aborted – changes discarded. `%s' unchanged." variable-symbol)
          (message "Session aborted – no edits were made. `%s' unchanged." variable-symbol)))))
    (if (string= action save) groups nil)))

(defun concept--remove-at (pos list)
  "Return a new LIST with the element removed at POS."
  (append (seq-take list pos)
          (seq-drop list (1+ pos))))

(defvar concept-message-long-wait-time
  5
  "Give the user time (in seconds) to process the displayed message before continuing.")

(defvar concept-message-short-wait-time
  1
  "Give the user time (in seconds) to process the displayed message before continuing.")

(defun concept-edit-combinatorial-groups-list (overwrite)
  "Edit `concept-combinatorial-groups-list'.
With a prefix argument (OVERWRITE non‑nil) start from an empty list."
  (interactive "P")
  (concept--edit-groups-list-helper
   'concept-combinatorial-groups-list
   overwrite
   '(phrase word letseq letuniq capital cflag ckv)))

(defun concept-edit-combinatorial-exclusions-list (overwrite)
  "Interactively edit the `concept-exclusion-groups-list' variable.
This variable is used when expanding combinatorial templates. See
`concept-expand-combinatorial-relationships-by-category' for details."
  (interactive "P")
  (concept--edit-groups-list-helper
   'concept-combinatorial-exclusions-list
   overwrite))

(defun concept-edit-combinatorial-groups (overwrite)
  "Edit the combinatorial groupings or exclusions list."
  (interactive "P")
  (pcase (completing-read "Edit Lists: " '("Groupings" "Exclusions") nil t)
    ("Groupings" (concept-edit-combinatorial-groups-list overwrite))
    ("Exclusions" (concept-edit-combinatorial-exclusions-list overwrite))))

(defun concept-view-combinatorial-groups ()
  "View the combinatorial groupings or exclusions list."
  (interactive)
  (pcase (completing-read "View Lists: " '("Groupings" "Exclusions") nil t)
    ("Groupings" (concept-view-combinatorial-groups-list))
    ("Exclusions" (concept-view-combinatorial-exclusions-list))))

(defun concept--expand-combinatorial-helper (concept degree final-prefix item-type left-constructor right-constructor items)
  "Reusable parts of the combinatorial relationship block generation logic.
There are three types of combinatorial expansion: categorical, core, and
definitional. This tries to support all three."
  ;; TODO: This does the wrong thing! - For both categories and definitions, it
  ;;       should recognize combinatorial groups and create separate ideas for
  ;;       each group used. Please see the discussion in the README to
  ;;       understand what we are looking for.
  (when (stringp degree)
    (setq degree (string-to-number degree)))
  (when (stringp left-constructor)
    (setq left-constructor (intern left-constructor)))
  (when (and (symbolp left-constructor)
             (fboundp left-constructor))
    (setq left-constructor (symbol-function left-constructor)))
  (when (stringp right-constructor)
    (setq right-constructor (intern right-constructor)))
  (when (and (symbolp right-constructor)
             (fboundp right-constructor))
    (setq right-constructor (symbol-function right-constructor)))
  (unless (and (integerp degree) (< 0 degree))
    (user-error "DEGREE must be a positive integer"))
  (unless (functionp (symbol-function concept-combinatorial-less-than-p))
    (user-error "`concept-combinatorial-less-than-p' must name a valid predicate function: %s"
                (symbol-name concept-combinatorial-less-than-p)))
  (unless (functionp left-constructor)
    (user-error "%s must name a function" (symbol-name left-constructor)))
  (unless (functionp right-constructor)
    (user-error "%s must name a function" (symbol-name right-constructor)))
  (let (bad-item result)
    (setq result
          (seq-every-p
           (lambda (item)
             (let ((result
                    (and (not (string-empty-p item))
                         (if (eq 1 (length item))
                             (string-match-p "[^][:{}() -]" item)
                           (string-match-p "^[^][:{}() \n\t-][^ \n\t]*[^][ {}()\n\t-]$" item)))))
               (when (null result)
                 (setq bad-item item))
               result))
           items))
    (unless result
      (user-error "Atleast one invalid %s was found: %s Please fix and try-again." item-type bad-item)))
  (let ((n (length items))
        (copy (copy-sequence items)))
    (unless (eq n (length (delete-dups copy)))
      (user-error "There was a duplicate %s: %s"
                  item-type
                  (concept--first-duplicate items)))
    (catch 'result
      (cond ((= n 0)
             (throw 'result (format "~ %s" concept)))
            ((= n 1)
             (throw 'result (concat
                             (format "~ %s\n| :include\n" concept)
                             (format "| %s-%s"
                                     (funcall left-constructor concept items)
                                     (funcall right-constructor concept items)))))
            (t
             (mapconcat
              (lambda (k)
                (let* ((sorted-items
                        (sort (copy-sequence items)
                              (symbol-function concept-combinatorial-less-than-p)))
                       (combinations
                        (seq-filter concept-combinatorial-inclusion-predicate
                                    (concept--combinations sorted-items k))))
               (concat
                (format "~ %s\n| :include\n" concept)
                (mapconcat
                 (if (or (null final-prefix)
                         (eq k 1))
                     (lambda (combination)
                       (format "| %s-%s"
                               (funcall left-constructor concept combination)
                               (funcall right-constructor concept combination)))
                   (lambda (combination)
                     (let ((prefixed-combination
                            (concept--insert-into combination (1- k) final-prefix)))
                       (format "| %s-%s"
                               (funcall left-constructor concept prefixed-combination)
                               (funcall right-constructor concept prefixed-combination)))))
                 combinations
                 "\n"))))
              (number-sequence 1 degree)
              "\n"))))))

(defun concept-expand-combinatorial-relationships-by-definition (concept preposition final-prefix degree &rest attributes)
  "Expand human-beings with blond-hair blue-eyes to human-beings-with-blond-hair-and-blue-eyes.
Pass in the CONCEPT (like `human-beings') along with the definition
PREPOSITION (like `with') an optional FINAL-PREFIX string (or `nil') an
integer larger than `0' DEGREE, followed by a list of ATTRIBUTES."
  (let ((left-constructor
         (lambda (concept _combination)
           (format "%s-%s" concept preposition)))
        (right-constructor
         (lambda (_left combination)
           (mapconcat #'identity combination "-"))))
    (concept--expand-combinatorial-helper
     concept
     degree
     final-prefix
     "attribute"
     left-constructor
     right-constructor
     attributes)))

(defun concept-expand-combinatorial-relationships-by-category (concept degree final-prefix &rest categories)
  "Expand combinations to DEGREE of CATEGORIES for CONCEPT.
Sort CATEGORIES using `concept-combinatorial-less-than-p' before
generating combinations. A FINAL-PREFIX if supplied can be used to
express logical combinations like: `A', `B', or `C' versus `A', `B', and
`C'. Otherwise, `nil' suppresses these."
  (when (stringp degree)
    (setq degree (string-to-number degree)))
  (unless (and (integerp degree) (< 0 degree))
    (user-error "DEGREE must be a positive integer"))
  (unless (functionp concept-combinatorial-less-than-p)
    (user-error "LESS-THAN predicate must name a valid defined predicate function: %s"
                (symbol-name concept-combinatorial-less-than-p)))
  (let (bad-category result)
    (setq result
          (seq-every-p
           (lambda (category)
             (let ((result
                    (and (not (string-empty-p category))
                         (if (eq 1 (length category))
                             (string-match-p "[^][:{}() -]" category)
                           (string-match-p "^[^][:{}() \n\t-][^ \n\t]*[^][ {}()\n\t-]$" category)))))
               (when (null result)
                 (setq bad-category category))
               result))
           categories))
    (unless result
      (user-error "Atleast one invalid category was found: %s Please fix and try-again." bad-category)))
  (let ((n (length categories))
        (copy (copy-sequence categories)))
    (unless (eq n (length (delete-dups copy)))
      (user-error "There was a duplicate category: %s"
                  (concept--first-duplicate categories)))
    (catch 'result
      (cond ((= n 0)
             (throw 'result (format "~ %s" concept)))
            ((= n 1)
             (throw 'result (format "~ %s\n| :include\n| %s-%s" concept (car category) concept)))
            (t
             (mapconcat
              (lambda (k)
                (let* ((sorted-categories
                        (sort (copy-sequence categories)
                              (symbol-function concept-combinatorial-less-than-p)))
                       (combinations
                        (seq-filter concept-combinatorial-inclusion-predicate
                                    (concept--combinations sorted-categories k))))
               (concat
                (format "~ %s\n| :include\n" concept)
                (mapconcat
                 (if (or (null final-prefix)
                         (eq k 1))
                     (lambda (combination)
                       (format "| %s-%s"
                               (mapconcat #'identity combination "-")
                               concept))
                   (lambda (combination)
                     (format "| %s-%s"
                             (mapconcat
                              #'identity
                              (concept--insert-into
                               combination
                               (1- k)
                               final-prefix)
                              "-")
                             concept)))
                 combinations
                 "\n"))))
              (number-sequence 1 degree)
              "\n"))))))

(defun concept-make-bridge-relationship (subject object &rest extra)
  "Make an include relationship between a subject and an object."
  (beginning-of-line)
  (insert
   (format "~ %s\n| :%s\n| %s\n" subject "include" object))
  (dolist (obj extra)
    (insert (format "| %s\n" obj)))
  (when (save-excursion (forward-line) (concept-current-line-blank-p))
    (forward-line)
    (kill-whole-line)))

(defun concept-expand-relationship-bridges ()
  "Automatically generate relationships between obviously related
data concepts.

This works for for relationship blocks hold only one include
relationship and no others. There must be atleast one data concept in
each block which is one `word' away from matching with the other.

Take the example below to illustrate:

Suppose we have two adjacent relationship blocks about commit names. The
only difference is that the second block is about git commit names. So,
we insert a tempel template keyword connect** between them and run it's
expansion. Then, this:

~ commit-names
| :include
| relative-commit-names
| absolute-commit-names
bridge*
~ git-commit-names
| :include
| absolute-git-commit-names
| relative-git-commit-names

becomes this:

~ commit-names
| :include
| relative-commit-names
| absolute-commit-names
~ relative-commit-names
| :include
| relative-git-commit-names
~ absolute-git-commit-names
| :include
| absolute-git-commit-names
~ git-commit-names
| :include
| absolute-git-commit-names
| relative-git-commit-names

The function picks up automatically that `relative-commit-names' and
`relative-git-commit-names' are off by one `word' and fills in that
`word': git.
"
  ;; TODO: implement it by filling the missing functions my-distance, my-length, and my-text.
  (let (above-concepts below-concepts)
    (save-excursion
      (re-search-backward "^|" nil)
      (concept-goto-current-focus)
      (let ((N (concept-relationship-group-count))
            (i 0))
        (while (< i N)
          (concept-goto-next-relationship)
          (setq i (1+ i))
          (let ((rel (concept-current-relationship)))
            (when (string= rel "include")
              (setq above-concepts
                    (append (concept-get-child-concepts)
                            above-concepts)))))))
    (save-excursion
      (re-search-forward "^~" nil)
      (concept-goto-current-focus)
      (let ((N (concept-relationship-group-count))
            (i 0))
        (while (< i N)
          (concept-goto-next-relationship)
          (setq i (1+ i))
          (let ((rel (concept-current-relationship)))
            (when (string= rel "include")
              (setq below-concepts
                    (append (concept-get-child-concepts)
                            below-concepts)))))))
    (setq above-concepts (nreverse above-concepts)
          below-concepts (nreverse below-concepts))
       (dolist (above above-concepts)
         (dolist (below below-concepts)
           (when (= 1 (concept-word-edit-distance above below))
             (let ((above-length (concept-word-length above))
                   (below-length (concept-word-length below)))
               (if (< above-length below-length)
                   (concept-make-bridge-relationship above below)
                 (concept-make-bridge-relationship below above))))))))

(defun concept--win-pdf-page (win pdfbuf)
  "Return the page PDFBUF was last shown at in WIN, or nil.
Only windows on the selected frame are considered."
  (let ((wp (window-parameter win 'image-mode-winprops)))
    ;; wp should be (WINDOW . ALIST); skip anything else (e.g. t).
    (when (and (consp wp) (listp (cdr wp)))
      (let* ((alist (cdr wp))
             (props (cond
                     ;; buffer-keyed winprops
                     ((assq pdfbuf alist) (cdr (assq pdfbuf alist)))
                     ;; flat winprops: only trust if WIN shows PDFBUF
                     ((eq (window-buffer win) pdfbuf) alist))))
        (cdr (assq 'page props))))))

(defun concept--pdf-page-for-buffer (pdfbuf)
  "Return the page PDFBUF was last displayed at, or 1 if unknown."
  (or (seq-some (lambda (win) (concept--win-pdf-page win pdfbuf))
                (window-list nil 'no-minibuffer))
      ;; Buried PDF: fall back to the buffer-local saved winprops.
      (with-current-buffer pdfbuf
        (seq-some (lambda (entry)
                    (when (and (consp entry) (listp (cdr entry)))
                      (cdr (assq 'page (cdr entry)))))
                  (and (consp image-mode-winprops-alist)
                       image-mode-winprops-alist)))
      1))

(defun concept-expand-pdf-resources (&optional path media name)
  "Return a resource template string for PDF files.
Given the file PATH it finds the buffer associated with that file, grabs
the page number, and constructs the resource block."
  (let (buf)
    (when (null path)
      (setq buf (concept--most-recent-pdf-buffer))
      (unless (buffer-live-p buf)
        (user-error "No recent PDF buffer found!"))
      (setq path (buffer-file-name buf))
      (unless path
        (user-error "Recent PDF buffer is not visiting a file!")))
    (unless path
      (user-error "No PDF document specified!"))
    (let ((pdfbuf (or buf (get-file-buffer path))))
      (unless (buffer-live-p pdfbuf)
        (user-error "No existing buffer is visiting a PDF: %s" path))
      (concat
       "@ document\n"
       (when (or (stringp name) (stringp media))
         (concat
          (if (not (stringp media))
              "| reference:\n"
            (format "| %s:\n" media))
          (if (not (stringp name))
              (format "| {%s}\n"
                      (file-name-sans-extension (file-name-base path)))
            (format "| {%s}\n" name))))
       "| file:\n"
       (format "| {%s}\n" path)
       "| pdf-page:\n"
       (format "| {%d}" (concept--pdf-page-for-buffer pdfbuf))))))

(defun concept-drop-last-parts (phrase n)
  "Drop the last N parts of PHRASE.

A PHRASE is a hypen separated string without spaces."
  (let* ((parts  (split-string phrase     "-"))
         (keep   (max 0 (- (length parts) n))))
    (string-join (seq-take parts keep)    "-")))

(defun concept-drop-first-parts (phrase n)
  "Drop the first N parts of PHRASE.

A PHRASE is a hypen separated string without spaces."
  (let* ((parts (split-string phrase "-"))
         (keep (max 0 (- (length parts) n))))
    (string-join (reverse (seq-take (reverse parts) keep)) "-")))

(defun concept--expand-list-check-regexps (regexps)
  "Signal a `user-error' if any element of REGEXPS is not a valid regexp."
  (dolist (re regexps)
    (condition-case err
        (string-match re "")
      (error
       (user-error "Not a valid regexp: %S (%s)%s" re (error-message-string err)
                   (if (stringp re)
                       (format "; for a literal name use %S" (regexp-quote re))
                     ""))))))

(defun concept--expand-list-match-include (string includes)
  "Return the position in STRING where the first INCLUDE regexp matches.

INCLUDES is a list of regexps, tried in order; the first one matching
STRING at a position greater than zero determines the result.  A match
at position zero means STRING is itself the include with no prefix
before it, so nil is returned then too, as when nothing matches.

Regexps are assumed valid; see `concept--expand-list-check-regexps'."
  (catch 'found
    (dolist (include includes)
      (let ((beg (string-match include string)))
        (when (and beg (< 0 beg))
          (throw 'found beg))))))

(defun concept--prefix-before-include (string includes &optional offset)
  "Return the part of STRING before its first INCLUDE regexp match.

Matching follows `concept--expand-list-match-include'.  OFFSET, when
non-nil, shifts the end of the returned substring by that many
characters, e.g. -1 to drop the separator just before the match.
Return nil when no INCLUDE matches."
  (let ((beg (concept--expand-list-match-include string includes)))
    (when beg
      (substring string 0 (max 0 (+ (or offset 0) beg))))))

(defun concept--expand-list-check-affix (value name)
  "Return VALUE as a string, or signal a `user-error'.
VALUE may be a string, a function of a string returning a string,
or nil (which becomes the empty string).  NAME is used in the error."
  (cond ((null value) "")
        ((stringp value) value)
        ((and (functionp value) (stringp (funcall value ""))) value)
        (t (user-error "%s should be a string or a function of a string which returns a string!  Got: %S"
                       name value))))

(defcustom concept-image-file-extensions
  '("png" "jpg" "jpeg" "jpe" "gif" "svg" "xpm" "xbm" "pbm" "pgm" "ppm"
    "pnm" "ico" "bmp" "tif" "tiff" "webp" "heic" "avif" "psd" "xcf")
  "Extensions naming image files; never indexed as prose."
  :type '(repeat string) :group 'concept)

(defcustom concept-data-file-extensions
  '("xml" "sgml" "dtd" "xsd" "xsl" "xslt" "json" "jsonl" "ndjson"
    "yaml" "yml" "toml" "ini" "cfg" "conf" "properties" "env"
    "csv" "tsv" "eld" "plist" "desktop" "service" "spec"
    "po" "pot" "patch" "diff")
  "Extensions naming structured or machine-generated text.
These are text, but not prose: excluded from the Xapian index."
  :type '(repeat string) :group 'concept)

(defconst concept--probe-length 8192
  "Bytes read from a file when sniffing its content.")

(defun concept--file-prefix (file)
  "Return the first `concept--probe-length' bytes of FILE, or nil.
The result is a unibyte string, so byte tests are unambiguous."
  (when (file-regular-p file)
    (with-temp-buffer
      (set-buffer-multibyte nil)
      (condition-case nil
          (insert-file-contents-literally file nil 0 concept--probe-length)
        (file-error nil))
      (buffer-string))))

(defcustom concept-plain-text-file-extensions
  '("gmi" "org" "txt" "md" "markdown" "rst" "adoc" "asciidoc" "text" "tex")
  "Extensions treated as plain text for concept map resource indexing."
  :type '(repeat string)
  :group 'concept)

(defun concept--prose-name-p (path)
  "Non-nil when PATH's name marks it as prose."
  (let ((ext  (and (file-name-extension path)
                   (downcase (file-name-extension path))))
        (base (downcase (file-name-base path))))
    (or (and ext (member ext concept-plain-text-file-extensions))
        (member base concept-plain-text-extensionless-files)
        (seq-some (lambda (rx) (string-match-p (concat "\\`" rx "\\'") base))
                  concept-plain-text-file-regexps))))

(defun concept--shebang-p (file)
  "Non-nil when FILE begins with `#!'."
  (let ((head (concept--file-prefix file)))
    (and head (string-prefix-p "#!" head))))

(defun concept--binary-file-p (file)
  "Non-nil when FILE's prefix contains a NUL byte."
  (let ((head (concept--file-prefix file)))
    (and head (string-match-p "\0" head))))

(defvar concept-source-file-extensions
  '("awk" "sh" "bash" "csh" "zsh" "ksh" "fish"
    "c" "h" "cc" "cpp" "cxx" "hpp" "java" "cs"
    "el" "lisp" "clj" "scm" "rkt" "ml" "hs"
    "py" "pl" "pm" "rb" "lua" "php" "tcl"
    "js" "mjs" "cjs" "ts" "tsx" "jsx" "go" "rs" "swift"
    "asm" "r" "s" "f" "f90" "m4" "am" "ac" "mk" "cmake")
  "File extensions naming programming-language source files.
Files with one of these are never treated as prose, even when the
same extension is also used for a text format.")

(defun concept--classify-file (path)
  "Classify PATH for resource indexing.
Return one of `binary', `image', `data', `source', `prose', or `other'.
Name-based tests run first, so most files are classified unopened."
  (let* ((path (expand-file-name path))
         (ext  (and (file-name-extension path)
                    (downcase (file-name-extension path)))))
    (cond
     ((not (file-regular-p path)) 'other)
     ;; --- name-only exclusions: no I/O -------------------------------
     ((member ext concept-image-file-extensions)  'image)
     ((member ext concept-data-file-extensions)   'data)
     ((member ext concept-source-file-extensions) 'source)
     ((concept--prog-mode-file-p path)            'source)
     ;; A shebang is two bytes, but only probe where one is likely.
     ((and (or (null ext) (file-executable-p path))
           (concept--shebang-p path))             'source)
     ;; --- only survivors are opened ----------------------------------
     ((not (concept--prose-name-p path))          'other)
     (t (let ((head (concept--file-prefix path)))
          (cond ((or (null head) (string-empty-p head)) 'other)
                ((string-match-p "\0" head)             'binary)
                ((string-prefix-p "#!" head)            'source)
                ((and ext (image-supported-file-p path)) 'image)
                (t                                      'prose)))))))

(defun concept--plain-text-p (path)
  "Non-nil when PATH is plain prose worth indexing."
  (eq (concept--classify-file path) 'prose))

(defun concept--source-file-p (path)
  "Non-nil when PATH is a programming-language source file."
  (eq (concept--classify-file path) 'source))

(defcustom concept-source-interpreters
  '("sh" "bash" "dash" "zsh" "ksh" "csh" "tcsh" "fish"
    "python[0-9.]*" "perl[0-9.]*" "ruby[0-9.]*" "node" "deno" "bun"
    "Rscript" "R" "lua" "php[0-9.]*" "tclsh" "wish" "awk" "gawk" "mawk"
    "sed" "guile" "sbcl" "clisp" "emacs" "julia" "octave"
    "swift" "groovy" "elixir" "escript" "raku" "crystal")
  "Regexps matching interpreters that mark a file as source code.
Checked against the interpreter named on a file's `#!' line, so a
script is recognized even when its major mode is unknown, aliased, or
not yet loaded (as with ESS's `R-mode')."
  :type '(repeat regexp) :group 'concept)

(defun concept--shebang-interpreter (file)
  "Return the interpreter named on FILE's `#!' line, or nil.
Uses `auto-mode-interpreter-regexp', so `#!/usr/bin/env python3'
yields \"python3\"."
  (let ((head (concept--file-prefix file)))
    (when (and head (string-prefix-p "#!" head))
      (with-temp-buffer
        (insert head)
        (goto-char (point-min))
        (when (looking-at auto-mode-interpreter-regexp)
          (let ((interpreter (match-string 2)))
            (unless (string-empty-p interpreter) interpreter)))))))

(defun concept--mode-prog-p (mode)
  "Non-nil when MODE is, or derives from, `prog-mode'.
MODE may be an autoloaded mode whose library is not yet loaded; the
library is then loaded, so the ancestry is known rather than guessed."
  (and (symbolp mode)
       (or (provided-mode-derived-p mode 'prog-mode)
           (when (autoloadp (symbol-function mode))
             (ignore-errors
               (load (nth 1 (symbol-function mode)) nil t))
             (provided-mode-derived-p mode 'prog-mode)))))

(defun concept--prog-mode-file-p (file)
  "Non-nil when FILE is source code.
Decided from the file name via `auto-mode-alist', and, when the name is
inconclusive, from the `#!' line via `interpreter-mode-alist' and
`concept-source-interpreters'."
  (or (seq-some (lambda (pair)
                  (and (string-match-p (car pair) file)
                       (concept--mode-prog-p (cdr pair))))
                auto-mode-alist)
      ;; Reading the first line is only worth it for files that could
      ;; plausibly carry a shebang.
      (and (or (null (file-name-extension file))
               (file-executable-p file))
           (let ((interpreter (concept--shebang-interpreter file)))
             (and interpreter
                  (or (seq-some (lambda (rx) (string-match-p rx interpreter))
                                concept-source-interpreters)
                      (concept--mode-prog-p
                       (seq-some (lambda (cell)
                                   (and (string-match-p (car cell) interpreter)
                                        (cdr cell)))
                                 interpreter-mode-alist))))))))

(defcustom concept-plain-text-extensionless-files
  '("readme" "license" "copying" "install" "changelog" "contributing" "security"
    "support" "authors" "contributors" "contribute" "notice" "patents" "version"
    "news" "faq" "bugs" "thanks" "todo" "codeowners" "roadmap")
  "File names treated as plain text for concept map resource indexing."
  :type '(repeat string)
  :group 'concept)

(defcustom concept-plain-text-file-regexps
  '("[A-Z.]+[0-9]*")
  "Regular expression patterns treated as plain text for concept map resource indexing."
  :type '(repeat string)
  :group 'concept)

(defun concept-list-plain-text-file-resources ()
  "Return paths of plain-text `file:' resources referenced in this concept map.

By \"plain text\", we refer to plain text prose files. These are files
it makes sense to search through using natural language search tools
like those provided by the xapian search engine."
  (save-excursion
    (goto-char (point-min))
    (let (text-files)
      (while (re-search-forward "^[ \t]*| *file:[ \t]*$" nil t)
        (dolist (path (concept-get-attribute-data))
          (setq path (and path (string-trim path)))
          (when (and path (not (string-empty-p path)))
            (setq path (expand-file-name path))
            (when (and path
                       (concept--plain-text-p path)
                       (not (member path text-files)))
              (push path text-files)))))
      (nreverse text-files))))

(defun concept-list-plain-text-files (directory)
  "Return absolute paths of likely prose text files under DIRECTORY.
Directories named in `concept-list-source-ignored-directories' are not
descended into."
  (seq-filter #'concept--plain-text-p
              (directory-files-recursively
               directory ""
               nil
               (lambda (path)
                 (not (member (file-name-nondirectory
                               (directory-file-name path))
                              concept-list-source-ignored-directories))))))

(defun concept-expand-plain-text-file-resources (directory &optional filter-regexp)
  "Generate a resource block listing plain text files holding human prose."
  (let ((files (seq-filter (lambda (path)
                             (or (null filter-regexp)
                                 (string-match-p filter-regexp path)))
                           (concept-list-plain-text-files directory))))
    (unless files
      (user-error "No source files found inside directory: %s"
                  (file-name-base directory)))
    (with-temp-buffer
      (insert "@ document\n| file:")
      (dolist (file files)
        (insert (format "\n| {%s}" file)))
      (buffer-string))))

(defcustom concept-list-source-ignored-directories
  '(".git" ".hg" ".svn"
    "node_modules" ".cache" "__pycache__"
    ".tox" ".venv" "venv" ".mypy_cache" ".pytest_cache"
    "target" "dist" "build" "_build"
    ".gradle" ".idea" ".vscode")
  "Directory names `concept-list-source-files' does not descend into.
Matched against each directory's basename, so `.git' is skipped
wherever it appears in the tree."
  :type '(repeat string)
  :group 'concept)

(defun concept-list-source-files (directory)
  "Return absolute paths of likely source files under DIR.
Directories named in `concept-list-source-ignored-directories' are not descended
into."
  (seq-filter #'concept--source-file-p
              (directory-files-recursively
               directory ""
               nil
               (lambda (path)
                 (not (member (file-name-nondirectory
                               (directory-file-name path))
                              concept-list-source-ignored-directories))))))

(defun concept-expand-source-file-resources (directory &optional filter-regexp)
  "Generate a resource block listing source code files."
  (let ((files (seq-filter (lambda (path)
                             (or (null filter-regexp)
                                 (string-match-p filter-regexp path)))
                           (concept-list-source-files directory))))
    (unless files
      (user-error "No source files found inside directory: %s"
                  (file-name-base directory)))
    (with-temp-buffer
      (insert "@ source\n| file:")
      (dolist (file files)
        (insert (format "\n| {%s}" file)))
      (buffer-string))))

(defun concept-expand-list-resources (includes &optional excludes focus prefix suffix)
  "Generate the data needed to quickly construct a resource template.

This function takes two lists of strings as arguments: INCLUDES and
EXCLUDES.  These are regexps which indicate the suffixes of core
concepts.  When PREFIX or SUFFIX are non-nil, then it is expected to
hold a string which is inserted in the line before the main body of the
text.  When FOCUS is non-nil, the focus concept is included in the
consideration of possible exposition lines added to the resulting
resource block.  This command automatically removes any duplicate
lines."
  ;; TODO: would be nice if it looked up to the last match and wasn't greedy
  ;; example: inhibit-local-variables-regexps-variables should return:
  ;;            inhibit-local-variables-regexps
  (setq prefix (concept--expand-list-check-affix prefix "PREFIX")
        suffix (concept--expand-list-check-affix suffix "SUFFIX"))
  (concept--expand-list-check-regexps (append includes excludes))
  (concept--max-words includes)         ; called for its side effect
  (save-excursion
    (concept-goto-last-relationship)
    (let* ((all (append includes excludes))
           (candidates
            (delete-dups
             (delq nil
                   (mapcar (lambda (z)
                             (concept--prefix-before-include z includes -1))
                           (seq-filter
                            (lambda (x)
                              (and (concept--expand-list-match-include x includes)
                                   (not (seq-some (lambda (y) (string-match-p y x))
                                                  excludes))))
                            (append
                             (when (and focus (not (member focus all)))
                               (list (concept-current-focus)))
                             (nreverse (concept-get-child-concepts)))))))))
      (unless candidates
        (user-error "No concept matches %S%s" includes
                    (if excludes (format " (excluding %S)" excludes) "")))
      (mapconcat
       (lambda (string)
         (format "| {%s%s%s}"
                 (if (functionp prefix) (funcall prefix string) prefix)
                 string
                 (if (functionp suffix) (funcall suffix string) suffix)))
       candidates
       "\n"))))

(defun concept-cycle-expression-brackets ()
  "Rotate the brackets used to express the exposition."
  (interactive)
  (when (concept-on-exposition-line)
    (save-excursion
      (beginning-of-line)
      (re-search-forward "[[{‘]" (line-end-position) t)
      (backward-char)
      (let ((opening-bracket (string (char-after (point)))))
        (when (equal opening-bracket "{")
          (replace-regexp-in-region "| +{" "| [" (line-beginning-position) (line-end-position))
          (replace-regexp-in-region "} *$" "]" (line-beginning-position) (line-end-position)))
        (when (equal opening-bracket "[")
          (replace-regexp-in-region "| +\\[" "| ‘" (line-beginning-position) (line-end-position))
          (replace-regexp-in-region "\\] *$" "’" (line-beginning-position) (line-end-position)))
        (when (equal opening-bracket "‘")
          (replace-regexp-in-region "| +‘" "| {" (line-beginning-position) (line-end-position))
          (replace-regexp-in-region "’ *$" "}" (line-beginning-position) (line-end-position)))))))

(defun concept-insert-include-line ()
  "Insert an :include relationship on a new line.
Such lines go inside a relationship block."
  (when (concept-in-relationship-block)
    (concept-add-new-data nil)
    (insert ":include")))

(defun concept-insert-have-line ()
  "Insert a :have relationship on a new line.
Such lines go inside a relationship block."
  (when (concept-in-relationship-block)
    (concept-add-new-data nil)
    (insert ":have")))

(defun concept-insert-include-group ()
  "Insert an include group.
Such lines go inside a relationship block."
  (when (concept-in-relationship-block)
    (concept-goto-next-relationship-boundary)
    (backward-char)
    (concept-insert-include-line)
    (concept-add-new-data nil)))

(defun concept-insert-have-group ()
  "Insert an include group.
Such lines go inside a relationship block."
  (when (concept-in-relationship-block)
    (concept-goto-next-relationship-boundary)
    (backward-char)
    (concept-insert-have-line)
    (concept-add-new-data nil)))

(defun concept-insert-relationship-line (relationship)
  "Insert a relationship line.
Such lines go inside a relationship block."
  (when (concept-in-relationship-block)
    (concept-add-new-data nil)
    (insert (format ":%s" relationship))))

(defun concept-insert-keyword-line (name)
  "Insert a keyword attribute.
An attribute ends with a colon and is only appropriate when inside a
resource block."
  (unless (string-match-p concept-group-name-regexp name)
    (user-error "%s is not a valid keyword name!" name))
  (concept-add-new-data nil)
  (insert (concat name ":")))

(defun concept-insert-note-line ()
  "Insert a note attribute.
An attribute ends with a colon and is only appropriate when inside a
resource block."
  (when (concept-in-resource-block)
    (concept-add-new-data nil)
    (insert "note:")))

(defun concept-on-focus-line ()
  "Test if the current line is a concept focus line."
  (save-excursion
    (beginning-of-line)
    (looking-at "^~")))

(defun concept-on-concept-line ()
  "Test if the current line is a concept line."
  (and (not (concept-in-resource-block))
       (or (concept-on-focus-line)
           (and (concept-on-data-line)
                (not (concept-on-relationship-line))))))

(defun concept-on-concept-or-resource-looking-line ()
  "Test if the current line looks like a concept line."
  (let ((line (concept-current-line)))
    (string-match-p (concat "^[@|~] +" concept-group-name-restriction-regexp) line)))

(defun concept-on-resource-line ()
  "Test if the current line is a resource line.
A resource line starts with an `@' symbol."
  (save-excursion
    (beginning-of-line)
    (string-match-p
     "^[@]"
     (buffer-substring-no-properties
      (point) (min (+ 1 (point)) (line-end-position))))))

(defun concept-in-resource-block ()
  "Test if we are inside a resource block."
  (or
   (concept-on-resource-line)
   (and (concept-on-data-line)
        (save-excursion
          (ignore-errors
            (outline-up-heading 0)
            (concept-on-resource-line))))))

(defun concept-in-relationship-block ()
  "Test if we are inside a relationship block."
  (or
   (concept-on-focus-line)
   (and (concept-on-data-line)
        (save-excursion
          (end-of-line)
          (re-search-backward "^[~@]")
          (concept-on-focus-line)))))

(defun concept-relationship-block-keywords ()
  (unless (concept-in-relationship-block)
    (user-error "Only works in a relationship block!"))
  (save-excursion
    (concept-goto-current-focus)
    (let ((k (concept-relationship-keyword-count))
          keywords)
      (dotimes (_ k)
        (concept-goto-next-relationship)
        (push (concept-current-relationship) keywords))
      keywords)))

(defun concept-in-relationship-block-with-only-include ()
  "Test if the conceptual relationship block is of a special type.

There should be only one relationship group and it's keyword should be `:include'."
  (and (concept-in-relationship-block)
       (= 1 (concept-relationship-group-count))
       (string= "include" (car (concept-relationship-block-keywords)))))

(defun concept-on-relationship-line ()
  "Test if the current line is a relationship line."
  (and (not (concept-in-resource-block))
       (let ((line (concept-current-line)))
         (or (string-match-p "^| +: *$" line)
             (string-match-p "^| +:[^: ]+ *$" line)))))

(defun concept-in-last-relationship-group ()
  "Concept on the last relationship line in the current block."
  (and (or (concept-on-relationship-line)
           (concept-on-data-concept-line))
       (save-excursion
         (concept-goto-next-relationship-boundary)
         (or (concept-on-focus-line)
             (concept-on-resource-line)
             (concept-in-temporary-block)))))

(defun concept-on-attribute-line ()
  "Test if the current line is an attribute line.
An attribute line ends with a colon."
  (and (concept-in-resource-block)
       (let ((line (concept-current-line)))
         (and (string-match-p "^| +" line)
              (or (string-match-p "^| +: *$" line)
                  (string-match-p "[^: ]+: *$" line))))))

(defun concept-get-attribute ()
  "Store the attribute group keyword as a string."
  (when (concept-on-attribute-line)
    (let* ((line (concept-current-line))
           (end  (string-match ":" line))
           (start (1+ (string-match "|" line))))
      (string-trim (substring line start end)))))

(defun concept-get-resource-block-attributes ()
  "Get a list of all the attribute names in a resource block."
  (when (concept-on-resource-line)
    (save-excursion
      (end-of-line)
      (let ((boundary
             (save-excursion
               (outline-next-heading)
               (backward-char)
               (point)))
            (attributes nil))
        (while (re-search-forward concept-attribute-group-name-regexp boundary t)
          (push (substring-no-properties (match-string 1)) attributes))
        (delete-dups (nreverse attributes))))))

(defun concept-get-concept-block-relationships ()
  "Get a list of all the relationship names in a concept block."
  (when (concept-in-relationship-block)
    (save-excursion
      (concept-goto-current-focus)
      (end-of-line)
      (let ((boundary
             (save-excursion
               (outline-next-heading)
               (backward-char)
               (point)))
            (relationships nil))
        (while (re-search-forward concept-relationship-name-regexp boundary t)
          (push (substring-no-properties (match-string 1)) relationships))
        (delete-dups (nreverse relationships))))))

(defun concept-get-concept-block-data-concepts ()
  "Get a list of all the data concept names in a concept block."
  (when (concept-on-focus-line)
    (save-excursion
      (end-of-line)
      (let ((boundary
             (save-excursion
               (outline-next-heading)
               (backward-char)
               (point)))
            (concepts nil))
        (while (re-search-forward concept-object-name-regexp boundary t)
          (push (substring-no-properties (match-string 1)) concepts))
        (delete-dups (nreverse concepts))))))

(defun concept-get-relationship ()
  "Get the relationship name of a relationship line."
  (when (concept-on-relationship-line)
    (let* ((line (concept-current-line))
           (start (string-match ":" line)))
      (substring line (1+ start)))))

(defun  concept-on-exposition-line ()
  "Test if the current line is an exposition line.
An exposition line is a line in a resource block where expository text
is added to give an illustrated example. Practically, it consists of a
line that starts with open and closing squiggly brackets, usually. It
can also start with square brackets, or maybe unicode quotes: ‘’."
  (save-excursion
    (beginning-of-line)
    (or (looking-at-p "^| +{[^}]*} *$")
        (looking-at-p "^| +‘[^‘]*’ *$")
        (and (looking-at-p "^|[ ]*\\[")
             (goto-char (line-end-position))
             (skip-chars-backward " ")
             (eq (char-before) ?\])))))

(defun concept-insert-note-block ()
  "Insert a note block.
A note block has an open and closing bracket. It is the characteristic
syntax to flesh out details on an exposition line."
  (concept-insert-note-line)
  (concept-add-new-data nil)
  (insert "{}")
  (backward-char 1))

(defun concept-insert-keyword-block (name)
  "Insert a keyword block with NAME.
A keyword block has an open and closing bracket. It is the
characteristic syntax to flesh out details on an exposition line."
  (concept-insert-keyword-line name)
  (concept-add-new-data nil)
  (insert "{}")
  (backward-char 1))

(defun concept-insert-relationship-group (name)
  "Insert a relationship group with NAME.
A relationship group has a minimum of two lines. It is the
characteristic syntax to flesh out details on a data concept line."
  (concept-goto-next-relationship-boundary)
  (backward-char)
  (concept-insert-relationship-line name)
  (concept-add-new-data nil))

(defun concept-turn-squiggly-into-square-brackets (string)
  (replace-regexp-in-string "{\\([^}]+\\)}" "[\\1]" string))

(defun concept-turn-square-into-squiggly-brackets (string)
  (replace-regexp-in-string "\\[\\([^]]+\\)\\]" "{\\1}" string))

(defun concept--increment-frequency (key table)
  "Increment the occurrence count for KEY in the hash table."
  (let ((current-count (gethash key table 0)))
    (puthash key (1+ current-count) table)))

(defun concept--frequency (key table)
  "Return the occurrence count for KEY in the hash table."
  (gethash key table 0)) ; Return the count, default to 0 if not found

(defun concept-find-all-relationships ()
  "Find all relationship names in a file.
Sort this relationship in order of usage frequency."
  (let ((pattern ":[^:~ ]+$")
        (relationships (make-hash-table :test 'equal)))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward pattern nil t)
        (let* ((line (concept-current-line))
               (start (1+ (string-match ":" line)))
               (end (length line))
               (entry (string-trim (substring line start end))))
          (when (concept-on-relationship-line)
            (concept--increment-frequency entry relationships)))))
    (let (counts '())
      (maphash (lambda (key count)
                 (push (cons key count) counts))
               relationships)
      (mapcar #'car (sort counts (lambda (a b) (> (cdr a) (cdr b))))))))

(defun concept-find-all-attributes ()
  "Find all attribute names in a file.
Sort these attributes in order of usage frequency."
  (let ((pattern "[^ ]+:")
        (attributes (make-hash-table :test 'equal)))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward pattern nil t)
        (let* ((line (concept-current-line))
               (end (string-match ":" line))
               (start 2)
               (bracket (string-match "{" line))
               (entry (string-trim (substring-no-properties line start end))))
          (when (concept-on-attribute-line)
            (concept--increment-frequency entry attributes)))))
    (let (counts '())
      (maphash (lambda (key count)
                 (push (cons key count) counts))
               attributes)
      (mapcar #'car (sort counts (lambda (a b) (> (cdr a) (cdr b))))))))

(defun concept-find-all-resources ()
  "Find all resource names in a file.
Sort these names in order of usage frequency."
  (let ((pattern "^@")
        (resources (make-hash-table :test 'equal)))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward pattern nil t)
        (let* ((line (concept-current-line))
               (end (length line))
               (start (1+ (string-match "@" line)))
               (entry (substring line start end)))
          (when (concept-on-resource-line)
            (concept--increment-frequency entry resources)))))
    (let (counts '())
      (maphash (lambda (key count)
                 (push (cons key count) counts))
               resources)
      (mapcar #'car (sort counts (lambda (a b) (> (cdr a) (cdr b))))))))

(defun concept-find-all-expositions (attribute)
  "Find all expositions for a specific attribute in a concept file.
Sort these names in order of usage frequency."
  (let ((expositions (make-hash-table :test 'equal)))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward (format "^| *%s:" attribute) nil t)
        (let ((current-data (concept-get-attribute-data))
              (current-attrib (concept-current-attribute)))
          (when (string-equal attribute current-attrib)
            (dolist (entry current-data)
              (concept--increment-frequency entry expositions))))))
    (let (counts '())
      (maphash (lambda (key count)
                 (push (cons key count) counts))
               expositions)
      (mapcar #'car (sort counts (lambda (a b) (> (cdr a) (cdr b))))))))

(defun concept-find-all-concepts ()
  "Find all concept names in a file.
Sort these names in order of usage frequency."
  (let ((pattern concept-subject-or-object-line-regexp)
        (concepts (make-hash-table :test 'equal)))
    (save-excursion
      (concept--goto-first-heading)
      (while (re-search-forward pattern nil t)
        (unless (or (concept-on-blank-line)
                    (concept-current-line-empty-p))
          (let* ((line (concept-current-line))
                 (start 2)
                 (entry (string-trim-left (substring line start))))
            (concept--increment-frequency entry concepts)))))
    (let (counts '())
      (maphash (lambda (key count)
                 (push (cons key count) counts))
               concepts)
      (mapcar #'car (sort counts (lambda (a b) (> (cdr a) (cdr b))))))))

(defun concept-current-attribute ()
  "Get the current attribute and return it as a string."
  (save-excursion
    (while (and (not (bobp)) (concept-on-exposition-line))
      (forward-line -1))
    (and (concept-on-attribute-line)
         (progn
           (beginning-of-line)
           (let* ((line  (concept-current-line))
                  (start (string-match "[^| :]" line))
                  (end   (string-match ":" line))
                  (entry (string-trim
                          (substring-no-properties line start end))))
             entry)))))

(defun concept-next-attribute ()
  "Get the next attribute and return it as a string."
  (when (and (concept-in-resource-block)
             (not (concept-on-resource-line)))
    (save-excursion
      (concept-goto-next-attribute-boundary)
      (concept-current-attribute))))

(defun concept-current-exposition ()
  "Get the current exposition and return it as a string."
  (when (concept-on-exposition-line)
    (save-excursion
      (beginning-of-line)
      (let* ((line (concept-current-line))
             (start (string-match "{" line))
             (end (string-match "}" line))
             (entry (string-trim (substring-no-properties line (1+ start) end))))
        entry))))

(defun concept-next-exposition ()
  "Get the next exposition and return it as a string."
  (when (concept-on-exposition-line)
    (save-excursion
      (forward-line)
      (when (concept-on-exposition-line)
        (concept-current-exposition)))))

(defun concept-current-concept ()
  "Get the current concept and return as a string."
  (when (concept-on-concept-line)
    (if (concept-on-blank-line)
        ""
      (let* ((line (concept-current-line))
             (end (length line))
             (start 2)
             (entry (string-trim (substring line start end))))
        entry))))

(defun concept-next-data-concept ()
  "Get the next data concept and return it a as a string."
  (save-excursion
    (concept-goto-next-data-concept)
    (concept-current-concept)))

(defun concept-current-focus ()
  "Get the current focus concept as a string."
  (save-excursion
    (concept-goto-current-focus)
    (concept-current-concept)))

(defun concept-current-relationship ()
  "Get the current relationship and return it as a string."
  (when (and (concept-in-relationship-block)
             (concept-on-data-line))
    (if (concept-on-relationship-line)
        (concept-get-relationship)
      (save-excursion
        (re-search-backward "^| +:")
        (concept-get-relationship)))))

(defun concept-current-relationship-line ()
  "Get the line number of the current relationship."
  (when (and (concept-in-relationship-block)
             (concept-on-data-line))
    (if (concept-on-relationship-line)
        (line-number-at-pos)
      (save-excursion
        (re-search-backward "^| +:")
        (line-number-at-pos)))))

(defun concept-current-attribute-line ()
  "Get the line number of the current attribute."
  (when (and (concept-in-resource-block)
             (concept-on-data-line))
    (if (concept-on-attribute-line)
        (line-number-at-pos)
      (save-excursion
        (concept-goto-last-attribute)
        (line-number-at-pos)))))

(defun concept-current-resource ()
  "Get the current resource and return as a string."
  (when (concept-in-resource-block)
    (concept-goto-current-resource)
    (unless (concept-on-blank-line)
      (let* ((line (concept-current-line))
             (end (length line))
             (start 2)
             (entry (string-trim (substring-no-properties line start end))))
        entry))))

(defun concept-current-resource-name ()
  "Get the name of the current resource."
  (when (concept-in-resource-block)
    (save-excursion
      (end-of-line)
      (re-search-backward "^@ +" nil t)
      (concept-current-resource))))

(defun concept-change-concept ()
  "Replace the current concept with another one.
Choose the new concept from initially ordered list of all concepts."
  (interactive)
  (when (concept-on-concept-line)
    (let* ((choices (concept-find-all-concepts))
           (current (concept-current-concept))
           (current* (downcase current))
           (vertico-sort-function nil)
           (pick (completing-read
                  "Concept: "
                  (sort
                   choices
                   (lambda (a b)
                     (< (string-distance (downcase a) current*)
                        (string-distance (downcase b) current*))))
                  nil t current)))
      (when (< 0 (length pick))
        (beginning-of-line)
        (skip-syntax-forward " ")
        (forward-char)
        (unless (or (equal (point) (line-end-position))
                    (equal (point) (- (line-end-position) 1)))
          (kill-line))
        (insert " ")
        (insert pick)
        (when (looking-at "~")
          (insert "\n"))
        (end-of-line)
        (delete-horizontal-space)))))

(defun concept-kill-concept-at-point ()
  (interactive)
  (when (and (concept-on-exposition-line)
             (concept-inside-delimiters-p))
    (let* ((opening (concept-current-delimiter))
           (closing (concept-closing-delimiter opening))
           (separator
            (concat "\\(?:[ \t]\\|"
                    (regexp-quote opening) "\\|"
                    (regexp-quote closing) "\\)"))
           (line-beg (line-beginning-position))
           (line-end (line-end-position))
           (start (point))
           beg end)
      (save-excursion
        (setq beg (if (re-search-backward separator line-beg t)
                      (match-end 0)
                    line-beg))
        (goto-char beg)
        (skip-chars-forward "(" end)
        (setq beg (point))
        (goto-char start)
        (setq end (if (re-search-forward separator line-end t)
                      (match-beginning 0)
                    line-end))
        (goto-char end)
        (skip-chars-backward ".:);," beg)
        (setq end (point)))
      (when (< beg end)
        (kill-region beg end)))))

(defun concept-change-concept-at-point ()
  "Replace the current concept at point with another one.

Choose the new concept from initially ordered list of all concepts."
  (interactive)
  (let* ((choices (concept-find-all-concepts))
         (current (or (thing-at-point 'symbol t) ""))
         (vertico-sort-function nil)
         (pick (completing-read
                "Concept: "
                (sort
                 choices
                 (lambda (a b)
                   (< (string-distance a current)
                      (string-distance b current))))
                nil t current)))
    (when (< 0 (length pick))
      (when (not (string-empty-p current))
        (concept-kill-concept-at-point))
      (insert pick))))

(defun concept-insert-concept-at-point ()
  "Insert an existing concept at point.

Choose the new concept from the ordered list of all concepts."
  (interactive)
  (let* ((choices (concept-find-all-concepts))
         (vertico-sort-function nil)
         (pick (completing-read
                "Concept: "
                choices
                nil t)))
    (when (< 0 (length pick))
      (insert pick))))

(defun concept-change-exposition ()
  "Replace the current data with other data with the same attribute elsewhere."
  (interactive)
  (when (concept-on-exposition-line)
    (let* ((attrib (concept-current-attribute))
           (choices (concept-find-all-expositions attrib))
           (current (concept-current-exposition))
           (completion-ignore-case t)
           (completion-styles '(orderless basic))
           (vertico-sort-override-function #'vertico-sort-length-alpha)
           (vertico-sort-function nil)
           (pick (completing-read
                  "Exposition: "
                  (sort
                   choices
                   (lambda (a b)
                     (< (string-distance a current)
                        (string-distance b current))))
                  nil t nil)))
      (when (< 0 (length pick))
        (beginning-of-line)
        (forward-char 1)
        (unless (or (equal (point) (line-end-position))
                    (equal (point) (- (line-end-position) 1)))
          (kill-line))
        (insert " {")
        (insert pick)
        (insert "}")))))

(defun concept-slurp-next-concept ()
  "Convert the next focus concept into a data concept for the current focus.
This also has the useful behavior of removing blank lines in
relationship blocks. That behavior may be the most useful one provided
by this command in practice."
  (interactive)
  (when (concept-on-data-line)
    (let ((is-blank (concept-on-blank-line))
          (line-move-visual nil))
      (cond ((and is-blank
                  (null (concept-get-child-concepts))
                  (save-excursion
                    (forward-line)
                    (and (concept-on-focus-line)
                         (eq 0 (concept-relationship-count)))))
             (kill-whole-line)
             (concept-toggle-focus-data)
             (end-of-line))
            (is-blank
             (kill-whole-line)
             (forward-line -1)
             (end-of-line))
            ((and (concept-on-data-concept-line)
                  (save-excursion
                    (forward-line)
                    (concept-on-focus-line)))
             (forward-line)
             (kill-ring-save (line-beginning-position) (line-end-position))
             (when (<= (concept-relationship-count) 1)
               (concept-toggle-focus-data)
               (when (save-excursion
                       (forward-line)
                       (concept-on-relationship-line))
                 (forward-line)
                 (kill-whole-line)))
                 (end-of-line))
            ((and (concept-on-relationship-line)
                  (save-excursion
                    (forward-line)
                    (concept-on-focus-line)
                    (eq 0 (concept-relationship-count))))
             (forward-line)
             (concept-toggle-focus-data)
             (end-of-line))
            ((and (concept-on-relationship-line)
                  (not (concept-in-last-relationship-group))
                  (string= (concept-current-relationship)
                           (concept-next-relationship)))
             (concept-goto-next-relationship-boundary)
             (delete-line)
             (end-of-line))
            ((save-excursion
               (forward-line)
               (concept-on-data-line))
             (when is-blank
               (beginning-of-line)
               (forward-char 2)
               (kill-line)
               (kill-forward-chars 2)))))))

(defun concept-slurp-next-resource ()
  "Consume the next resource and all its attributes and data into the current resource."
  (interactive)
  (when (concept-on-exposition-line)
    (cond ((concept-on-blank-exposition-line)
           (kill-whole-line)
           (beginning-of-line)
           (re-search-forward "[^| ]" (line-end-position) t)
           (forward-line -1)
           (end-of-line)
           (when (concept-on-exposition-line)
             (backward-char)))
          ((and (concept-on-last-line-in-block-p)
                (not (concept-on-last-line-p))
                (save-excursion
                  (forward-line)
                  (concept-on-resource-line)))
           (let ((last-resource (concept-current-resource-name))
                 (last-keyword (concept-current-attribute))
                 (line-move-visual nil))
             (forward-line)
             (let ((next-resource (concept-current-resource-name))
                   (next-keyword (save-excursion (forward-line) (concept-current-attribute))))
               (if (equal last-resource next-resource)
                   (progn
                     (kill-whole-line)
                     (when (equal last-keyword next-keyword)
                       (kill-whole-line))
                     (end-of-line))
                 (forward-line -1)
                 (end-of-line)
                 (when (concept-on-exposition-line)
                   (backward-char)))))))))

(defun concept-slurp-next-attribute ()
  "Consume the next resource and all its attributes and data into the current resource."
  (interactive)
  (when (or (concept-on-exposition-line)
            (and (concept-on-blank-line)
                 (concept-in-resource-block)))
    (cond ((concept-on-blank-exposition-line)
           (kill-whole-line)
           (if (save-excursion
                   (forward-line -1)
                   (concept-on-attribute-line))
               (progn
                 (forward-line -1)
                 (kill-whole-line))
             (forward-line -1))
           (end-of-line)
           (when (concept-on-exposition-line)
             (backward-char)))
          ((concept-on-blank-line)
           (kill-whole-line)
           (end-of-line)
           (when (concept-on-exposition-line)
             (backward-char)))
          ((concept-on-last-line-in-block-p)
           (end-of-line)
           (backward-char))
          ((and (not (concept-on-last-line-in-block-p))
                (save-excursion
                  (forward-line)
                  (concept-on-attribute-line)))
           (let ((resource (concept-current-resource-name))
                 (keyword (concept-current-attribute))
                 (line-move-visual nil))
             (forward-line)
             (let ((next-keyword (concept-current-attribute)))
               (if (equal keyword next-keyword)
                   (progn
                     (kill-whole-line)
                     (end-of-line))
                 (forward-line -1)
                 (end-of-line)
                 (when (concept-on-exposition-line)
                   (backward-char)))))))))

(defun concept-slurp-next-relationship-group ()
  "Consume the next relationship and all its attributes and data into the current relationship group."
  (interactive)
  (when (and (concept-on-data-concept-line)
             (not (concept-on-last-line-in-block-p))
             (save-excursion
               (forward-line)
               (concept-on-relationship-line)))
    (let ((relationship (concept-current-relationship))
          (line-move-visual nil))
      (forward-line)
      (let ((next-relationship  (concept-current-relationship)))
        (if (equal relationship next-relationship)
            (progn
              (kill-whole-line)
              (end-of-line))
          (forward-line -1)
          (end-of-line))))))

(defun concept-kill-resource ()
  (when (and (derived-mode-p 'concept-mode)
             (concept-on-resource-line))
    (let ((beg (line-beginning-position)))
      (let ((end (save-excursion
                   (outline-end-of-subtree)
                   (when (concept-in-temporary-block)
                     (re-search-backward "^|" beg t)
                     (end-of-line))
                   (point))))
        (kill-region beg end)))
    (delete-line)
    (forward-line -1)
    (end-of-line)
    (skip-chars-backward " ")))

(defun concept-slurp-current-resource (&optional n)
  "Make the current resource belong to the Nth next idea."
  (interactive "p")
  (when (null n) (setq n 1))
  (when (and (derived-mode-p 'concept-mode)
             (concept-on-resource-line)
             (concept-map-has-more-concept-blocks))
    (let* ((offset (- (point) (line-beginning-position)))
           (target (save-excursion
                     (concept-goto-current-focus)
                     (dotimes (_ n)
                       (unless (concept-map-has-more-concept-blocks)
                         (user-error "Not enough subsequent ideas"))
                       (concept-goto-next-concept-block))
                     (concept-end-of-subtree)
                     (copy-marker (point)))))
      (concept-kill-resource)
      (goto-char target)
      (set-marker target nil)
      (end-of-line)
      (insert "\n")
      (let ((yank-beg (point)))
        (yank)
        (goto-char (+ yank-beg offset))))))

(defun concept-slurp-all-resources (&optional n)
  "Move all resources under the current idea forward N ideas."
  (interactive "p")
  (when (null n) (setq n 1))
  (when (and (derived-mode-p 'concept-mode)
             (or (concept-on-resource-line)
                 (concept-on-concept-line)))
    (let* ((offset (- (point)
                      (save-excursion
                        (concept-goto-first-resource-block-in-idea)
                        (line-beginning-position))))
           (target (save-excursion
                     (concept-goto-current-focus)
                     (dotimes (_ n)
                       (unless (concept-map-has-more-concept-blocks)
                         (user-error "Not enough subsequent ideas"))
                       (concept-goto-next-concept-block))
                     (concept-end-of-subtree)
                     (copy-marker (point)))))
      (concept-kill-all-resources)
      (goto-char target)
      (set-marker target nil)
      (end-of-line)
      (insert "\n")
      (let ((yank-beg (point)))
        (yank)
        (goto-char (+ yank-beg offset))))))

(defun concept-slurp-next-dwim (arg)
  "Consume the next grouping and all its data into the current grouping."
  (interactive "P")
  (cond ((or (and (concept-on-data-concept-line)
                  (or (concept-on-blank-line)
                      (concept-on-last-line-in-block-p)))
             (concept-on-relationship-line))
         (concept-slurp-next-concept))
        ((and (concept-on-data-concept-line)
              (save-excursion
                (forward-line)
                (concept-on-data-concept-line)))
         (end-of-line)
         (let ((beg (point)))
           (skip-chars-forward "\n| ")
           (delete-region beg (point)))
         (insert "-")
         (end-of-line)
         (skip-chars-backward " \t"))
        ((and (concept-on-focus-line)
              (= 0 (concept-relationship-count))
              (save-excursion
                (forward-line)
                (and (concept-on-focus-line)
                     (= 0 (concept-relationship-count)))))
         (end-of-line)
         (concept-insert-include-line)
         (concept-add-new-data nil)
         (concept-slurp-next-concept))
        ((and (concept-on-focus-line)
              (concept-map-has-more-concept-blocks)
              (string= (concept-current-focus) (concept-next-focus))
              (= (concept-resource-block-count) 0))
         (concept-end-of-subtree)
         (forward-char)
         (kill-whole-line)
         (forward-line -1)
         (end-of-line))
        ((and (concept-on-exposition-line)
              (save-excursion
                (forward-line)
                (concept-on-exposition-line)))
         (end-of-line)
         (skip-syntax-backward " ")
         (backward-char)
         (delete-region
          (point)
          (save-excursion
            (skip-chars-forward "|}{][‘’\n ")
            (point)))
         (insert " "))
        ((and (concept-on-exposition-line)
              (concept-on-last-line-in-block-p))
         (concept-slurp-next-resource))
        ((and (concept-on-exposition-line)
              (concept-on-blank-exposition-line)
              (save-excursion
                (forward-line) (concept-on-exposition-line)))
         (kill-whole-line)
         (if (concept-on-attribute-line)
             (progn
               (forward-line -1)
               (end-of-line))
           (end-of-line)
           (backward-char)))
        ((concept-on-resource-line)
         (if arg
             (cond ((and (integerp arg) (< arg 0))
                    (concept-slurp-all-resources (- arg)))
                   ((natnump arg)
                    (concept-slurp-current-resource arg))
                   ((listp arg)
                    (concept-slurp-all-resources 1))
                   (t
                    (concept-slurp-current-resource)))
           (concept-slurp-current-resource)))
        ((or (concept-on-exposition-line)
             (and (concept-in-resource-block)
                  (concept-on-data-line)))
         (concept-slurp-next-attribute))
        ((concept-on-data-concept-line)
         (concept-slurp-next-relationship-group))))

(defun concept-barf-current-concept ()
  "Convert the current data concept into a new focus concept."
  (interactive)
  (let ((on-data-line (concept-on-data-line))
        (on-focus-line (concept-on-focus-line))
        (on-blank-line (concept-on-blank-line))
        (line-move-visual nil))
    (cond
     ((and on-focus-line
           (equal 0 (concept-relationship-count)))
      (concept-toggle-focus-data)
      (end-of-line))
     ((and on-focus-line
           (concept-map-has-more-concept-blocks -1)
           (string= (concept-current-focus) (concept-last-focus))
           (save-excursion
             (concept-goto-previous-concept-block)
             (= (concept-resource-block-count) 0)))
      (concept-goto-previous-concept-block)
      (concept-end-of-subtree)
      (forward-char)
      (kill-whole-line)
      (forward-line -1)
      (end-of-line))
     ((and on-data-line (not on-blank-line))
      (kill-whole-line)
      (forward-char -1)
      (when (= 0 (concept-relationship-group-concept-count))
        (delete-line))
      (re-search-forward "^~" nil t)
      (beginning-of-line)
      (open-line 1)
      (yank)
      (when (concept-current-line-empty-p)
        (delete-line))
      (forward-line -1)
      (concept-toggle-focus-data)
      (end-of-line)))))

(defun concept-barf-current-exposition ()
  "Separate the current exposition line from it's attribute into a new one."
  (interactive)
  (when (concept-on-exposition-line)
    (let ((keyword (concept-current-attribute))
          (data    (save-excursion
                     (concept-goto-last-attribute)
                     (concept-get-attribute-data))))
      (when (and (< 1 (length data))
                 (not (save-excursion
                        (forward-line -1)
                        (concept-on-attribute-line))))
        (beginning-of-line)
        (insert (format "| %s:\n" keyword))
        (end-of-line)
        (backward-char)))))

(defun concept-barf-current-attribute ()
  "Separate the current attribute group from it's resource block into a new one."
  (interactive)
  (when (and (concept-on-attribute-line)
             (< 1 (concept-resource-keyword-count)))
    (let ((keyword  (concept-current-attribute))
          (resource (concept-current-resource-name))
          (data     (concept-get-attribute-data)))
      (kill-region
       (line-beginning-position)
       (save-excursion
         (concept-goto-next-attribute-boundary)
         (point)))
      (end-of-line)
      (when (or (concept-on-resource-line)
                (concept-on-focus-line))
        (forward-line -1)
        (beginning-of-line))
      (concept-end-of-subtree)
      (newline)
      (insert (format "@ %s\n" resource))
      (insert (format "| %s:" keyword))
      (dolist (line data)
        (let* ((delim (concept-pick-needed-data-delimiters line)))
          (newline)
          (insert "| " delim)
          (backward-char)
          (insert line)
          (end-of-line))))
    (backward-char)))

(defun concept-barf-current-resource (&optional n)
  "Make the current resource belong the Nth previous idea."
  (interactive "p")
  (when (null n) (setq n 1))
  (when (and (derived-mode-p 'concept-mode)
             (concept-on-resource-line)
             (concept-map-has-more-concept-blocks -1))
    (let* ((offset (- (point) (line-beginning-position)))
           (target (save-excursion
                     (concept-goto-current-focus)
                     (dotimes (_ n)
                       (unless (concept-map-has-more-concept-blocks -1)
                         (user-error "Not enough previous ideas"))
                       (concept-goto-previous-concept-block))
                     (concept-end-of-subtree)
                     (point))))
      (concept-kill-resource)
      (goto-char target)
      (end-of-line)
      (insert "\n")
      (let ((yank-beg (point)))
        (yank)
        (goto-char (+ yank-beg offset))))))

(defun concept-barf-all-resources (&optional n)
  "Move all resources under the current idea backward N ideas."
  (interactive "p")
  (when (null n)
    (setq n 1))
  (when (and (derived-mode-p 'concept-mode)
             (or (concept-on-resource-line)
                 (concept-on-concept-line)))
    (let* ((offset (- (point)
                      (save-excursion
                        (concept-goto-first-resource-block-in-idea)
                        (line-beginning-position))))
           (target
            (save-excursion
              (concept-goto-current-focus)
              (dotimes (_ n)
                (unless (concept-map-has-more-concept-blocks -1)
                  (user-error "Not enough previous ideas"))
                (concept-goto-previous-concept-block))
              (concept-end-of-subtree)
              (point))))
      (concept-kill-all-resources)
      (goto-char target)
      (end-of-line)
      (insert "\n")
      (let ((yank-beg (point)))
        (yank)
        (goto-char (+ yank-beg offset))))))

(defun concept-barf-current-relationship ()
  "Separate the current relationship group from it's relationship block into a new one."
  (interactive)
  (when (and (concept-on-relationship-line)
             (< 1 (concept-relationship-group-count)))
    (let ((relationship  (concept-current-relationship))
          (focus (concept-current-focus))
          (data  (nreverse (concept-get-child-concepts))))
      (kill-region (line-beginning-position) (save-excursion (concept-goto-next-relationship-boundary) (point)))
      (end-of-line)
      (forward-line -1)
      (outline-end-of-subtree)
      (newline)
      (insert (format "~ %s\n" focus))
      (insert (format "| :%s" relationship))
      (dolist (line data)
        (newline)
        (insert (format "| %s" line)))
      (search-backward (format ":%s" relationship))
      (end-of-line))))

(defun concept-barf-next-dwim (arg)
  (interactive "P")
  (cond ((concept-on-concept-line)
         (concept-barf-current-concept))
        ((concept-on-relationship-line)
         (concept-barf-current-relationship))
        ((concept-on-attribute-line)
         (concept-barf-current-attribute))
        ((concept-on-resource-line)
         (if arg
             (cond ((and (integerp arg) (< arg 0))
                    (concept-barf-all-resources (- arg)))
                   ((natnump arg)
                    (concept-barf-current-resource arg))
                   ((listp arg)
                    (concept-barf-all-resources 1))
                   (t
                    (concept-barf-current-resource)))
           (concept-barf-current-resource)))
        ((concept-on-exposition-line)
         (concept-barf-current-exposition))))

(defun concept-change-resource ()
  "Replace the current resource with another one.

Choose the new resource from initially ordered list of all resources."
  (interactive)
  (when (concept-on-resource-line)
    (let* ((choices (concept-find-all-resources))
           (current (concept-current-resource))
           (vertico-sort-function nil)
           (pick (completing-read
                  "Resource: "
                  (sort
                   choices
                   (lambda (a b)
                     (< (string-distance a current)
                        (string-distance b current))))
                  nil t nil)))
      (when (< 0 (length pick))
        (beginning-of-line)
        (re-search-forward "[^@ ]" nil t)
        (backward-char 1)
        (kill-line)
        (insert pick)))))

(defun concept-change-relationship ()
  "Replace the current relationship with another one.

Choose the new relationship from initially ordered list of all relationships."
  (interactive)
  (when (concept-on-relationship-line)
    (let* ((choices (concept-find-all-relationships))
           (vertico-sort-function nil)
           (pick (completing-read
                  "Relationship: "
                  choices
                  nil t nil)))
      (when (< 0 (length pick))
        (beginning-of-line)
        (re-search-forward ":" nil t)
        (when (not (looking-at " *$"))
          (kill-line))
        (insert pick)))))

(defun concept-change-attribute ()
  "Replace the current attribute with another one.

Choose the new attribute from initially ordered list of all attributes."
  (interactive)
  (when (concept-on-attribute-line)
    (let* ((choices (concept-find-all-attributes))
           (vertico-sort-function nil)
           (pick (completing-read
                  "Attribute: "
                  choices
                  nil t nil)))
      (when (< 0 (length pick))
        (beginning-of-line)
        (kill-line)
        (insert "| ")
        (insert pick)
        (insert ":")))))

(defun concept-change-concept-or-resource ()
  "Replace the current concept or resource with another one.

This is a wrapper convenience function."
  (interactive)
  (when (concept-on-concept-line)
    (concept-change-concept))
  (when (not
         (or (concept-in-relationship-block)
             (concept-in-resource-block)))
    (concept-change-concept-at-point))
  (when (concept-on-resource-line)
    (concept-change-resource)))

(defun concept-change-concept-at-point-dwim ()
  "Change the concept at point on exposition lines."
  (interactive)
  (cond ((and (concept-on-exposition-line)
             (concept-inside-delimiters-p))
         (concept-change-concept-at-point))
        ((and (concept-on-concept-line)
              (looking-at "[^~| ]"))
         (concept-change-concept))
        ((not (or (concept-in-relationship-block)
                  (concept-in-resource-block)))
         (concept-change-concept-at-point))))

(defun concept-change-attribute-or-relationship ()
  "Replace the current attribute or relationship with another one.

This is a wrapper function useful for interactive usage."
  (interactive)
  (when (concept-on-attribute-line)
    (concept-change-attribute))
  (when (concept-on-relationship-line)
    (concept-change-relationship)))

(defun concept-paste-matches-as-text (only-unique)
  "Paste data on the kill ring intelligently into a concept map."
  (interactive "P")
  (let* ((text (if (fboundp 'read-from-kill-ring)
                   (read-from-kill-ring "Yank: ")
                 (completing-read "Yank: " kill-ring nil t)))
         (matches (split-string text "\n" t "")))
    (insert
     (mapconcat
      (lambda (match)
        (if (string-match-p "^| +[[{‘]" match)
            (concept-get-expository-data-from-string match)
          (replace-regexp-in-string "^| +" "" match)))
      (if only-unique (delete-dups matches) matches)
      "\n"))))

(defun concept-paste-matches-as-data (only-unique)
  "Paste data on the kill ring intelligently into a concept map."
  (interactive "P")
  (when (derived-mode-p 'concept-mode)
    (let ((as-concepts (concept-in-relationship-block))
          (on-data-line (concept-on-data-line))
          (buffer (current-buffer)))
      (let ((matches
             (with-temp-buffer
               (yank-pop)
               (goto-char (point-min))
               (replace-regexp "^| +" "")
               (buffer-string))))
        (insert
         (mapconcat
          (if as-concepts
              (lambda (match)
                (downcase (replace-regexp-in-string " +" "-" match)))
            (lambda (match)
              (let ((delims (concept-pick-needed-data-delimiters match)))
                (with-temp-buffer
                  (insert delims)
                  (backward-char)
                  (insert match)
                  (buffer-string)))))
          (let ((data (split-string matches "\n" t "[\n\t ]+")))
            (if only-unique (delete-dups data) data))
          "\n| "))))))

(defun concept-paste-matches-dwim (arg)
  "Paste matches in a helpful way."
  (interactive "P")
  (if (or (concept-in-relationship-block)
          (concept-in-resource-block))
      (concept-paste-matches-as-data arg)
    (concept-paste-matches-as-text arg)))

(defun concept--parse-temporary-data-line (line)
  "Parse LINE into a list of raw temporary-data tokens."
  (let ((i 0) (n (length line)) (items nil))
    (while (< i n)
      (let ((c (aref line i)))
        (if (memq c '(?\s ?\t))
            (setq i (1+ i))
          (let* ((pair  (assoc c concept--funcall-bracket-pairs))
                 (close (cdr pair))
                 (start i))
            (if (null pair)
                (progn
                  (while (and (< i n)
                              (not (memq (aref line i) '(?\s ?\t))))
                    (setq i (1+ i)))
                  (push (substring line start i) items))
              (setq i (1+ i))
              (let ((depth 1)
                    (symmetric (eq c close)))
                (while (and (< i n) (> depth 0))
                  (let ((cc (aref line i)))
                    (cond (symmetric (when (eq cc c) (setq depth 0)))
                          ((eq cc c)     (setq depth (1+ depth)))
                          ((eq cc close) (setq depth (1- depth)))))
                  (setq i (1+ i)))
                (push (substring line start i) items)))))))
    (nreverse items)))

(defun concept--unwrap-temporary-data-item (item)
  "Strip one layer of delimiters from ITEM, if present."
  (if (> (length item) 1)
      (let* ((open  (aref item 0))
             (close (cdr (assoc open concept--funcall-bracket-pairs)))
             (last  (aref item (1- (length item)))))
        (if (and close (eq last close))
            (substring item 1 -1)
          item))
    item))

(defun concept-split-temporary-data-line ()
  "Split the current line into one line per temporary data item."
  (interactive)
  (let* ((line (concept-current-line))
         (items (mapcar #'concept--unwrap-temporary-data-item
                        (concept--parse-temporary-data-line line))))
    (delete-region (line-beginning-position) (line-end-position))
    (insert (mapconcat #'identity items "\n"))))

(defun concept-combine-temporary-data-into-line ()
  "Combine multiple lines of data in a temporary block into one long line."
  (let ((string (concept-get-temporary-block-string)))
    (concept-kill-temporary-block-region)
    (beginning-of-line)
    (open-line 1)
    (insert
     (mapconcat
      (lambda (line)
        (if (or (string-match-p concept-group-name-regexp line)
                (string-match-p "^[[:alnum:]]+$" line))
            line
          (let ((delims (concept-pick-needed-data-delimiters line)))
            (with-temp-buffer
              (insert delims)
              (backward-char)
              (insert line)
              (buffer-string)))))
      (string-split string "\n" t "")
      " "))))

(defun concept-transpose-temporary-data ()
  "Transpose temporary data in an intelligent way."
  (interactive)
  (when (concept-in-temporary-block)
    (let ((reg (concept-get-temporary-block-region)))
      (if (= (line-number-at-pos (car reg))
             (line-number-at-pos (cdr reg)))
          (concept-split-temporary-data-line)
        (concept-combine-temporary-data-into-line)))))

(defun concept-isearch-copy-all-matches ()
  "End isearch and copy all matches of its current search.

This places the data on the kill ring separated by new lines."
  (interactive)
  (let ((query isearch-string)
        (regexp isearch-regexp)
        (case-fold-search isearch-case-fold-search)
        matches)
    (isearch-done)
    (unless (string-empty-p query)
      (save-excursion
        (goto-char (point-min))
        (while (if regexp
                   (re-search-forward query nil t)
                 (search-forward query nil t))
          (push (match-string-no-properties 0) matches)))
      (if matches
          (progn
            (kill-new
             (mapconcat
              #'identity
              (nreverse matches)
              "\n"))
            (message "Copied %d matches" (length matches)))
        (message "No matches")))))

(defun concept-vertico-insert-current-candidates ()
  "Replace text before the original point with Vertico's remaining candidates.

This is intended to enter multiple data concepts at the same time."
  (interactive)
  (unless (and (minibufferp) (boundp 'vertico--candidates))
    (user-error "No active Vertico completion"))
  (when-let* ((target (window-buffer (minibuffer-selected-window)))
              (in-concept-mode
               (with-current-buffer target (derived-mode-p 'concept-mode)))
              (in-rel-block
               (with-current-buffer target (concept-in-relationship-block)))
              (on-data-concept-line
               (with-current-buffer target
                 (and (not (concept-on-relationship-line))
                      (not (concept-on-focus-line)))))
              (candidates (copy-sequence vertico--candidates))
              (prompt (minibuffer-prompt))
              (has-colon (string-match-p ":" prompt))
              (suffix
               (let ((raw-suffix
                      (replace-regexp-in-string
                       " +" "-"
                       (downcase
                        (substring prompt
                                   0
                                   (string-match ":" prompt))))))
                 (if (string-suffix-p "s" raw-suffix)
                     raw-suffix
                   (if (string-suffix-p "y" raw-suffix)
                       (concat (substring raw-suffix nil (1- (length raw-suffix))) "ies")
                     (concat raw-suffix "s")))))
              (text (mapconcat
                     (lambda (x)
                       (let ((name (string-trim-right x)))
                         (if (string= suffix "concepts")
                             name
                           (concat name "-" suffix))))
                     candidates "\n| "))
              (marker (with-current-buffer target (copy-marker (point) t))))
    (run-at-time
     0 nil
     (lambda ()
       (when (buffer-live-p target)
         (with-current-buffer target
           (goto-char marker)
           (delete-region (line-beginning-position) (point))
           (insert "| " text)))
       (set-marker marker nil)))
    (exit-minibuffer)))

(defun concept--minibuffer-string-insert (str)
  (with-selected-window (or (active-minibuffer-window)
                            (error "No active minibuffer"))
    (delete-minibuffer-contents)
    (insert str)))

(defun concept-minibuffer-insert-public-elisp-regexp ()
  (interactive)
  (concept--minibuffer-string-insert
   "\\([^-]+-\\)+[^-]+\\'"))

(defun concept-minibuffer-insert-private-elisp-regexp ()
  (interactive)
  (concept--minibuffer-string-insert
   "\\`[^-]+\\(--[^-]+\\)+\\(-[^-]+\\)*$"))

(defun concept-minibuffer-insert-max-length-regexp (length)
  (interactive
   (list (let ((enable-recursive-minibuffers t))
           (read-number "Max Length: "))))
  (concept--minibuffer-string-insert
   (format
    "\\`[^\\n]\\{0,%d\\}\\'" length)))

(transient-define-prefix concept-minibuffer-query-helper ()
  ""
  ["Concept Query Helper"
   ("P" "Public Elisp" concept-minibuffer-insert-public-elisp-regexp)
   ("p" "Private Elisp" concept-minibuffer-insert-private-elisp-regexp)
   ("M" "Max Length" concept-minibuffer-insert-max-length-regexp)
   ])

(with-eval-after-load 'vertico
  (define-key vertico-map (kbd "C-c C-q")
              #'concept-minibuffer-query-helper)
  (define-key vertico-map (kbd "C-c C-a")
              #'concept-vertico-insert-current-candidates))

(defun concept-insert-elisp-call-name-at-point (function)
  "Insert the name of a FUNCTION at point."
  ;; TODO: Remove calls that end with - from the candidates
  (interactive
   (list
    (let ((help-enable-completion-autoload nil))
      (completing-read
       "Call: "
       #'help--symbol-completion-table
       (lambda (x)
         (and (fboundp x)
              ;; (not (autoloadp (symbol-function x)))
              (not (commandp (symbol-function x)))
              (not (string-match-p "-\\'" (symbol-name x)))))
       t))))
  (insert function "-calls"))

(defun concept-insert-emacs-face-name-at-point (face)
  "Insert the name of a FACE at point."
  (interactive
   (list
    (completing-read
     "Face: "
     (mapcar #'symbol-name (face-list))
     #'facep
     t)))
  (insert face "-faces"))

(defun concept-insert-emacs-command-name-at-point (function)
  "Insert the name of a FUNCTION at point."
  (interactive
   (list
    (completing-read
     "Command: "
     #'help--symbol-completion-table
     (lambda (x) (and (fboundp x) (commandp (symbol-function x))))
     t)))
  (insert function "-commands"))

(defun concept-insert-environment-variable-name-at-point ()
  "Insert the name of one of the existing environment variables at point."
  (interactive)
  (insert (call-interactively #'getenv) "-environment-variables"))

(defun concept--list-path-executables ()
  "Return unique executable names found in `exec-path'."
  (let ((seen (make-hash-table :test 'equal))
        names)
    (dolist (dir exec-path)
      (dolist (file (directory-files (or dir default-directory) nil))
        (let ((path (expand-file-name file (or dir default-directory))))
          (when (and (not (member file '("." "..")))
                     (file-executable-p path)
                     (not (gethash file seen)))
            (puthash file t seen)
            (push file names)))))
    (sort names #'string<)))

(defun concept--whatis-executable (executable)
  (with-temp-buffer
    (call-process "whatis" nil t nil executable)
    (goto-char (point-min))
    (when (re-search-forward " - " nil t)
      (string-trim
       (buffer-substring-no-properties (point) (line-end-position))))))

(defun concept--shell-command-annotate (executable)
  (when-let* ((description (concept--whatis-executable executable)))
    (concat
     (propertize " " 'display '(space :align-to 32))
     (propertize description 'face 'shadow))))

(defun concept--shell-command-completion-table
    (candidates string predicate action)
  (if (eq action 'metadata)
      '(metadata (category . shell-executable))
    (complete-with-action action candidates string predicate)))

(with-eval-after-load 'marginalia
  (add-to-list 'marginalia-annotators
               '(shell-executable concept--shell-command-annotate none)))

(defun concept-insert-shell-command-name-at-point (executable)
  "Insert the name of one of the existing shell commands at point."
  (interactive
   (let ((candidates (concept--list-path-executables)))
     (list
      (completing-read
       "Shell Command: "
       (apply-partially
        #'concept--shell-command-completion-table candidates)
       nil t))))
  (insert executable "-shell-commands"))

(defun concept-insert-emacs-variable-name-at-point (variable)
  "Insert the name of a VARIABLE at point."
  (interactive
   (list
    (completing-read
     "Variable: "
     #'help--symbol-completion-table
     #'boundp
     t)))
  (insert variable "-variables"))

(defun concept-change-dwim ()
  "Change the thing at point."
  (interactive)
  (concept-change-attribute-or-relationship)
  (concept-change-concept-or-resource)
  (concept-change-exposition))

(defun concept-goto-current-focus ()
  "Navigate back to the current focus line."
  (interactive)
  (unless (concept-on-focus-line)
    (ignore-errors
      (outline-up-heading 1)))
  (end-of-line))

(defun concept-goto-next-blank-line ()
  "Search for the next blank line."
  (re-search-forward "^[[:blank:]]*$" nil t))

(defun concept-goto-last-blank-line ()
  "Search for the next blank line."
  (beginning-of-line)
  (re-search-backward "^[[:blank:]]*$" nil t))

(defun concept-goto-next-focus ()
  "Navigate back to the next focus line."
  (interactive)
  (concept-goto-current-focus)
  (condition-case err
      (outline-forward-same-level 1)
    (error (concept-goto-next-blank-line)))
  (end-of-line))

(defun concept-goto-previous-focus ()
  "Navigate back to the next focus line."
  (interactive)
  (concept-goto-current-focus)
  (condition-case err
      (outline-backward-same-level 1)
    (error (concept-goto-next-blank-line)))
  (end-of-line))

(defun concept-goto-current-resource ()
  "Navigate back to the current resource line."
  (interactive)
  (when (concept-in-resource-block)
    (unless (concept-on-resource-line)
      (ignore-errors
        (outline-up-heading 0)))
    (end-of-line)))

(defun concept-goto-next-concept ()
  "Navigate forward until the next concept"
  (interactive)
  (let ((pattern "^[~|]")
        (line-move-visual nil))
    (if (concept-map-has-more-data-concepts)
        (progn
          (forward-line)
          (beginning-of-line)
          (while (not (concept-on-concept-line))
            (re-search-forward pattern nil t))
          (end-of-line))
      (goto-char (point-max)))))

(defun concept-goto-next-data-concept ()
  "Navigate forward until the next concept"
  (interactive)
  (let ((pattern "^|")
        (line-move-visual nil))
    (forward-line)
    (beginning-of-line)
    (while (not (and (concept-on-concept-line)
                     (concept-on-data-line)))
      (re-search-forward pattern nil t))
    (end-of-line)))

(defun concept-goto-last-concept ()
  "Navigate backwards until the last concept"
  (interactive)
  (let ((pattern "^[~|]")
        (line-move-visual nil))
    (forward-line -1)
    (end-of-line)
    (while (not (concept-on-concept-line))
      (re-search-backward pattern nil t))
    (end-of-line)))

(defun concept-goto-next-relationship ()
  "Navigate forward until the next relationship."
  (interactive)
  (let ((line-move-visual nil))
    (if (re-search-forward concept-next-relationship-group-line-regexp nil t)
        (progn (beginning-of-line) (backward-char))
      (goto-char (point-max)))))

(defun concept-narrow-to-concept-block ()
  (interactive)
  (save-excursion
    (ignore-errors
      (outline-up-heading 1))
    (let ((start (point)))
      (outline-end-of-subtree)
      (narrow-to-region start (point)))))

(defun concept-narrow-to-resource-block ()
  (interactive)
  (when (concept-in-resource-block)
    (save-excursion
      (end-of-line)
      (outline-previous-heading)
      (let ((start (point)))
        (outline-end-of-subtree)
        (narrow-to-region start (point))))))

(defun concept-goto-last-relationship ()
  "Navigate backward until the last relationship"
  (interactive)
  (let ((pattern concept-next-relationship-group-line-regexp)
        (line-move-visual nil))
    (forward-line -1)
    (beginning-of-line)
    (while (and (not (bobp))
                (not (concept-on-relationship-line)))
      (forward-line -1))
    (end-of-line)))

(defun concept-goto-next-resource ()
  "Navigate forward until the next resource line"
  (interactive)
  (end-of-line)
  (or (re-search-forward concept-resource-line-regexp nil t)
      (goto-char (point-max)))
  (end-of-line))

(defun concept-goto-previous-resource ()
  "Navigate forward until the next resource line"
  (interactive)
  (beginning-of-line)
  (or (re-search-backward concept-resource-line-regexp nil t)
      (goto-char (point-min)))
  (end-of-line))

(defun concept-goto-next-resource-line-with-any-of (parts)
  (let ((re (concat "^@ +" (concept--form-partial-match parts))))
    (end-of-line)
    (or
     (prog1
       (re-search-forward re nil t)
       (forward-line -1)
       (end-of-line))
     (goto-char (point-max)))))

(defun concept-goto-next-concept-block ()
  "Navigate forward until the next concept focus line"
  (interactive)
  (when (not (concept-on-focus-line))
    (ignore-errors
      (outline-up-heading 1)))
  (when (concept-map-has-more-concept-blocks)
    (outline-forward-same-level 1)))

(defun concept-goto-next-concept-block-or-stay ()
  "Navigate forward until the next concept focus line as long as you aren't on one."
  (interactive)
  (when (not (concept-on-focus-line))
    (concept-goto-next-concept-block)))

(defun concept-goto-previous-concept-block-or-stay ()
  "Navigate forward until the next concept focus line as long as you aren't on one."
  (interactive)
  (when (not (concept-on-focus-line))
    (concept-goto-previous-concept-block)))

(defun concept-goto-last-resource-or-stay ()
  "Navigate backward to last resource line as long as you aren't on one."
  (interactive)
  (when (not (concept-on-resource-line))
    (concept-goto-last-resource)))

(defun concept-goto-next-attribute ()
  "Navigate forward until the next resource line"
  (interactive)
  (if (not (concept-map-has-more-attributes))
      (goto-char (point-max))
    (let ((pt (point)))
      (forward-line)
      (beginning-of-line)
      (catch 'done
        (while (not (concept-on-attribute-line))
          (when (concept-on-last-line-p)
            (goto-char pt)
            (message "No more attributes in visible buffer!")
            (throw 'done nil))
          (forward-line))
        (end-of-line)
        t))))

(defun concept-goto-next-exposition (&optional bound)
  "Navigate forward until the next resource line, before BOUND."
  (interactive)
  (end-of-line)
  (let ((next (concept-map-has-more-exposition-lines bound)))
    (if next
        (progn
          (goto-char next)
          (end-of-line)
          (backward-char))
      (goto-char (point-max)))))

(defun concept-goto-next-thing (arg)
  "Navigate forward until the next thing like the current thing."
  (interactive "P")
  (cond (arg
         (if (eq (prefix-numeric-value arg) 4)
             (concept-goto-next-blank-data-line)
           (concept-goto-next-blank-line)))
        ((concept-on-resource-line)
         (concept-goto-next-resource))
        ((concept-on-concept-line)
         (concept-goto-next-concept))
        ((concept-on-relationship-line)
         (concept-goto-next-relationship))
        ((concept-on-attribute-line)
         (concept-goto-next-attribute))
        ((concept-on-exposition-line)
         (concept-goto-next-exposition))))

(defun concept-on-data-concept-line ()
  "Test if the current line is a data concept line."
  (and (concept-on-concept-line)
       (concept-on-data-line)))

(defun concept-goto-last-resource ()
  "Navigate backward until the last resource line"
  (interactive)
  (let ((line-move-visual nil))
    (forward-line -1)
    (end-of-line)
    (while (not (concept-on-resource-line))
      (forward-line -1))
    (end-of-line)))

(defun concept--exchange-concept (direction &optional times)
  "Toggle the lines a la C-x C-t.

When on a concept line that is not the focus, exchange the concept line
with either the next line or the previous line as long as those are also
concepts."
  (when (null times)
    (setq times 1))
  (let ((line-move-visual nil))
    (when (concept-on-concept-line)
      (when (< times 0)
        (user-error "TIMES must be positive."))
      (dotimes (i times)
        (when (save-excursion
                (if (equal direction "up")
                    (forward-line -1)
                  (forward-line))
                (and (concept-on-data-line)
                     (concept-on-concept-line)))
          (if (equal direction "up")
              (progn
                (transpose-lines 1)
                (forward-line -2))
            (progn
              (forward-line)
              (transpose-lines 1)
              (forward-line -1))))
        (end-of-line)))))

(defun concept-exchange-concept-up (&optional times)
  "Exchange concept with the previous one."
  (interactive)
  (concept--exchange-concept "up" times))

(defun concept-exchange-concept-down (&optional times)
  "Exchange concept with the next one."
  (interactive)
  (concept--exchange-concept "down" times))

(defun concept--exchange-exposition (direction &optional times)
  "Toggle the lines a la C-x C-t.

When on an exposition line, exchange it with either the next or previous
adjacent exposition line."
  (when (concept-on-exposition-line)
    (when (null times)
      (setq times 1))
    (when (< times 0)
      (user-error "TIMES must be positive."))
    (dotimes (_ times)
      (let ((line-move-visual nil))
        (when (concept-on-exposition-line)
          (when (save-excursion
                  (if (equal direction "up")
                      (forward-line -1)
                    (forward-line))
                  (concept-on-exposition-line))
            (if (equal direction "up")
                (progn
                  (transpose-lines 1)
                  (forward-line -2))
              (progn
                (forward-line)
                (transpose-lines 1)
                (forward-line -1)))
            (end-of-line)
            (backward-char)))))))

(defun concept-exchange-exposition-up (&optional times)
  "Exchange exposition with the previous one."
  (interactive)
  (concept--exchange-exposition "up" times))

(defun concept-exchange-exposition-down (&optional times)
  "Exchange exposition with the next one."
  (interactive)
  (concept--exchange-exposition "down" times))

(defun concept-goto-next-attribute-boundary ()
  "Move to the next keyword, concept header, or block marker."
  (interactive)
  (when (concept-in-temporary-block)
    (concept-goto-last-line-in-temporary-block))
  (end-of-line)
  (when (re-search-forward
       (concat concept-attribute-group-line-regexp
               "\\|"
               concept-subject-line-regexp
               "\\|"
               concept-temporary-line-regexp
               "\\|"
               concept-resource-line-regexp
               "\\|"
               "^[ \t]*$")
       nil t)
    (beginning-of-line)
    (point)))

(defun concept-goto-next-relationship-boundary ()
  "Move to the next relationship boundary.
This could be another relationship group, a new idea which starts with a
focus concept creating a new relationship block, a temporary block, or a
new resource block."
  (interactive)
  (end-of-line)
  (when (concept-in-temporary-block)
    (concept-goto-last-line-in-temporary-block))
  (when (re-search-forward
         (concat concept-temporary-line-regexp
                 "\\|"
                 concept-subject-line-regexp
                 "\\|"
                 concept-relationship-group-line-regexp
                 "\\|"
                 concept-resource-line-regexp
                 "\\|"
                 "^[ \t]*$")
         nil t)
    (beginning-of-line)
    (point)))

(defun concept-goto-previous-attribute-boundary ()
  "Move to the next keyword, concept header, or block marker."
  (interactive)
  (beginning-of-line)
  (when (re-search-backward
         (concat concept-attribute-group-line-regexp
                 "\\|"
                 concept-subject-line-regexp
                 "\\|"
                 concept-temporary-line-regexp
                 "\\|"
                 concept-resource-line-regexp
                 "\\|"
                 "^[ \t]*$")
         nil t)
    (when (concept-in-temporary-block)
      (concept-goto-first-line-in-temporary-block))
    (beginning-of-line)
    (point)))

(defun concept-goto-previous-relationship-boundary ()
  "Move to the previous relationship, concept header, or resource block marker."
  (interactive)
  (beginning-of-line)
  (when (re-search-backward
         (concat concept-temporary-line-regexp
                 "\\|"
                 concept-relationship-group-line-regexp
                 "\\|"
                 concept-subject-line-regexp
                 "\\|"
                 concept-resource-line-regexp
                 "\\|"
                 "^[ \t]*$")
         nil t)
    (when (concept-in-temporary-block)
      (concept-goto-first-line-in-temporary-block))
    (beginning-of-line)
    (point)))

(defun concept-move-attribute-down (&optional times)
  "Move the keyword and its data below the next keyword and its data."
  (interactive)
  (when (null times)
    (setq times 1))
  (when (< times 0)
    (user-error "TIMES must be positive."))
  (dotimes (_ times)
    (let (current-start
          current-end
          current-keyword
          next-start
          next-end
          current-text
          next-text)
      (save-excursion
        (beginning-of-line)
        (unless (looking-at concept-attribute-group-line-regexp)
          (user-error "Point is not on a keyword line"))
        (setq current-keyword (concept-get-attribute))
        (setq current-start (point))
        (forward-line 1)
        (setq current-end (concept-goto-next-attribute-boundary))
        (unless current-end
          (user-error "Current keyword has no following keyword"))
        (goto-char current-end)
        (unless (looking-at concept-attribute-group-line-regexp)
          (user-error "No following keyword in this block"))
        (setq next-start (point))
        (forward-line 1)
        (setq next-end (concept-goto-next-attribute-boundary))
        (unless next-end
          (setq next-end (point-max)))
        (setq current-text
              (buffer-substring-no-properties current-start current-end)
              next-text
              (buffer-substring-no-properties next-start next-end)))
      (atomic-change-group
        (goto-char current-start)
        (delete-region current-start next-end)
        (insert next-text current-text))
      (goto-char current-start)
      (re-search-forward (concat current-keyword ":")))))

(defun concept-move-attribute-up (&optional times)
  "Move the keyword and its data above the previous keyword and its data."
  (interactive)
  (when (null times)
    (setq times 1))
  (when (< times 0)
    (user-error "TIMES must be positive."))
  (dotimes (_ times)
    (let (current-start
          current-end
          current-keyword
          previous-start
          current-text
          previous-text)
      (save-excursion
        (beginning-of-line)
        (unless (looking-at concept-attribute-group-line-regexp)
          (user-error "Point is not on a resource keyword line"))
        (setq current-keyword (concept-get-attribute))
        (setq current-start (point))
        (setq previous-start
              (concept-goto-previous-attribute-boundary))
        (unless previous-start
          (user-error "Current keyword has no preceding keyword"))
        (unless (looking-at concept-attribute-group-line-regexp)
          (user-error "No preceding keyword in this block"))
        (goto-char current-start)
        (forward-line 1)
        (setq current-end
              (or (concept-goto-next-attribute-boundary)
                  (point-max)))
        (setq previous-text
              (buffer-substring-no-properties
               previous-start current-start)
              current-text
              (buffer-substring-no-properties
               current-start current-end)))
      (atomic-change-group
        (goto-char previous-start)
        (delete-region previous-start current-end)
        (insert current-text previous-text))
      (re-search-backward (concat current-keyword ":"))
      (end-of-line))))

(defun concept-move-relationship-group-up (&optional times)
  "Move the relationship-group and its data above the previous relationship-group and its data."
  (interactive)
  (when (null times)
    (setq times 1))
  (when (< times 0)
    (user-error "TIMES must be positive."))
  (dotimes (i times)
    (let (current-start
          current-end
          current-relationship-group
          previous-start
          current-text
          previous-text)
      (save-excursion
        (beginning-of-line)
        (unless (looking-at concept-relationship-group-line-regexp)
          (user-error "Point is not on a resource relationship-group line"))
        (setq current-relationship-group (concept-get-relationship))
        (setq current-start (point))
        (setq previous-start
              (concept-goto-previous-relationship-boundary))
        (unless previous-start
          (user-error "Current relationship-group has no preceding relationship-group"))
        (unless (looking-at concept-relationship-group-line-regexp)
          (user-error "No preceding relationship-group in this block"))
        (goto-char current-start)
        (forward-line 1)
        (setq current-end
              (or (concept-goto-next-relationship-boundary)
                  (point-max)))
        (setq previous-text
              (buffer-substring-no-properties
               previous-start current-start)
              current-text
              (buffer-substring-no-properties
               current-start current-end)))
      (atomic-change-group
        (goto-char previous-start)
        (delete-region previous-start current-end)
        (insert current-text previous-text))
      (re-search-backward (concat ":" current-relationship-group))
      (end-of-line))))

(defun concept-move-relationship-group-down (&optional times)
  "Move the relationship-group and its data below the next relationship-group and its data."
  (interactive)
  (when (null times)
    (setq times 1))
  (when (< times 0)
    (user-error "TIMES must be positive."))
  (dotimes (i times)
    (let (current-start
          current-end
          current-relationship-group
          next-start
          next-end
          current-text
          next-text)
      (save-excursion
        (beginning-of-line)
        (unless (looking-at concept-relationship-group-line-regexp)
          (user-error "Point is not on a relationship-group line"))
        (setq current-relationship-group (concept-get-relationship))
        (setq current-start (point))
        (forward-line 1)
        (setq current-end (concept-goto-next-relationship-boundary))
        (unless current-end
          (user-error "Current relationship-group has no following relationship-group"))
        (goto-char current-end)
        (unless (looking-at concept-relationship-group-line-regexp)
          (user-error "No following relationship-group in this block"))
        (setq next-start (point))
        (forward-line 1)
        (setq next-end (concept-goto-next-relationship-boundary))
        (unless next-end
          (setq next-end (point-max)))
        (setq current-text
              (buffer-substring-no-properties current-start current-end)
              next-text
              (buffer-substring-no-properties next-start next-end)))
      (atomic-change-group
        (goto-char current-start)
        (delete-region current-start next-end)
        (insert next-text current-text))
      (goto-char current-start)
      (re-search-forward (concat ":" current-relationship-group)))))

(defun concept-exchange-down-dwim ()
  "Exchange the current thing with the following thing."
  (interactive)
  (when (and (concept-on-data-line)
             (concept-on-concept-line))
    (concept-exchange-concept-down))
  (when (concept-on-attribute-line)
    (concept-move-attribute-down))
  (when (concept-on-exposition-line)
    (concept-exchange-exposition-down))
  (when (concept-on-relationship-line)
    (concept-move-relationship-group-down))
  (when (concept-on-resource-line)
    (outline-move-subtree-down 1))
  (when (concept-on-focus-line)
    (outline-move-subtree-down 1)))

(defun concept-exchange-up-dwim ()
  "Exchange the current thing with the following thing."
  (interactive)
  (when (and (concept-on-data-line)
             (concept-on-concept-line))
    (concept-exchange-concept-up))
  (when (concept-on-attribute-line)
    (concept-move-attribute-up))
  (when (concept-on-exposition-line)
    (concept-exchange-exposition-up))
  (when (concept-on-relationship-line)
    (concept-move-relationship-group-up))
  (when (concept-on-resource-line)
    (outline-move-subtree-up 1))
  (when (concept-on-focus-line)
    (outline-move-subtree-up 1)))

(defun concept-goto-last-exposition ()
  "Navigate backward until the last exposition line"
  (interactive)
  (let ((line-move-visual nil))
    (beginning-of-line)
    (forward-line -1)
    (while (not (concept-on-exposition-line))
      (forward-line -1))
    (end-of-line)))

(defun concept-goto-last-attribute ()
  "Navigate backward until the last exposition line"
  (interactive)
  (let ((line-move-visual nil))
    (forward-line -1)
    (beginning-of-line)
    (while (not (concept-on-attribute-line))
      (forward-line -1))
    (end-of-line)))

(defun concept-go-one-group-up ()
  "Navigate backwards to the last group."
  (interactive)
  (cond ((or (concept-on-resource-line)
             (concept-on-focus-line)
             (and (concept-on-attribute-line)
                  (save-excursion
                    (forward-line -1)
                    (concept-on-resource-line)))
             (and (concept-on-relationship-line)
                  (save-excursion
                    (forward-line -1)
                    (concept-on-focus-line))))
         (outline-previous-visible-heading 1)
         (end-of-line))
        ((or (concept-on-data-concept-line)
             (concept-on-relationship-line))
         (concept-goto-last-relationship))
        ((or (concept-on-attribute-line)
             (concept-on-exposition-line))
         (concept-goto-last-attribute))))

(defun concept-current-delimiter ()
  "Detect the current delimiter.
There are two cases to consider:

1. well-formed exposition lines
2. malformed exposition lines

In both cases this procedure can detect the delimiter in useful situations."
  (when (or (concept-on-exposition-line)
            (and (concept-in-resource-block)
                 (not (concept-on-attribute-line))
                 (not (concept-on-resource-line))))
    (save-excursion
      (beginning-of-line)
      (re-search-forward "[^| ]")
      (backward-char)
      (let ((pt (point)))
        (buffer-substring-no-properties pt (1+ pt))))))

(defun concept-closing-delimiter (&optional opening)
  "Return the closing delimiter for this exposition line.
See also `concept-current-delimiter'."
  (when (or opening (concept-on-exposition-line))
    (let ((delimiter (or opening (concept-current-delimiter))))
      (pcase delimiter
        ("{" "}")
        ("[" "]")
        ("‘" "’")))))

(defun concept-inside-delimiters-p ()
  "On exposition lines, test whether the cursor is inside of the delimiters."
  (save-excursion
    (and (concept-on-exposition-line)
         (let ((delim (concept-current-delimiter))
               (pt (point)))
           (cond ((equal delim "{")
                  (and (search-backward "{" (line-beginning-position) t)
                       (not (search-forward "}" pt t))))
                 ((equal delim "[")
                  (and (search-backward "[" (line-beginning-position) t)
                       (not (search-forward "]" pt t))))
                 ((equal delim "‘")
                  (and (search-backward "‘" (line-beginning-position) t)
                       (not (search-forward  "’" pt t)))))))))

(defun concept-show-followable-region-on-line ()
  "Return the region between the current line's delimiters, or nil."
  (save-excursion
    (beginning-of-line)
    (when (concept-on-followable-exposition-line)
      (let ((opening (concept-current-delimiter)))
        (when (and opening
                   (search-forward opening (line-end-position) t))
          ;; Point is now just after the opening delimiter.
          (let ((beg (point))
                (closing (concept-closing-delimiter)))
            (when (and closing
                       (search-forward closing (line-end-position) t))
              ;; Point is just after the closing delimiter.
              ;; Move to the position immediately before it.
              (backward-char)
              (cons beg (point)))))))))

(defvar-local concept-show-followable-overlays nil)

(defvar concept-show-followable-keywords
  '(("file" . link)
    ("url"  . link)
    ("search" . box)
    ("info" . link)
    ("man"  . link)
    ("emacs-symbol" . link)
    ("elisp-call" . box)
    ("shell-command" . box)))

(defun concept-delete-followable-overlays ()
  (mapc #'delete-overlay concept-show-followable-overlays)
  (setq concept-show-followable-overlays nil))

(defun concept-on-followable-exposition-line ()
  "Return non-nil when the current exposition line is followable."
  (when (concept-on-exposition-line)
    (and (member (concept-current-attribute)
                 (mapcar #'car concept-show-followable-keywords))
         t)))

(defface concept-region-box
  '((t (:inherit default :box t :line-width 1)))
  "Face for boxing a concept region.")

(defun concept-box-region (beg end)
  "Draw a box around the region from BEG to END."
  (interactive "r")
  (unless (< beg end)
    (user-error "Select a non-empty region"))
  (let ((overlay (make-overlay beg end)))
    (overlay-put overlay 'face 'concept-region-box)
    (overlay-put overlay 'evaporate t)
    overlay))

(defun concept-show-followable-refresh-overlays ()
  "Underline followable delimited regions visible in the selected window."
  (interactive)
  (let* ((window (selected-window))
         (buffer (window-buffer window))
         (beg    (window-start window))
         (end    (window-end window t)))
    (with-current-buffer buffer
      (concept-delete-followable-overlays)
      (save-excursion
        (goto-char beg)
        (when (not (concept-on-exposition-line))
          (concept-goto-next-exposition end))
        (when (< (point) end)
          (beginning-of-line)
          (while (< (point) end)
            (when-let* ((bounds (concept-show-followable-region-on-line)))
              (let* ((overlay (make-overlay (car bounds) (cdr bounds)))
                     (keyword (concept-current-attribute))
                     (face    (cdr (assoc keyword concept-show-followable-keywords))))
                (when face
                  (pcase face
                    ('link
                     (overlay-put overlay 'face '(:underline t))
                     (overlay-put overlay 'mouse-face 'highlight))
                    ('box
                     (overlay-put overlay 'face 'concept-region-box)
                     (overlay-put overlay 'mouse-face 'highlight)))
                  (overlay-put overlay 'evaporate t)
                  (push overlay concept-show-followable-overlays))))
            (concept-goto-next-exposition end)))))))

(defvar-local concept-show-followable-last-visible-range nil)

(defvar-local concept-show-followable-refresh-in-progress nil)

(defun concept-show-followable-refresh-overlays-if-needed (&rest _args)
  (unless concept-show-followable-refresh-in-progress
    (let ((concept-show-followable-refresh-in-progress t))
      (concept-show-followable-refresh-overlays))))

(define-minor-mode concept-show-followable-mode
  "Add overlays which make followable exposition lines more obvious."
  :lighter " CSHOW"
  (if concept-show-followable-mode
      (progn
        (add-hook 'post-command-hook
                  #'concept-show-followable-refresh-overlays-if-needed
                  nil
                  t)
        (add-hook 'window-scroll-functions
                  #'concept-show-followable-refresh-overlays-if-needed
                  nil
                  t))
    (remove-hook
     'post-command-hook
     #'concept-show-followable-refresh-overlays-if-needed
     t)
    (remove-hook
     'window-scroll-functions
     #'concept-show-followable-refresh-overlays-if-needed
     t)))

(add-hook 'concept-mode-hook
          #'concept-show-followable-mode)

(defun concept-go-one-group-down ()
  "Navigate forwards to the next group."
  (interactive)
  (cond ((concept-on-focus-line)
         (concept-goto-next-relationship))
        ((concept-on-resource-line)
         (concept-goto-next-attribute))
        ((concept-on-relationship-line)
         (concept-goto-next-data-concept))
        ((concept-on-data-concept-line)
         (concept-goto-next-relationship-boundary)
         (end-of-line))
        ((concept-on-attribute-line)
         (concept-goto-next-exposition)
         (beginning-of-line)
         (re-search-forward (concept-current-delimiter) (line-end-position) t))
        ((concept-on-exposition-line)
         (concept-goto-next-attribute-boundary)
         (end-of-line))))

(defun concept-goto-last-thing (arg)
  "Navigate backward until the previous thing like the current thing."
  (interactive "P")
  (cond (arg
         (if (eq (prefix-numeric-value arg) 4)
             (concept-goto-last-blank-data-line)
           (concept-goto-last-blank-line)))
         ((concept-on-resource-line)
         (concept-goto-last-resource))
        ((concept-on-concept-line)
         (concept-goto-last-concept))
        ((concept-on-relationship-line)
         (concept-goto-last-relationship))
        ((concept-on-attribute-line)
         (concept-goto-last-attribute))
        ((concept-on-exposition-line)
         (concept-goto-last-exposition))))

(defun concept-map-has-more-blank-lines (&optional direction)
  (when (null direction)
    (setq direction 1))
  (setq direction (sign direction))
  (if (eq 1 direction)
      (save-excursion
        (end-of-line)
        (re-search-forward "^[|~@] *$" nil t))
    (save-excursion
      (beginning-of-line)
      (re-search-backward "^[|~@] *$" nil t))))

(defun concept-goto-next-blank-data-line ()
  (interactive)
  (when (concept-map-has-more-blank-lines)
    (re-search-forward "^[|~@] *$")
    (move-to-column 2)))

(defun concept-goto-last-blank-data-line ()
  (interactive)
  (when (concept-map-has-more-blank-lines -1)
    (beginning-of-line)
    (re-search-backward "^[|~@] *$")
    (move-to-column 2)))

(defun concept-relationship-count ()
  "Count the number of relationships inside of a relationship block.
This starts at the focus line and increments every time a data line is found.
"
  (interactive)
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (let ((n 0))
        (while (and (concept-in-relationship-block)
                    (not (concept-on-focus-line)))
          (when (and (concept-on-data-line)
                     (not (concept-on-relationship-line)))
            (setq n (1+ n)))
          (forward-line))
        n))))

(defun concept-relationship-group-count ()
  "Count the number of relationship groups inside of a relationship block.
This starts at the focus line and increments every time a new
relationship line is found."
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (let ((n 0))
        (while (and (concept-in-relationship-block)
                    (not (concept-on-focus-line)))
          (when (concept-on-relationship-line)
            (setq n (1+ n)))
          (forward-line))
        n))))

(defun concept-relationship-group-concept-count ()
  "Count the number of data concepts."
  (when (and (concept-in-relationship-block)
             (not (concept-on-focus-line)))
    (save-excursion
      (when (concept-on-data-concept-line)
        (concept-goto-last-relationship))
      (let ((pt0 (point)))
        (concept-goto-next-relationship-boundary)
        (let ((pt1 (point)))
          (- (line-number-at-pos pt1)
             (line-number-at-pos pt0)
             1))))))

(defun concept-relationship-group-max-concept-count ()
  "Return the largest data-concept count among groups in this block.
Return 0 if the block has no relationship groups.  Point should
initially be at the block position used by the other size functions."
  (save-excursion
    (concept-goto-current-focus)
    (let ((remaining (concept-relationship-group-count))
          counts)
      (while (< 0 remaining)
        (concept-goto-next-relationship)
        ;; That helper finishes immediately before the group line.
        (push (concept-relationship-group-concept-count) counts)
        ;; Ensure the next search advances beyond the current group.
        (end-of-line)
        (setq remaining (1- remaining)))
      (if counts
          (apply #'max counts)
        0))))

(defvar concept-largest-to-smallest-size-menu
  '(("Relationship" "Total"   concept-relationship-count)
    ("Relationship" "Groups"  concept-relationship-group-count)
    ("Relationship" "Maximum" concept-relationship-group-max-concept-count)
    ("Resource"     "Blocks"  concept-resource-block-count))
  "Menu paths ending in functions that measure the block at point.")

(defvar-local concept--lts-size-function nil
  "Size function last selected in this buffer.")

(defvar-local concept-largest-to-smallest-ring nil
  "Block markers most recently presented by Consult.
Despite the historical name, this is a list, not an actual ring.")

(defun concept--lts-read-size-function ()
  "Select and return a counting function through the size menu."
  (let ((path nil))
    (catch 'done
      (while t
        (let* ((matching
                (seq-filter
                 (lambda (entry)
                   (equal path (seq-take entry (length path))))
                 concept-largest-to-smallest-size-menu))
               (choices
                (delete-dups
                 (mapcar
                  (lambda (entry)
                    (nth (length path) entry))
                  matching))))
          (let* ((choice
                  (completing-read
                   (if path
                       (format "%s: " (car (last path)))
                     "Measure size by: ")
                   choices nil t))
                 (new-path (append path (list choice)))
                 (entry
                  (seq-find
                   (lambda (entry)
                     (equal new-path (butlast entry)))
                   matching)))
            (if entry
                (throw 'done (car (last entry)))
              (setq path new-path))))))))

(defun concept--lts-make-ring (size-function)
  "Return (MARKER . SIZE) entries ordered by SIZE-FUNCTION.
The largest blocks come first.  Blocks with equal sizes retain their
original buffer order."
  (let (blocks
        seen
        (order 0))
    (save-excursion
      (concept--goto-first-heading)
      (while (and (not (eobp))
                  (not (memq (point) seen)))
        (push (point) seen)
        (push (list (point-marker)
                    (funcall size-function)
                    order)
              blocks)
        (setq order (1+ order))
        (concept-goto-next-focus)))
    (mapcar
     (lambda (entry)
       (cons (nth 0 entry) (nth 1 entry)))
     (sort blocks
           (lambda (a b)
             (or (> (nth 1 a) (nth 1 b))
                 (and (= (nth 1 a) (nth 1 b))
                      (< (nth 2 a) (nth 2 b)))))))))

(defun concept--lts-visible-candidate-width (candidate)
  "Return CANDIDATE's width, excluding invisible Consult suffixes."
  (let ((position 0)
        (end (length candidate))
        (width 0))
    (while (< position end)
      (let ((next
             (or (next-single-property-change
                  position 'invisible candidate)
                 end)))
        (unless (get-text-property position 'invisible candidate)
          (setq width
                (+ width (string-width candidate position next))))
        (setq position next)))
    width))

(defun concept-goto-block-from-largest-to-smallest (arg)
  "Jump to a relationship block, with candidates ordered by size.
With prefix ARG, select and remember the size measurement.  Without
ARG, reuse the measurement previously selected in this buffer."
  (interactive "P")
  (when arg
    (setq concept--lts-size-function
          (concept--lts-read-size-function)))
  (unless concept--lts-size-function
    (user-error "No size function selected; use C-u to select one"))
  (let ((entries
         (concept--lts-make-ring concept--lts-size-function)))
    (unless entries
      (user-error "No relationship blocks found"))
    (setq concept-largest-to-smallest-ring
          (mapcar #'car entries))
    (if (not (require 'consult nil t))
        (message "%s" concept--consult-uninstalled-message)
      (let* ((mark-ring nil)
             (global-mark-ring nil)
             (raw-candidates
              (consult--mark-candidates
               concept-largest-to-smallest-ring))
             (candidates
              (seq-mapn
               (lambda (candidate entry)
                 (put-text-property
                  0 (length candidate)
                  'concept--lts-size (cdr entry)
                  candidate)
                 candidate)
               raw-candidates
               entries))
             ;; Ignore invisible text when choosing the annotation column.
             (annotation-column
              (+ 2
                 (apply
                  #'max 0
                  (mapcar #'concept--lts-visible-candidate-width
                          raw-candidates))))
             (annotation-width
              (apply
               #'max
               (mapcar
                (lambda (entry)
                  (length (number-to-string (cdr entry))))
                entries)))
             ;; For width 4, this produces "%4d".
             (number-pad (format "%%%dd" annotation-width)))
        (consult--read
         candidates
         :prompt "Go to block: "
         :category 'consult-location
         :sort nil
         :require-match t
         :lookup #'consult--lookup-location
         :history '(:input consult--line-history)
         :add-history (thing-at-point 'symbol)
         :annotate
         (lambda (candidate)
           (let ((size
                  (get-text-property
                   0 'concept--lts-size candidate)))
             (when size
               (concat
                ;; Align using the actual display engine rather than
                ;; appending spaces to the completion candidate itself.
                (propertize
                 " "
                 'display `(space :align-to ,annotation-column))
                (propertize
                 (format number-pad size)
                 'face 'shadow)))))
         :state (consult--jump-state))))))

(defun concept-in-last-relationship-in-block-p ()
  "Test if the curent relationship is the last relationship in the block."
  (when (and (concept-in-relationship-block)
             (concept-on-data-line))
    (save-excursion
      (concept-goto-next-relationship-boundary)
      (or (concept-on-resource-line)
          (concept-on-focus-line)))))

(defun concept-in-last-attribute-in-block-p ()
  "Test if the curent attribute is the last attribute in the block."
  (when (and (concept-in-resource-block)
             (concept-on-data-line))
    (save-excursion
      (concept-goto-next-attribute-boundary)
      (or (concept-on-resource-line)
          (concept-on-focus-line)))))

(defun concept-goto-first-relationship-group-in-block ()
  "Navigate back to the first relationship group in the current relationship block."
  (concept-goto-current-focus)
  (forward-line)
  (end-of-line))

(defun concept-goto-first-attribute-group-in-block ()
  "Navigate back to the first attribute group in the current resource block."
  (when (concept-in-resource-block)
    (concept-goto-current-resource)
    (forward-line)
    (end-of-line)))

(defun concept-goto-first-resource-block-in-idea ()
  "Navigate back to the first resource block in the current idea."
  (when (< 0 (concept-resource-block-count))
    (concept-goto-current-focus)
    (concept-goto-next-resource)
    (end-of-line)))

(defun concept-on-first-resource-line-in-idea ()
  "Test whether this is the first resource line in the current idea."
  (and (concept-on-resource-line)
       (save-excursion
         (end-of-line)
         (let ((pt0 (point)))
           (concept-goto-current-focus)
           (concept-goto-next-resource)
           (end-of-line)
           (let ((pt1 (point)))
             (eq pt0 pt1))))))

(defun concept-goto-first-exposition-line-in-attribute-group ()
  "Navigate back to the first exposition line in the current attribute group."
  (cond ((concept-on-exposition-line)
         (concept-goto-previous-attribute-boundary)
         (end-of-line)
         (forward-line))
        ((concept-on-attribute-line)
         (end-of-line)
         (forward-line))))

(defun concept-relationship-group-partial-sort (&optional max-iter)
  "Sort the relationship groups in alphabetical order."
  (interactive "P")
  (when (and (concept-in-relationship-block)
             (or (< 1 (concept-relationship-group-count))
                 (end-of-line)))
    (when (null max-iter)
      (setq max-iter concept-map-bubble-sort-maximum-iterations))
    (concept-goto-first-relationship-group-in-block)
    (let ((line (line-number-at-pos (point))))
      (catch 'done
        (let ((i 0)
              (swapped nil))
          (while (< i max-iter)
            (let ((a (concept-current-relationship))
                  (length-a (concept-relationship-group-length))
	          (b (concept-next-relationship))
                  (length-b (concept-next-relationship-group-length)))
              (cond
               ((concept-in-last-relationship-in-block-p)
                (when (null swapped)
                  (throw 'done 'sorted))
                (setq swapped nil)
                (concept-goto-first-relationship-group-in-block))
               ((concept-string-lessp-with-length-tie-break a b length-a length-b)
	        (concept-goto-next-relationship))
               (t
                (setq swapped t)
	        (concept-move-relationship-group-down))))
            (setq i (1+ i)))))
      (concept--goto-line line)
      (end-of-line))))

(defun concept-attribute-group-partial-sort (&optional max-iter)
  "Sort the attribute groups in alphabetical order."
  (interactive "P")
  (when (and (concept-in-resource-block)
             (or (< 1 (concept-resource-keyword-count))
                 (end-of-line)))
    (when (null max-iter)
      (setq max-iter concept-map-bubble-sort-maximum-iterations))
    (concept-goto-first-attribute-group-in-block)
    (let ((line (line-number-at-pos (point))))
      (catch 'done
        (let ((i 0)
              (swapped nil))
          (while (< i max-iter)
            (let ((a (concept-current-attribute))
                  (length-a (concept-attribute-group-length))
	          (b (concept-next-attribute))
                  (length-b (concept-next-attribute-group-length)))
              (cond
               ((concept-in-last-attribute-in-block-p)
                (when (null swapped)
                  (throw 'done 'sorted))
                (setq swapped nil)
                (concept-goto-first-attribute-group-in-block))
               ((concept-string-lessp-with-length-tie-break a b length-a length-b)
	        (concept-goto-next-attribute))
               (t
                (setq swapped t)
	        (concept-move-attribute-down))))
            (setq i (1+ i)))))
      (concept--goto-line line)
      (end-of-line))))

(defun concept-sift-down (root end)
  "Repair the heap rooted at ROOT.
Only indices less than END belong to the heap."
  (let* ((left (+ (* 2 root) 1))
         (right (+ (* 2 root) 2))
         (largest root)
         left-name
         left-length
         right-name
         right-length
         largest-name
         largest-length)
    (concept-goto-nth-idea largest)
    (setq largest-length (concept-idea-length)
          largest-name   (concept-current-concept))
    (when (and (< left end)
               (progn
                 (concept-goto-nth-idea left)
                 (setq left-length (concept-idea-length)
                       left-name   (concept-current-concept))
                 (concept-string-lessp-with-length-tie-break
                  largest-name left-name
                  largest-length left-length)))
      (setq largest left
            largest-name left-name
            largest-length left-length))
    (when (and (< right end)
               (progn
                 (concept-goto-nth-idea right)
                 (setq right-length (concept-idea-length)
                       right-name   (concept-current-concept))
                 (concept-string-lessp-with-length-tie-break
                  largest-name right-name
                  largest-length right-length)))
      (setq largest right
            largest-name right-name
            largest-length right-length))
    (when (/= largest root)
      (concept-exchange-ideas root largest)
      (concept-sift-down largest end))))

(defun concept-idea-fast-sort ()
    "Interactive tool for automatically reordering ideas in a concept map.
Emacs provides `outline-forward-same-level' and
`outline-move-subtree-down' procedures out of the box. These are enough
to implement a naive sorting algorithm for interactively reordering
concepts in lexicographic order."
  (interactive)
  (let* ((n (concept-map-idea-count))
         (buffer-undo-list t)
         (start (/ n 2)))
    (while (> start 0)
      (setq start (1- start))
      (concept-sift-down start n))
    (let ((end n))
      (while (> end 1)
        (setq end (1- end))
        (concept-exchange-ideas 0 end)
        (concept-sift-down 0 end))))
  (concept--goto-first-heading))

(defun concept-alphabetic-sort-dwim (arg)
  "Perform a partial sort of the thing at point."
  (interactive "p")
  (if (or (null arg) (/= 4 arg))
      (let ((concept-map-bubble-sort-maximum-iterations
             (if (null arg)
                 concept-map-bubble-sort-maximum-iterations
               (* 1000 arg))))
        (cond ((concept-on-data-concept-line)
               (concept-data-concept-partial-sort))
              ((concept-on-attribute-line)
               (concept-attribute-group-partial-sort))
              ((concept-on-relationship-line)
               (concept-relationship-group-partial-sort))
              ((concept-on-resource-line)
               (concept-resource-partial-sort))
              ((concept-on-exposition-line)
               (concept-exposition-partial-sort))
              ((concept-on-focus-line)
               (concept-idea-partial-sort))))
    (concept--goto-first-heading)
    (while (not (or (eobp) (concept-on-last-line-p)))
      (when (or (concept-on-first-concept)
                (concept-on-first-relationship-line)
                (concept-on-first-data-concept-line)
                (concept-on-first-resource-line-in-idea)
                (concept-on-first-attribute-line)
                (concept-on-exposition-line))
        (save-excursion
          (concept-alphabetic-sort-dwim nil)))
      (concept-go-one-group-down)
      (when (and (concept-current-line-blank-p)
                 (not (concept-on-last-line-p)))
        (user-error "Landed on a blank line in the middle of sorting the file. Aborting!")))
    (concept--goto-first-heading)))

(defvar concept-canonical-custom-sort-dwim-function nil
  "An custom sort function similar to `concept-alphabetic-sort-dwim'
which provides sorting functionality at least for the levels of sorting
you are interested in.")

(defvar concept-canonical-sort-string
  "AAAAAA"
  "Six capital letter string setting the sorting order.
The different letters mean:

A) for alphabetical sort with length tie break (i.e., `concept-alphabetical-sort-dwim')
B) for alphabetical sort except for a few patterns which when matched come first in specified order
E) for alphabetical sort except for a few patterns which when matched come last in specified order
Z) for reverse alphabetical sort with length tie break (i.e., reversing `concept-alphabetical-sort-dwim')
Y) for reverse alphabetical sort except for a few patterns which come last in a specified order
X) for reverse alphabetical sort except for a few patterns which come first in a specified order
J) for no sort leaving them just so (i.e., doing nothing)
C) for a custom sort corresponding to `concept-canonical-custom-sort-dwim-function'
S) for sorting purely based on string length short to long (TODO)
L) for sorting purely based on string length long to short (TODO)

There are six because there are 3 for the three levels of elements in relationship blocks:

1. focus concepts (subjects)
2. relationship groups
3. data concepts (objects)

Similarly, there are 3 more levels for resource blocks.

4. resource blocks
5. attribute group keywords
6. exposition lines

Note that sticking to just alphabetical can be fine as long as the diff
is done after a git filter and not on the existing buffer. However, when
you want to keep the buffer itself more organized, that's when these
other piece of functionality become appealing.")

(defvar concept-canonical-between-group-sort-string
  "AAAAAA"
  ;; TODO: This is just a copy of the non-group version
  ;; TODO: put the right number of capital letters and document!
  ;; NOTE: I haven't been thinking about canonical sorting recently. Hopefully,
  ;;       there are some useful hints/clues in the `README.md'.
  ;; TODO: I might have deleted this because it is no longer needed if tie-breaks
  ;;       can use different letters in the original variable.
  "Six more capital letters in a string setting the tie-breaking rule sorting order.

This variable handles tie breakers for deciding the ordering of
blocks. For example, suppose you have two relationship blocks with the
same focus concept. This is not a rare occurrence, a letter in this
string decides the ordering of ideas in this case. This ordering can be
based on the number of relationship groups in the concepts, the total
number of data concepts in the idea, the total number of characters in
the idea, etc.

Similar logic applies to other concept map elements. When two
relationship groups share the same relationship, their order can be
decided according to the number of data concepts they contain or to the
total number of characters in the relationship group. Or, it could be
based on alphabetical sort of the first data concept. It's up to the
user to decide what makes the most sense for their use case.

A) for alphabetical sort with length tie break (i.e., `concept-alphabetical-sort-dwim')
B) for alphabetical sort except for a few patterns which when matched come first in specified order
E) for alphabetical sort except for a few patterns which when matched come last in specified order
Z) for reverse alphabetical sort with length tie break (i.e., reversing `concept-alphabetical-sort-dwim')
Y) for reverse alphabetical sort except for a few patterns which come last in a specified order
X) for reverse alphabetical sort except for a few patterns which come first in a specified order
J) for no sort leaving them just so (i.e., doing nothing)
C) for a custom sort corresponding to `concept-canonical-custom-sort-dwim-function'
S) for sorting purely based on string length short to long (TODO)
L) for sorting purely based on string length long to short (TODO)

There are six because there are 3 for the three levels of elements in relationship blocks:

1. focus concepts (subjects)
2. relationship groups
3. data concepts (objects)

Similarly, there are 3 more levels for resource blocks.

4. resource blocks
5. attribute group keywords
6. exposition lines

Note that sticking to just alphabetical sorting can be fine as long as
the diff is done after a git filter and not on the existing
buffer. However, when you want to keep the buffer itself more organized,
that's when these other piece of functionality become appealing.")

(defun concept-canonical-sort-string-is-valid-p (string)
  "Test whether the value  of the variable `concept-canonical-sort-string' is valid."
  (and (eq 6 (length string))
       (string-match-p "^[ABCEXYZLSJ]+$" string)))

(defun concept-canonical-sort-dwim (arg)
  "Perform a canonical sort of the whole concept map.
The user has significant control over what a canonical sort is. This
control is exercised through modifying the global variables:
`concept-canonical-sort-string'."
  (interactive "P")
  (unless (concept-canonical-sort-string-is-valid-p
           concept-canonical-sort-string)
    (user-error "Invalid within-group canonical sort string!"))
  (unless (concept-canonical-between-group-sort-string-is-valid-p
           concept-canonical-between-group-sort-string)
    (user-error "Invalid between-group canonical sort string!"))
  (if (null arg)
      (cond ((concept-on-data-concept-line)
             (concept-data-canoncial-sort))
            ((concept-on-attribute-line)
             (concept-attribute-group-canonical-sort))
            ((concept-on-relationship-line)
             (concept-relationship-group-canonical-sort))
            ((concept-on-resource-line)
             (concept-resource-canonical-sort)) ; TODO: none of these are implemented yet!
            ((concept-on-focus-line)
             (concept-canonical-sort)))
    (concept--goto-first-heading)
    (concept-canonical-sort-dwim nil)
    (while (not (or (eobp)
                    (concept-on-last-line-p)))
      (when (and (not (concept-on-focus-line))
                 (or (concept-on-first-relationship-line)
                     (concept-on-first-attribute-line)
                     (concept-on-exposition-line)))
        (concept-canonical-sort-dwim nil))
      (concept-go-one-group-down)
      (when (and (concept-current-line-blank-p)
                 (not (concept-on-last-line-p)))
        (user-error "Landed on a blank line in the middle of randomizing the file. Aborting!")))))

(defun concept-resource-block-length ()
  "Count the number of lines inside of the resource block."
  (interactive)
  (when (concept-in-resource-block)
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-last-resource-or-stay)
      (forward-line)
      (let ((n 0))
        (while (and (not (concept-on-focus-line))
                    (concept-in-resource-block)
                    (not (concept-on-resource-line))
                    (not (eobp)))
          (when (not (concept-on-attribute-line))
            (setq n (1+ n)))
          (forward-line))
        n)))))

(defun concept-resource-block-count ()
  "Count the number of resource blocks inside of an idea.
This starts at the focus line and increments every time a new
resource line is found."
  (interactive)
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (let ((n 0))
        (while (and (not (concept-on-focus-line))
                    (not (eobp)))
          (when (concept-on-resource-line)
            (setq n (1+ n)))
          (forward-line))
        n))))

(defun concept-idea-has-resources ()
  "Test whether the current idea has atleast one resource."
  (< 0 (concept-resource-block-count)))

(defun concept-idea-has-more-resources ()
  "Test whether there are more resources between point and the next idea."
  (let ((pos (point))
        (end
         (save-excursion
           (concept-goto-current-focus)
           (outline-end-of-subtree)
           (point))))
    (save-excursion
      (end-of-line)
      (re-search-forward "^@ +" end t))))

(defun concept-relationship-block-attribute-count ()
  "Count the number of relationship keywords inside of a relationship block.
This starts at the focus line and increments every time a new relationship keyword
line is found."
  (interactive)
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (let ((n 0))
        (while (and (not (concept-on-focus-line))
                    (not (eobp)))
          (when (concept-on-attribute-line)
            (setq n (1+ n)))
          (forward-line))
        n))))

(defun concept-unique-relationship-block-attribute-count ()
  "Count the number of unique attribute group keywords inside of a resource block.
This starts at the focus line and increments every time a unique
relationship is found."
  (interactive)
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (let ((seen (make-hash-table :test #'equal))
            relationship)
        (while (not (concept-on-focus-line))
          (when (concept-on-attribute-line)
            (setq attribute (concept-get-attribute))
            (unless (gethash attribute seen)
              (puthash attribute t seen)))
          (forward-line))
        (hash-table-count seen)))))

(defun concept-unique-relationship-group-count ()
  "Count the number of unique relationship groups inside of a relationship block.
This starts at the focus line and increments every time a unique
relationship is found."
  (interactive)
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (let ((seen (make-hash-table :test #'equal))
            relationship)
        (while (and (concept-in-relationship-block)
                    (not (concept-on-focus-line)))
          (when (concept-on-relationship-line)
            (setq relationship (concept-get-relationship))
            (unless (gethash relationship seen)
              (puthash relationship t seen)))
          (forward-line))
        (hash-table-count seen)))))

(defun concept-unique-resource-block-count ()
  "Count the number of unique resource block names for an idea.
This starts at the focus line and increments every time a unique
resource is found."
  (interactive)
  (let ((line-move-visual nil))
    (save-excursion
      (concept-goto-current-focus)
      (forward-line)
      (let ((seen (make-hash-table :test #'equal))
            resource)
        (while (not (concept-on-focus-line))
          (when (concept-on-resource-line)
            (setq resource (concept-current-resource))
            (unless (gethash resource seen)
              (puthash resource t seen)))
          (forward-line))
        (hash-table-count seen)))))

(defun concept-insert-relationship-block (focus relationship concept)
  "Insert a new relationship block before the current line."
  (let ((line-move-visual nil))
    (forward-line -1)
    (end-of-line)
    (newline)
    (insert "~ ")
    (insert focus)
    (newline)
    (insert "| :")
    (insert relationship)
    (newline)
    (insert "| ")
    (insert concept)))

(defun concept-breakout-relationship-at-point ()
  "Separate the current data concept into it's own relationship block."
  (interactive)
  (when (and (concept-on-data-line)
             (concept-on-concept-line))
    (let ((last-rel (concept-last-relationship))
          (last-con (concept-last-concept))
          (curr-con (concept-current-concept)))
      (beginning-of-line)
      (kill-line)
      (kill-line)
      (concept-goto-next-concept)
      (concept-insert-relationship-block last-con last-rel curr-con))))

(defun concept-split-relationships-at-point ()
  "Separate each relationship in the current block into its own block.
Place each relationship into its own block."
  (interactive)
  (when (concept-in-relationship-block)
    (concept-goto-current-focus)
    (concept-goto-next-concept)
    (while (< 1 (concept-relationship-count))
      (if (and (concept-on-data-line)
               (concept-on-concept-line))
          (concept-breakout-relationship-at-point)
        (concept-goto-next-concept)))))

(defun concept-insert-concept-dwim (arg)
  "Insert a concept in the position if it makes sense."
  (interactive "P")
  (let ((k (if (numberp arg) arg 0)))
    (if (concept-in-relationship-block)
        (if (concept-on-focus-line)
            (if (concept-on-last-concept)
                (concept-insert-last-concept-as-focus)
              (concept-insert-next-concept-as-focus k))
          (if (concept-on-last-concept)
              (concept-insert-last-concept-as-new k)
            (concept-insert-next-concept-as-data-2 k)))
      (when (and (concept-on-exposition-line)
                 (concept-inside-delimiters-p))
        (concept-insert-concept-at-point)))))

(defun concept-split-dwim ()
  "Split blocks up into two."
  (interactive)
  (cond ((and (concept-on-first-data-concept-line-in-block)
              (save-excursion
                (forward-line)
                (concept-on-focus-line)))
         (concept-swap-data-with-focus))
        ((and (concept-on-data-concept-line)
              (save-excursion
                (forward-line)
                (concept-on-focus-line)))
         (let ((focus (concept-current-focus)))
         (insert "\n~ " focus)))
        ((and (concept-on-focus-line)
              (eq 1 (concept-relationship-count)))
         (concept-swap-focus-with-first-data))
        ((concept-on-focus-line)
         (let ((focus (concept-current-focus)))
           (outline-end-of-subtree)
           (insert "\n~ " focus)))
        ((and (concept-on-data-line)
              (concept-on-concept-line)
              (save-excursion
                (forward-line)
                (and (concept-on-data-line)
                     (concept-on-concept-line))))
         (when (not (concept-on-blank-line))
           (let ((focus (concept-current-focus))
                 (relationship (concept-current-relationship)))
             (end-of-line)
             (newline)
             (insert "~ ")
             (insert focus)
             (newline)
             (insert "| :")
             (insert relationship))))
        ((and (concept-on-exposition-line)
              (< 1 (concept-attribute-group-data-count))
              (save-excursion
                (forward-line)
                (concept-on-exposition-line)))
         (let ((keyword (concept-current-attribute)))
           (end-of-line)
           (insert (format "\n| %s:" keyword)))
         (forward-line -1)
         (end-of-line)
         (backward-char))
        ((and (concept-on-attribute-line)
              (< 1 (concept-resource-keyword-count)))
         (let (line-data)
           (when (concept-on-exposition-line)
             (setq line-data (concept-get-expository-data))
             (concept-goto-last-attribute))
           (let ((resource (concept-current-resource-name))
                 (on-first (concept-on-first-attribute-line)))
             (when on-first
               (concept-goto-next-attribute))
             (beginning-of-line)
             (open-line 1)
             (insert (format "@ %s" resource))
             (when (not on-first)
               (concept-goto-next-attribute))
             (when on-first
               (concept-goto-previous-attribute-boundary)
               (end-of-line))
             (when line-data
               (search-forward line-data)))))))

(defun concept-isolate-each-concept-in-relationship-group ()
  "Isolate each concept in a relationship group."
  (when (concept-on-relationship-line)
    (let ((rel (concept-current-relationship))
          (focus (concept-current-focus)))
      (forward-line)
      (while (and (concept-on-data-concept-line)
                  (save-excursion
                    (forward-line)
                    (concept-on-data-concept-line)))
        (end-of-line)
        (insert "\n~ " focus)
        (insert "\n| :" rel)
        (forward-line)
        (end-of-line))
      (forward-line)
      (end-of-line)
      (when (concept-on-relationship-line)
        (beginning-of-line)
        (open-line 1)
        (insert "~ " focus)))))

(defvar concept-data-split-jump-warning-text
  "Line jump landed outside of the current relationship group!"
  "Warning message to show the user when passing an impossible jump.")

(defun concept-data-split-dwim (arg)
  "Split the relationship block up into two separate blocks.
Unlike with concept-split-dwim which always reuses the current focus as
the new focus, the focus of the new relationship block is the data
concept at point. You can think of this as analogous to how C-. and
M-. work. M-; is bound to concept-split-dwim which C-; is bound to
concept-data-split.

With a positive prefix argument ARG, the split can happen further down
the group than otherwise. However, it must be within the same
relationship group."
  (interactive "p")
  (unless (natnump arg)
    (user-error "Expecting a positive integer prefix argument. Got a negative one!"))
  (cond ((and (concept-on-data-concept-line)
              (save-excursion
                (forward-line)
                (or (concept-on-focus-line)
                    (concept-on-resource-line))))
         (if (save-excursion
               (forward-line)
               (and (concept-on-focus-line)
                    (eq 0 (concept-relationship-count))))
             (progn (forward-line)
                    (concept-cycle-context)
                    (forward-line -1)
                    (concept-data-split-dwim 1))
           (let ((next-focus (concept-next-focus)))
             (end-of-line)
             (insert "\n~ " next-focus))))
        ((concept-on-relationship-line)
         (concept-isolate-each-concept-in-relationship-group))
        ((and (concept-on-exposition-line)
              (concept-inside-delimiters-p)
              (save-excursion (forward-char) (concept-inside-delimiters-p)))
         (let ((opening (concept-current-delimiter))
               (closing (concept-closing-delimiter)))
           (kill-line)
           (delete-trailing-whitespace (line-beginning-position) (line-end-position))
           (insert closing)
           (newline)
           (insert (format "| %s%s" opening closing))
           (backward-char)
           (yank)
           (save-excursion
             (end-of-line)
             (backward-char 2)
             (when (looking-at (format "%s%s *$" closing closing))
               (delete-char 1))
             (search-backward opening)
             (forward-char)
             (when (looking-at " ")
               (let ((start (point)))
                 (skip-chars-forward " \t")
                 (kill-region start (point)))))))
        ((concept-on-focus-line)
         (concept-repeat-focus-concept))
        ((and (concept-on-data-concept-line)
              (save-excursion
                (forward-line)
                (concept-on-relationship-line)))
         (let ((concept (concept-current-concept)))
           (end-of-line)
           (newline)
           (insert (format "~ %s" concept))))
        ((and (concept-on-data-concept-line)
              (let ((rel-line (concept-current-relationship-line)))
                (save-excursion
                  (forward-line arg)
                  (and (or (concept-on-data-concept-line)
                           (and (message concept-data-split-jump-warning-text) nil))
                       (or (eq (concept-current-relationship-line) rel-line)
                           (and (message concept-data-split-jump-warning-text) nil))))))
         (when (not (concept-on-blank-line))
           (let ((concept (concept-current-concept))
                 (relationship (concept-current-relationship)))
             (when (< 1 arg)
               (forward-line (1- arg)))
             (end-of-line)
             (newline)
             (insert "~ ")
             (insert concept)
             (newline)
             (insert "| :")
             (insert relationship))))))

(defun concept-swap-data-with-focus ()
  "Swap the current data concept with the focus line."
  (interactive)
  (when (concept-on-data-concept-line)
    (let ((focus (concept-current-focus))
          (data  (concept-current-concept)))
      (backward-sexp)
      (kill-line)
      (insert focus)
      (concept-goto-current-focus)
      (backward-sexp)
      (kill-line)
      (insert data))))

(defun concept-on-first-data-concept-line-in-block ()
  "Test if the current line is the first data concept line."
  (and (concept-on-data-concept-line)
       (save-excursion
         (forward-line -1)
         (concept-on-first-relationship-line))))

(defun concept-on-first-data-concept-line ()
  "Test if the current line is the first data concept line."
  (and (concept-on-data-concept-line)
       (save-excursion
         (forward-line -1)
         (concept-on-relationship-line))))

(defun concept-swap-focus-with-first-data ()
  (let ((focus (concept-current-focus))
        (data  (save-excursion
                 (concept-goto-next-concept)
                 (concept-current-concept))))
    (backward-sexp)
    (kill-line)
    (insert data)
    (concept-goto-next-concept)
    (backward-sexp)
    (kill-line)
    (insert focus)))

(defun concept-isolate-dwim (arg)
  "Isolate the current thing into it's own block.
With a prefix argument ARG, this does something else."
  (interactive "P")
  (unless (natnump (prefix-numeric-value arg))
    (user-error "Prefix argument should be a positive number."))
  (cond
   ((concept-on-relationship-line)
    (concept-isolate-each-concept-in-relationship-group))
   ((or (concept-on-focus-line)
        (concept-on-resource-line))
    (concept-repeat-current-block))
   ((concept-on-attribute-line)
    (let ((beg      (line-beginning-position))
          (resource (concept-current-resource-name)))
      (concept-goto-next-attribute-boundary)
      (backward-char)
      (let ((end (point)))
        (kill-region beg end))
      (kill-whole-line)
      (concept-goto-current-resource)
      (beginning-of-line)
      (open-line 1)
      (insert "@ " resource "\n")
      (yank 2)))
   ((and (concept-on-data-concept-line)
                (or (save-excursion
                      (forward-line)
                      (concept-on-data-concept-line))
                    (save-excursion
                      (forward-line -1)
                      (concept-on-data-concept-line))))
           (when (not (concept-on-blank-line))
             (let ((focus (concept-current-focus))
                   (relationship (concept-current-relationship))
                   (concept (concept-current-concept)))
               (when (null arg)
                 (kill-whole-line))
               (concept-goto-current-focus)
               (beginning-of-line)
               (newline)
               (forward-line -1)
               (insert "~ ")
               (insert focus)
               (newline)
               (insert "| :")
               (insert relationship)
               (newline)
               (insert "| " concept))))
   ((concept-on-data-concept-line)
    (concept-repeat-concept-as-focus))
   ((and (concept-on-exposition-line)
         (or (save-excursion
               (forward-line)
               (concept-on-exposition-line))
             (save-excursion
               (forward-line -1)
               (concept-on-exposition-line))))
    (let ((resource (concept-current-resource-name))
          (keyword  (concept-current-attribute))
          (data     (concept-current-line)))
      (kill-whole-line)
      (concept-goto-current-resource)
      (forward-line -1)
      (end-of-line)
      (newline)
      (insert "@ " resource)
      (newline)
      (insert "| " keyword ":")
      (newline)
      (insert data)))))

(defun concept--deal-with-eob ()
  "Deal with end of buffer issues automatically."
  (when (concept-on-last-line-p)
    (end-of-line)
    (newline)
    (forward-line -1)
    (end-of-line)
    (skip-chars-backward " "))
  (when (concept-on-exposition-line)
    (backward-char)))

(defun concept-insert-dwim (&optional relationship)
  "Make the insertion which makes the most sense in the given situation.
Without a prefix argument, insert a blank data line where appropriate.
With a prefix argument, force the insertion of a relationship line,
written as \":include\" unless RELATIONSHIP names another."
  (interactive "P")
  (let* ((line-move-visual nil)
         (force (and relationship t))
         (in-rel-block (concept-in-relationship-block))
         (default (if in-rel-block "include" "note"))
         (relationship
          (cond ((and (stringp relationship)
                      (not (string-blank-p relationship)))
                 (string-trim relationship))
                (force
                 (let ((s (string-trim
                           (read-string (if in-rel-block "Relationship: " "Attribute: ")
                                        nil nil default))))
                   (if (string-blank-p s) default s)))
                (t default))))
    (cond ((concept-on-resource-line)
           (concept--deal-with-eob)
           (if relationship
               (concept-insert-keyword-block relationship)
             (concept-insert-note-block)))
          ((concept-on-blank-exposition-line)
           (beginning-of-line)
           (re-search-forward "[^| ]" (line-end-position) t))
          ((concept-on-attribute-line)
           (end-of-line)
           (newline)
           (insert "| {}")
           (backward-char))
          ((and force (concept-on-exposition-line))
           (end-of-line)
           (if relationship
               (concept-insert-keyword-block relationship)
             (newline)
             (insert "| ")))
          ((and (concept-on-exposition-line)
                (or (concept-on-last-line-in-block-p)
                    (save-excursion
                      (ignore-errors
                        (forward-line)
                        (concept-on-attribute-line)))))
           (end-of-line)
           (newline)
           (insert "| {}")
           (backward-char))
          ((and (concept-on-exposition-line)
                (save-excursion
                  (ignore-errors
                    (forward-line)
                    (concept-on-exposition-line))))
           (end-of-line)
           (concept-add-new-data nil)
           (insert "{}")
           (backward-char))
          ((concept-on-relationship-line)
           (cond ((save-excursion (forward-line)
                                  (concept-on-blank-line))
                  (forward-line) (end-of-line))
                 ((save-excursion
                    (forward-line)
                    (beginning-of-line)
                    (or (looking-at-p "^[^|]")
                        (concept-on-resource-line)
                        (concept-on-focus-line)))
                  (end-of-line)
                  (newline)
                  (insert "| "))
                 (t
                  (end-of-line)
                  (if (save-excursion (forward-line) (concept-on-blank-line))
                      (progn (forward-line) (end-of-line))
                    (insert "\n| ")))))
          ((and (concept-on-focus-line)
                (concept-on-blank-line))
           (if (concept-on-first-concept)
               (concept-insert-next-concept-as-focus 0)
             (concept-insert-last-concept-as-focus)))
          ((concept-on-focus-line)
           (concept--deal-with-eob)
           (when (not (save-excursion
                        (forward-line)
                        (concept-on-relationship-line)))
             (concept-insert-relationship-line relationship)
             (newline)
             (insert "| "))
           (when (save-excursion
                   (forward-line)
                   (concept-on-relationship-line))
             (forward-line)
             (end-of-line)
             (concept-goto-next-relationship-boundary)
             (backward-char)
             (when force
               (concept-insert-relationship-line relationship))))
          ((and (concept-on-data-concept-line)
                (not (concept-on-blank-line))
                (or force
                    (save-excursion
                      (forward-line)
                      (concept-on-data-concept-line))))
           (end-of-line)
           (newline)
           (if force
               (insert "| :" relationship)
             (insert "| ")))
          ((concept-on-data-line)
           (when (concept-on-last-line-p)
             (end-of-line)
             (newline)
             (forward-line -1))
           (if (concept-on-blank-line)
               (if (concept-in-relationship-block)
                   (if (save-excursion
                         (forward-line -1)
                         (concept-on-focus-line))
                       (insert ":")
                     (concept-insert-concept-as-data))
                 (if (save-excursion
                       (forward-line -1)
                       (concept-on-resource-line))
                     (progn
                       (insert ":")
                       (backward-char 1))
                   (progn
                     (insert "{}")
                     (backward-char 1))))
             (concept-add-new-data nil)))
          (t
           (progn
             (concept-insert-relationship-line relationship)
             (when (save-excursion
                     (forward-line)
                     (not (concept-on-data-line)))
               (concept-add-new-data nil)))))))

(defun concept-insert-after-dwim (arg)
  "Insert new data at the end of the current group."
  (interactive "P")
  (beginning-of-line)
  (concept-goto-next-boundary-dwim)
  (concept-insert-dwim arg))

(defun concept--insert-have-or-name (arg)
  (if arg
      (concept-insert-new-relationship-group "name")
    (concept-insert-new-relationship-group "have")))

(defun concept-insert-have-dwim (arg)
  "Insert a `:have' relationship unless an ARG prefix is supplied.
In that case, insert a `:name' relationship. See `concept-insert-dwim'
to understand the rest of the functionality."
  (interactive "P")
  (unless (concept-in-relationship-block)
    (user-error "This only makes sense for relationship blocks!"))
  (if (or (concept-on-relationship-line)
          (concept-on-blank-line))
      (concept-insert-dwim)
    (if (concept-on-data-concept-line)
        (if (not (concept-on-last-line-in-block-p))
            (concept--insert-have-or-name arg)
          (concept-repeat-concept-as-focus)
          (concept--insert-have-or-name arg))
      (if (not (concept-on-focus-line))
          (concept--insert-have-or-name arg)
        (when (< 0 (concept-relationship-count))
          (concept-repeat-focus-concept))
        (concept--insert-have-or-name arg)))))

(defun concept-insert-have-after-dwim (arg)
  (interactive "P")
  (if (and (concept-on-data-concept-line)
           (not (concept-on-last-line-in-block-p)))
      (let ((concept (concept-current-concept)))
        (concept-goto-next-relationship-boundary)
        (backward-char)
        (concept-insert-new-focus-concept)
        (insert concept)
        (concept--insert-have-or-name arg))
    (concept-insert-have-dwim arg)))

(defun concept-find-all-concept-words ()
  "Find all unique words in the concept map."
  (let ((seen (make-hash-table :test #'equal))
        words)
    (dolist (concept (concept-find-all-concepts))
      (dolist (word (split-string concept "-" t))
        (unless (gethash word seen)
          (puthash word t seen)
          (push word words))))
    (sort (nreverse words))))

(defun concept-last-word (x)
  "Find the last word in the string."
  (substring x (string-match "[^-]+$" x) (length x)))

(defun concept--setup-hippie-expand ()
  "Choose the appropriate hippe expansions for a concept mode files.
I only want to complete this way for words which are already
defined in the file. This will make sure authors keep things
simple."
  (setq-local hippie-expand-try-functions-list
              '(concept-try-expand-concept-fragment)))

(defvar-local concept-he-candidates-cache nil)

(defun concept-try-expand-concept-fragment (old)
  "Expand a concept fragment using words already defined in the file."
  (when (concept-on-concept-line)
    (unless old
      (setq concept-he-candidates-cache nil)
      (let ((bounds (bounds-of-thing-at-point 'word)))
        (when bounds
          (he-init-string (car bounds) (cdr bounds))
          (let ((fragment he-search-string))
            (setq concept-he-candidates-cache
                   (seq-filter
                    (lambda (word)
                      (and (not (string= word fragment))
                           (string-prefix-p fragment word)))
                    (concept-find-all-concept-words)))))))
    (when-let* ((candidate (pop concept-he-candidates-cache)))
      (he-substitute-string candidate)
      t)))

(defun concept-fix-resource-blocks ()
  "Remove common mistakes in resource blocks."
  (save-excursion
    (goto-char (point-min))
    (while (concept-map-has-more-resources)
      (re-search-forward "^@")
      (while (and (concept-in-resource-block)
                  (not (eobp)))
        (forward-line)
        (when (and (concept-in-resource-block)
                   (not (concept-on-resource-line))
                   (not (concept-on-exposition-line))
                   (not (concept-on-attribute-line)))
          (let ((text
                 (buffer-substring-no-properties
                  (line-beginning-position) (line-end-position))))
            (end-of-line)
            (cond ((and (string-match-p "^| +{" text)
                        (not (string-match-p "} *$" text)))
                   (insert "}"))
                  ((and (string-match-p "^| +\\[" text)
                        (not (string-match-p "\\] *$" text)))
                   (insert "]"))
                  ((and (string-match-p "^| +‘" text)
                        (not (string-match-p "’ *$" text)))
                   (insert "’"))
                  ((string-match-p "^| +[^][{}‘’: ]+ *$" text)
                   (insert ":")))))))))

(defun concept-delete-leading-whitespace (beg end)
  "Remove whitespace before the usual starting tokens in a concept map."
  (interactive "r")
  (when (derived-mode-p 'concept-mode)
    (save-excursion
      (replace-regexp-in-region "^[[:blank:]]+" "" beg end))))

(defun concept-delete-leading-text (beg end)
  "Remove all text before the usual starting tokens in a concept map."
  (interactive "r")
  (when (derived-mode-p 'concept-mode)
    (save-excursion
      (replace-regexp-in-region "^[^@~|]+" "" beg end))))

(defun concept-squish-leading-whitespace ()
  "Squish away leading whitespace before the interesting content.
There should only be one space there, not several."
  (when (derived-mode-p 'concept-mode)
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "^\\([|~@]\\) +" nil t)
        (replace-match "\\1 ")))))

(defun concept-insert-missing-leading-whitespace ()
  "Insert missing whitespace between the opening sigil and the interesting content."
  (when (derived-mode-p 'concept-mode)
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "^\\([|~@]\\)\\([^[:space:]]+\\)" nil t)
        (replace-match "\\1 \\2")))))

(defun concept-on-malformed-exposition-line ()
  (and (concept-in-resource-block)
       (not (concept-on-resource-line))
       (not (concept-on-attribute-line))
       (concept-current-delimiter)))

(defun concept-delete-trailing-text ()
  "Remove trailing text from concept maps when feasible.
This only affects resource blocks."
  (when (derived-mode-p 'concept-mode)
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "^| +\\([^][{}‘’:~ ]+:\\).+$" nil t)
        (replace-match "| \\1"))
      (while (re-search-forward "}[^]’[:cntrl:]]+$" nil t)
        (replace-match "}"))
      (while (re-search-forward "][^}’[:cntrl:]]+$" nil t)
        (replace-match "]"))
      (while (re-search-forward "’[^]}[:cntrl:]]+$" nil t)
        (replace-match "’")))))

(defconst concept--opening-punct "([{\"'"
  "Characters considered opening punctuation for whitespace removal.")

(defconst concept--closing-punct ")]}\"'.,;:!?"
  "Characters considered closing punctuation for whitespace removal.")

(defun concept--opening-punct-p (ch)
  (and ch (memq ch (string-to-list concept--opening-punct))))

(defun concept--closing-punct-p (ch)
  (and ch (memq ch (string-to-list concept--closing-punct))))

(defun concept--process-ws-after-2nd-token (eol)
  "Process whitespace from point to EOL; point is just after the 2nd
non-whitespace token on the line."
  (if (not (concept-on-exposition-line))
      (progn
        (let ((ws-start (point)))
          (skip-chars-forward " \t" eol)
          (delete-region ws-start (point)))
        (while (< (point) (line-end-position))
          (skip-chars-forward "^ \t" (line-end-position))
          (let ((s (point)))
            (skip-chars-forward " \t" (line-end-position))
            (delete-region s (point)))))
    (while (< (point) eol)
      (let ((s (point)))
        (skip-chars-forward " \t" eol)
        (let* ((run-end (point))
               (ws (buffer-substring-no-properties s run-end))
               (at-eol (>= run-end eol))
               (next-ch (char-after run-end))
               (prev-ch (char-before s))
               (tricky (or (string-match-p "\t" ws)
                           (string-match-p "  " ws))))
          (when (or at-eol
                    (and next-ch (concept--closing-punct-p next-ch))
                    (and prev-ch (concept--opening-punct-p prev-ch))
                    tricky)
            (delete-region s run-end)
            (when (and (not at-eol)
                       next-ch
                       (not (concept--closing-punct-p next-ch))
                       (not (and prev-ch (concept--opening-punct-p prev-ch)))
                       tricky)
              (insert " ")
              (goto-char (1+ s)))))
        (unless (eobp)
          (skip-chars-forward "^ \t" eol))))))

(defun concept--process-line ()
  "Process the current line.  Point is assumed at beginning of line."
  (when (concept-in-temporary-block)
    (user-error "Selection overlaps with a temporary block. These are out of scope!"))
  (let ((bol (line-beginning-position))
        (eol (line-end-position)))
    (concept-delete-leading-whitespace bol eol)
    (save-excursion
      (goto-char bol)
      (skip-chars-forward " \t" eol)
      (when (< (point) eol)
        (skip-chars-forward "^ \t" eol)
        (let ((gap-start (point)))
          (skip-chars-forward " \t" eol)
          (when (< (point) eol)
            (delete-region gap-start (point))
            (goto-char gap-start)
            (insert " ")
            (goto-char (1+ gap-start)))
          (when (< (point) eol)
            (skip-chars-forward "^ \t" eol)
            (concept--process-ws-after-2nd-token eol)))))
    (save-excursion
      (goto-char (line-end-position))
      (skip-chars-backward " \t" (line-beginning-position))
      (delete-region (point) (line-end-position)))))

(defun concept-delete-unintended-whitespace (&optional beg end)
  "Conditionally normalize whitespace per line.

With no region: operate on the current line.
With an active region: operate on every full line contained in the region
\(a single-line region processes that line).

On every processed line:
- Leading whitespace before the first non-whitespace character is deleted.
- Whitespace between the first and second non-whitespace tokens is
  squished to a single space (if a second token exists).
- Trailing whitespace is deleted.
- After the second token:
  - If `(concept-on-exposition-line)' is nil: delete all whitespace.
  - Otherwise: replace tabs and runs of 2+ spaces with a single space,
    except whitespace immediately before closing punctuation or
    immediately after opening punctuation, which is deleted entirely."
    (interactive
   (if (use-region-p)
       (list (region-beginning) (region-end))
     (list (line-beginning-position) (line-end-position))))
  (unless beg
    (if (use-region-p)
        (setq beg (region-beginning) end (region-end))
      (setq beg (line-beginning-position)
            end (line-end-position))))
  (unless end (setq end beg))
  (save-excursion
    (let* ((use-region (use-region-p))
           (start-line-beg (progn (goto-char beg) (line-beginning-position)))
           (end-line-end   (progn (goto-char end) (line-end-position)))
           (single-line (and use-region (= start-line-beg end-line-end))))
      (goto-char (if single-line
                     start-line-beg
                   (if use-region
                       (if (= beg start-line-beg)
                           start-line-beg
                         (save-excursion (goto-char beg) (forward-line 1) (point)))
                     start-line-beg)))
      (let ((limit (if (and use-region (not single-line))
                       end-line-end
                     (line-end-position))))
        (while (< (point) limit)
          (let* ((bol (point))
                 (full (or (not use-region)
                           single-line
                           (<= (line-end-position) limit))))
            (when full
              (save-excursion
                (goto-char bol)
                (concept--process-line)))
            (goto-char bol)
            (forward-line 1)))))))

(defun concept-cycle-spacing-intelligently ()
  (interactive)
  (if (concept-in-temporary-block)
      (cycle-spacing)
    (concept-delete-unintended-whitespace)
    (when (and (concept-on-exposition-line)
               (concept-inside-delimiters-p))
      (cycle-spacing))))

(defun concept-cleanup-map ()
  "Remove whitespace, blank lines, and fix common mistakes with resource blocks."
  (interactive)
  (delete-blank-lines)
  (delete-trailing-whitespace)
  (concept-delete-leading-text (point-min) (point-max))
  (concept-squish-leading-whitespace)
  (concept-insert-missing-leading-whitespace)
  (concept-fix-resource-blocks)
  (concept-delete-trailing-text))

(defun concept--delq-nth (n list)
  "Destructively remove the nth item of a list
Also remove every other element of the list which looks the same."
  (when (or (< n 0) (< (length list) n))
    (user-error "Index out of bounds!"))
  (let ((element (nth n list)))
    (delq element list)))

(defun concept--setup-niceties-including-hippie-expand ()
  "Setup hippie expand for concept maps."
  (setq-local dabbrev-case-replace nil)
  (concept--setup-hippie-expand)
  (local-set-key (kbd "M-q") #'ignore))

(add-hook 'concept-mode-hook
          #'concept--setup-niceties-including-hippie-expand)

(defun concept-insert-unicode-quote-brackets ()
  "Insert unicode quote brackets.
These brackets can hold just about any kind of data."
  (interactive)
  (end-of-line)
  (insert "‘’")
  (backward-char 1))

(defun concept-relationship-keyword-count ()
  "Count the number of relationship keywords inside a concept block."
  (save-excursion
    (save-restriction
      (concept-narrow-to-concept-block)
      (goto-char (point-min))
      (let ((count 0))
        (while
            (and (not (concept-on-last-line-p))
                 (concept-in-relationship-block))
          (concept-goto-next-relationship)
          (when (concept-on-relationship-line)
            (setq count (1+ count))))
        count))))

(defun concept-inflate-combinatorial-relationship-block ()
  "Expand a combinatorial block."
  (interactive)
  (let ((line-move-visual nil))
    (when (and (concept-in-relationship-block)
               (= 3 (concept-relationship-count))
               (= 1 (concept-relationship-keyword-count)))
      (save-restriction
        (concept-narrow-to-concept-block)
        (concept-goto-current-focus)
        (forward-line)
        (beginning-of-line)
        (forward-char 2)
        (when (not (looking-at-p ":include"))
          (error "Not an include relationship!"))
        (concept-goto-next-concept)
        (save-excursion
          (beginning-of-line)
          (forward-char 2)
          (let ((p (point)))
            (concept-repeat-dwim 1)
            (concept-insert-dwim)
            (let ((q (point)))
              (goto-char p)
              (forward-line 2)
              (beginning-of-line)
              (forward-char 2)
              (kill-ring-save (point) (line-end-position))
              (goto-char q)
              (yank))))
        (concept-goto-next-concept)
        (save-excursion
          (beginning-of-line)
          (forward-char 2)
          (let ((p (point)))
            (concept-repeat-dwim 1)
            (concept-insert-dwim)
            (let ((q (point)))
              (goto-char p)
              (forward-line 1)
              (beginning-of-line)
              (forward-char 2)
              (kill-ring-save (point) (line-end-position))
              (goto-char q)
              (yank))))
        (concept-goto-next-concept)
        (beginning-of-line)
        (kill-line)
        (kill-line))
      (flush-lines "^$")
      (outline-forward-same-level 1)
      (outline-end-of-subtree))))

(defvar-local concept-last-relationship-size nil
  "Most recently used relationship-block size.")

(defun  concept-goto-next-relationship-block-of-size (prefix)
  "Search for relationship blocks with certain numbers of relationships.
This is useful for finding combinatorial relationships. See also the
previous version."
  (interactive "P")
  (let* ((count 0)
         (size
          (if prefix
              (prefix-numeric-value prefix)
            (read-number (format "Relationships (%S): "
                                 (symbol-name concept-last-size-comparison-behavior))
                         concept-last-relationship-size))))
    (ignore-errors
      (outline-up-heading 1))
    (ignore-errors
      (outline-forward-same-level 1))
    (setq concept-last-relationship-size size)
    (setq count (concept-relationship-count))
    (while (and (not (concept-on-last-line-p))
                (not (concept-make-last-size-comparison count size)))
      (ignore-errors
        (outline-forward-same-level 1))
      (setq count (concept-relationship-count)))
    (concept-goto-current-focus)))

(defvar-local concept-last-relationship-group-size nil
  "Navigate relationship blocks according the number of relationship groups.")

(defvar-local concept-last-relationship-group-unique nil
  "Whether to consider the grouping as unique or not.")

(defvar-local concept-last-relationship-group-size-behavior 'all
  "Whether to consider the relationship grouping as `all', `unique', or `diff'.")

(defvar-local concept-last-resource-count-behavior 'all
  "Whether to consider the resource grouping as `all', `unique', or `diff'.")

(defun  concept-goto-next-relationship-block-with-group-size (prefix)
  "Search for relationship blocks with certain numbers of relationship
groups. This is useful for finding combinatorial relationships. See also
the previous of this command which goes (backwards) in the other direction."
  (interactive "P")
  (let* ((count 0)
         (size
          (if prefix
              (prefix-numeric-value prefix)
            (read-number
             (format "Relationship Groups (%S, %S): "
                     (symbol-name concept-last-size-comparison-behavior)
                     concept-last-relationship-group-size-behavior)
             concept-last-relationship-group-size))))
    (ignore-errors
      (outline-up-heading 1))
    (ignore-errors
      (outline-forward-same-level 1))
    (setq concept-last-relationship-group-size size)
    (setq count (concept-make-relationship-block-group-size-count))
    (let ((starting-line (line-number-at-pos))
          current-line)
      (while (and (not (concept-on-last-line-p))
                  (not (concept-make-last-size-comparison count size))
                  (not (eobp)))
        (ignore-errors
          (outline-forward-same-level 1))
        (setq current-line (line-number-at-pos))
        (when (eq starting-line current-line)
          (user-error "Now in last relationship block. No more to search. Aborting!"))
        (setq starting-line current-line)
        (setq count (concept-make-relationship-block-group-size-count)))
      (re-search-forward "^| +:" nil t)
      (end-of-line))))

(defun concept-make-relationship-block-group-size-count ()
  "Make the desired relationship group size count."
  (cond ((eq concept-last-relationship-group-size-behavior 'all)
         (concept-relationship-group-count))
        ((eq concept-last-relationship-group-size-behavior 'unique)
         (concept-unique-relationship-group-count))
        ((eq concept-last-relationship-group-size-behavior 'diff)
         (- (concept-relationship-group-count)
            (concept-unique-relationship-group-count)))
        (t (error "Unknown relationship group size state! Please stick to all, unique, or diff."))))

(defun concept-goto-previous-relationship-block-with-group-size (prefix)
  "Search for relationship blocks with certain numbers of relationship
groups. This is useful for finding combinatorial relationships. See also
the previous of this command which goes (backwards) in the other direction.

The meaning of `group-size' depends on the value of
`concept-last-relationship-group-size-behavior'. However, I still have
to implement that functionality."
  (interactive "P")
  (let* ((count 0)
         (size
          (if prefix
              (prefix-numeric-value prefix)
            (read-number (format "Relationship Groups (%S, %S): "
                                 (symbol-name concept-last-size-comparison-behavior)
                                 concept-last-relationship-group-size-behavior)
                         concept-last-relationship-group-size))))
    (ignore-errors
      (outline-up-heading 1))
    (ignore-errors
      (outline-backward-same-level 1))
    (setq concept-last-relationship-group-size size)
    (setq count (concept-make-relationship-block-group-size-count))
    (let ((starting-line (line-number-at-pos))
          current-line)
      (while (and (not (concept-on-last-line-p))
                  (not (concept-make-last-size-comparison count size))
                  (not (eobp)))
        (ignore-errors
          (outline-backward-same-level 1))
        (setq current-line (line-number-at-pos))
        (when (eq starting-line current-line)
          (user-error "Now in last relationship block. No more to search. Aborting!"))
        (setq starting-line current-line)
        (setq count (concept-make-relationship-block-group-size-count)))
    (re-search-forward "^| +:" nil t)
    (end-of-line))))

(defvar-local concept-last-resource-count nil
  "Search based on the number of resource blocks in a relationship block.")

(defun concept-goto-next-relationship-block-with-resource-count (prefix)
  "Search for relationship blocks with certain numbers of resource
blocks. See also the previous variant of this command which
goes (backwards) in the other direction."
  (interactive "P")
  (let* ((count 0)
         (size
          (if prefix
              (abs (prefix-numeric-value prefix))
            (read-number (format "Resource Blocks (%s, %s): "
                                 (symbol-name concept-last-size-comparison-behavior)
                                 (symbol-name concept-last-resource-count-behavior))
                         concept-last-resource-count))))
    (ignore-errors
      (outline-up-heading 1))
    (ignore-errors
      (outline-forward-same-level 1))
    (setq concept-last-resource-count size)
    (setq count (concept-make-last-resource-count))
    (while (and (not (concept-on-last-line-p))
                (not (concept-make-last-size-comparison count size))
                (not (eobp)))
      (ignore-errors
        (outline-forward-same-level 1))
      (setq count (concept-make-last-resource-count)))
    (concept-goto-current-focus)
    (when (eql count size)
      (re-search-forward "^@" nil t))
    (end-of-line)))

(defvar-local concept-last-attribute-count nil
  "Number of keyword attributes.")

(defvar-local concept-last-attribute-count-behavior 'all
  "Pick the attribute count of interest.
Either `all', `unique', or `diff'. `diff' means the difference between
`all' and `unique'. Note that this functionality totals up all the
attributes in all the resource blocks under the given idea.")

(defconst concept-last-behavior-choices
  '(("All"    all    "Count all elements")
    ("Unique" unique "Count only unique elements")
    ("Diff"   diff   "Compute difference between `All' and `Unique'")))

(defun concept--annotate-properties (text)
  "Return TEXT as a right-aligned, shadowed completions annotation."
  ;; TODO: change alignment
  (propertize (format "%40s" text) 'face 'shadow))

(defun concept--read-annotated (prompt choices)
  "Read a choice from CHOICES with PROMPT, showing right-aligned descriptions.
CHOICES is a list of (KEY VALUE DESCRIPTION).  Returns VALUE."
  (let* ((affix (lambda (candidates)
                  (mapcar (lambda (c)
                            (list c ""
                                  (concept--annotate-properties
                                   (or (caddr (assoc c choices)) ""))))
                          candidates)))
         (choice (completing-read
                  prompt
                  (completion-table-with-metadata
                   choices `((affixation-function . ,affix)))
                  nil t)))
    (cadr (assoc choice choices))))

(defun concept--read-last-behavior (prompt)
  (concept--read-annotated prompt concept-last-behavior-choices))

(defun concept-set-last-attribute-count-behavior ()
  "Set the desired behavior for counting attribute keywords associated with
a relationship block."
  (interactive)
  (setq-local concept-last-attribute-count-behavior
              (concept--read-last-behavior "Attribute count behavior: "))
  (message "Setting `concept-last-attribute-count-behavior' to `%S'."
           concept-last-attribute-count-behavior))

(defun concept-set-last-relationship-size-behavior ()
  "Set the desired behavior for counting relationship keywords associated with
a relationship block. See also `concept-set-last-attribute-count-behavior'."
  (interactive)
  (setq-local concept-last-relationship-group-size-behavior
              (concept--read-last-behavior "Relationship size behavior: "))
  (message "Setting `concept-last-relationship-group-size-behavior' to `%S'."
           concept-last-relationship-group-size-behavior))

(defun concept-set-last-resource-count-behavior ()
  "Set the desired behavior for counting resource keywords associated with
a relationship block. See also `concept-set-last-attribute-count-behavior'."
  (interactive)
  (setq-local concept-last-resource-count-behavior
              (concept--read-last-behavior "Resource count behavior: "))
  (message "Setting `concept-last-resource-count-behavior' to `%S'."
           concept-last-resource-count-behavior))



(defvar concept-last-size-comparison-behavior
  '=
  "Determine how comparisons based on relevant sizes of ideas are made.
 Allowed values are '=, '<=, and '>")

(defconst concept-last-size-comparison-choices
  '(("="  =  "Keep sizes which match exactly")
    ("<=" <= "Keep sizes less than or equal to")
    (">"  >  "Keep sizes greater than the level"))
  "Choices for `concept-last-size-comparison-behavior'.")

(defun concept-set-last-size-comparison-behavior ()
  "Set the desired behavior for comparing sizes in a concept map.
This modifies the global variable `concept-last-size-comparison-behavior'."
  (interactive)
  (setq-local concept-last-size-comparison-behavior
              (concept--read-annotated "Size comparison behavior: "
                                       concept-last-size-comparison-choices))
  (message "Setting `concept-last-size-comparison-behavior' to `%S'."
           concept-last-size-comparison-behavior))

(defconst concept-set-last-behavior-menu
  '(("Attribute count behavior"    . concept-set-last-attribute-count-behavior)
    ("Relationship count behavior" . concept-set-last-relationship-size-behavior)
    ("Resource count behavior"     . concept-set-last-resource-count-behavior)
    ("Size comparison behavior"    . concept-set-last-size-comparison-behavior)
    ("Exit"                        . nil))
  "Menu entries for `concept-set-last-behaviors'.")

(defun concept-set-last-behaviors ()
  "Interactively set any of the `concept-last-*-behavior' variables.
Loops until you choose \"Exit\"."
  (interactive)
  (catch 'done
    (while t
      (let* ((choice (completing-read "Set which behavior? "
                                      concept-set-last-behavior-menu nil t))
             (fn (cdr (assoc choice concept-set-last-behavior-menu))))
        (if fn
            (progn
              (call-interactively fn)
              (sit-for 2))
          (throw 'done nil))))))

(defun concept-resource-keyword-count ()
  "Count the number of keywords associated with a resource."
  (when (concept-in-resource-block)
    (save-excursion
      (concept-goto-current-resource)
      (re-search-forward concept-attribute-group-name-regexp nil t)
      (let ((n 1))
        (while (concept-on-attribute-line)
          (concept-goto-next-attribute-boundary)
          (end-of-line)
          (when (concept-on-attribute-line)
            (setq n (1+ n))))
        n))))

(defun concept-make-last-attribute-count ()
  "Dispatch to the right procedure for counting attributes.
Note that attributes counts are summed across all resource blocks inside
the idea."
  (cond ((eq concept-last-attribute-count-behavior 'all)
         (concept-relationship-block-attribute-count))
        ((eq concept-last-attribute-count-behavior 'unique)
         (concept-unique-relationship-block-attribute-count))
        ((eq concept-last-attribute-count-behavior 'diff)
         (- (concept-relationship-block-attribute-count)
            (concept-unique-relationship-block-attribute-count)))
        (t (error "Unknown attribute count state! Please stick to all, unique, or diff."))))

(defun concept-make-last-resource-count ()
  "Dispatch to the right procedure for counting resources.
Note that resource counts are totalled by ideas."
  (cond ((eq concept-last-resource-count-behavior 'all)
         (concept-resource-block-count))
        ((eq concept-last-resource-count-behavior 'unique)
         (concept-unique-resource-block-count))
        ((eq concept-last-resource-count-behavior 'diff)
         (- (concept-resource-block-count)
            (concept-unique-resource-block-count)))
        (t (error "Unknown resource count state! Please stick to 'all, 'unique, or 'diff."))))

(defun concept-make-last-size-comparison (a b)
  "Dispatch to the right procedure for comparing idea sizes."
  (cond ((eq concept-last-size-comparison-behavior '=)
         (equal a b))
        ((eq concept-last-size-comparison-behavior '<=)
         (<= a b))
        ((eq concept-last-size-comparison-behavior '>)
         (< b a))
        (t (error "Unknown size comparison behavior! Please stick to '=, '<=, or '>."))))

(defun concept-goto-next-relationship-block-with-attribute-count (prefix)
  "Search for relationship blocks with certain numbers of keyword
attributes summed across all containing resource blocks. See also the
previous of this command which goes (backwards) in the other direction.

By running the command `concept-set-last-attribute-count-behavior', the
user can change the behavior of this function in order to find
relationship blocks with different interesting properties. There are
three of them at the moment. They are documented in that command. These
are the same options which make sense for
`concept-set-last-relationship-size-behavior' as well."
  (interactive "P")
  (let* ((count 0)
         (size
          (if prefix
              (prefix-numeric-value prefix)
            (read-number (format "Keyword Count (%S, %S): "
                                 (symbol-name concept-last-size-comparison-behavior)
                                 concept-last-attribute-count-behavior)
                         concept-last-attribute-count))))
    (ignore-errors
      (outline-up-heading 1))
    (ignore-errors
      (outline-forward-same-level 1))
    (setq concept-last-attribute-count size)
    (setq count (concept-make-last-attribute-count))
    (while (and (not (concept-on-last-line-p))
                (not (concept-make-last-size-comparison count size))
                (not (eobp)))
      (ignore-errors
        (outline-forward-same-level 1))
      (setq count (concept-make-last-attribute-count)))
    (concept-goto-current-focus)
    (when (and (< 0 size) (concept-make-last-size-comparison count size))
      (re-search-forward "^@" nil t)
      (re-search-forward ": *$"))
    (end-of-line)))

(defun concept-goto-previous-relationship-block-with-attribute-count (prefix)
  "Search for relationship blocks with certain numbers of keyword
attributes summed across all containing resource blocks. See also the
previous of this command which goes (backwards) in the other direction.

By running the command `concept-set-last-attribute-count-behavior', the
user can change the behavior of this function in order to find
relationship blocks with different interesting properties. There are
three of them at the moment. They are documented in that command. These
are the same options which make sense for
`concept-set-last-relationship-size-behavior' as well.

When a PREFIX argument is supplied, its absolute value is used to
determine the count boundary. The global variable
`concept-last-size-comparison-behavior' determines whether '=, '<=, or
'> are used."
  (interactive "P")
  (let* ((count 0)
         (size
          (if prefix
              (abs (prefix-numeric-value prefix))
            (read-number (format "Keyword Count (%S, %S): "
                                 (symbol-name concept-last-size-comparison-behavior)
                                 concept-last-attribute-count-behavior)
                         concept-last-attribute-count))))
    (ignore-errors
      (outline-up-heading 1))
    (ignore-errors
      (outline-backward-same-level 1))
    (setq concept-last-attribute-count size)
    (setq count (concept-make-last-attribute-count))
    (while (and (not (concept-on-last-line-p))
                (not (concept-make-last-size-comparison count size))
                (not (eobp)))
      (ignore-errors
        (outline-backward-same-level 1))
      (setq count (concept-make-last-attribute-count)))
    (concept-goto-current-focus)
    (when (and (< 0 size) (concept-make-last-size-comparison count size))
      (re-search-forward "^@" nil t)
      (re-search-forward ": *$"))
    (end-of-line)))

(defun concept-goto-previous-relationship-block-of-size (prefix)
  "Search for relationship blocks with certain numbers of relationships.
This is useful for finding combinatorial relationships. See also the
next version."
  (interactive "P")
  (let* ((count 0)
         (size
          (if prefix
              (prefix-numeric-value prefix)
            (read-number (format "Relationships (%S): "
                                 (symbol-name concept-last-size-comparison-behavior))
                         concept-last-relationship-size))))
    (ignore-errors
      (outline-up-heading 1))
    (ignore-errors
      (outline-backward-same-level 1))
    (setq concept-last-relationship-size size)
    (setq count (concept-relationship-count))
    (while (and (not (concept-on-first-line-p))
                (not (concept-make-last-size-comparison count size)))
      (ignore-errors
        (outline-backward-same-level 1))
      (setq count (concept-relationship-count)))
    (concept-goto-current-focus)))

(defun concept-goto-next-dwim (prefix)
  "Go to the next thing depending on what line you are currently on."
  (interactive "P")
  (outline-show-all)
  (cond
   ((concept-on-concept-line)
    (concept-goto-next-relationship-block-of-size prefix))
   ((concept-on-relationship-line)
    (concept-goto-next-relationship-block-with-group-size prefix))
   ((concept-on-resource-line)
    (concept-goto-next-relationship-block-with-resource-count prefix))
   ((or (concept-on-attribute-line)
        (concept-on-exposition-line))
    (concept-goto-next-relationship-block-with-attribute-count prefix))))

(defun concept-goto-previous-dwim (prefix)
  "Go to the previous thing depending on what line you are currently on."
  ;; TODO: bit-rot with "P" - I'm not sure what this is even supposed to be
  ;; doing.
  (interactive "P")
  (outline-show-all)
  (cond
   ((concept-on-concept-line)
    (concept-goto-previous-relationship-block-of-size prefix))
   ((concept-on-relationship-line)
    (concept-goto-previous-relationship-block-with-group-size prefix))
   ((concept-on-resource-line)
    (concept-goto-previous-relationship-block-with-resource-count prefix))
   ((or (concept-on-attribute-line)
        (concept-on-exposition-line))
    (concept-goto-previous-relationship-block-with-attribute-count prefix))))

(defun concept-map-has-more-resources ()
  "Check if there are more resources to search through in the concept map."
  (save-excursion
    (end-of-line)
    (re-search-forward "^@ +" nil t)))

(defun concept-map-has-more-resources-matching (first-parts)
  "Check if there are more resources to search through in the concept map."
  (save-excursion
    (end-of-line)
    (re-search-forward
     (concat
      "^@ +"
      (concept--form-partial-match first-parts)) nil t)))

(defun concept-map-has-more-keywords-matching (second-parts)
  "Check if there are more keywords matching second query parts."
  (save-excursion
    (end-of-line)
    (re-search-forward
     (concat
      "^| +"
      (concept--form-partial-match second-parts)
      ": *$") nil t)))

(defun concept-map-has-more-relationships-matching (second-parts)
  "Check if there are more relationships matching second query clauses."
  (save-excursion
    (end-of-line)
    (re-search-forward
     (concat
      "^| +:"
      (concept--form-partial-match second-parts) " *$") nil t)))

(defun concept-map-has-more-data-concepts-matching (third-parts)
  "check for data concepts which match third query clauses."
  (let ((re "[^{}‘’:~ ]*"))
    (save-excursion
      (end-of-line)
      (re-search-forward
       (concat
        "^| +"
        re
        (concept--form-partial-match third-parts)
        re
        " *$") nil t))))

(defun concept-map-has-more-concept-blocks (&optional direction)
  "Check if there are more relationship blocks to search through in the concept map.
With an optional DIRECTION argument, taking a positive or negative
number, look in either the forward or backward direction."
  (when (null direction)
    (setq direction 1))
  (when (not (numberp direction))
    (setq direction 1))
  (setq direction (sign direction))
  (when (eq direction 0)
    (user-error "direction should be either a positive or negative number."))
  (save-excursion
    (end-of-line)
    (if (eq 1 direction)
        (re-search-forward "^~ +" nil t)
      (concept-goto-current-focus)
      (beginning-of-line)
      (re-search-backward "^~ +" nil t))))

(defun concept-goto-previous-concept-block ()
  "Navigate backward until the previous concept focus line"
  (interactive)
  (when (not (concept-on-focus-line))
    (ignore-errors
      (outline-up-heading 1)))
  (when (concept-map-has-more-concept-blocks -1)
    (outline-backward-same-level 1)))

(defun concept-map-has-more-attributes ()
  "Return non-nil if a later attribute line exists."
  (save-excursion
    (end-of-line)
    (re-search-forward concept-attribute-group-line-lite-regexp nil t)))

(defun concept-map-has-more-relationships ()
  "Return non-nil if a later relationship line exists."
  (save-excursion
    (end-of-line)
    (re-search-forward concept-relationship-group-line-lite-regexp nil t)))

(defun concept-get-expository-data ()
  "Get the data on the line at point."
  (when (not (derived-mode-p 'concept-mode))
    (user-error  "This function was called outside of a concept map. Aborting!"))
  (let* ((line (concept-current-line))
         (start (string-match "[{[‘]" line))
         (end   (string-match "[]}’] *$" line)))
    (save-excursion
      (substring-no-properties line (1+ start) end))))

(defun concept-get-expository-data-from-string (string)
  (let* ((start (string-match "[{[‘]" string))
         (end   (string-match "[]}’] *$" string)))
    (save-excursion
      (substring-no-properties string (1+ start) end))))

(defun concept-get-attribute-data ()
  "Get all the attribute data as a list of strings.
See also `concept-get-attribute' which gives a single string and
`concept-get-child-concepts' which does a similar operation but for
relationships.."
  (when (concept-on-attribute-line)
    (save-excursion
      (forward-line)
      (let ((data '()))
        (while (and (not (eobp))
                    (concept-on-exposition-line))
          (push (concept-get-expository-data) data)
          (forward-line))
        (nreverse data)))))

(defun concept-get-child-concepts ()
  "Get all the child concepts under a relationship as a list of strings.
See also `concept-get-attribute-data'."
  (save-excursion
    (forward-line)
    (let ((data '()))
      (while (and (not (eobp))
                  (not (concept-on-relationship-line))
                  (concept-on-data-line))
        (let* ((line (concept-current-line)))
          (unless (concept-on-blank-line)
            (let ((start 2))
              (forward-line)
              (push (string-trim (substring-no-properties line start)) data)))))
      data)))

(defun query-split (part)
  (let* ((pieces (concept--split-string-by-bare-tilde part))
         (pieces (mapcar #'string-trim pieces))
         (n (length pieces)))
    (cond
     ((= n 1) (list (nth 0 pieces) "" ""))
     ((= n 2) (list (nth 0 pieces) (nth 1 pieces) ""))
     ((= n 3) pieces)
     (t (error "Too many ~ separators in %S" part)))))

(defun keyword-query-eval (data part)
  "Test one resource query against DATA.
This fixes PART as one thing. The goal is that there should be atleast
one match for this part of the query.

If a keyword is not a match, then how do I return t for it?"
  (let ((keyword (car data))
        (resources (cadr data)))
    (unless (stringp keyword)
      (error "Expected a string: got %S" keyword))
    (unless (listp resources)
      (error "Expected a list: got %S" resources))
    (let* ((kv (query-split part))
           (keyword-pat   (nth 1 kv))
           (resource-pat  (nth 2 kv))
           (key-neg-p       (string-prefix-p "@" keyword-pat))
           (resource-neg-p  (string-prefix-p "@" resource-pat))
           (keyword-pat   (string-remove-prefix "@" keyword-pat))
           (resource-pat  (string-remove-prefix "@" resource-pat)))
      ;; If the key matches, then check if atleast one of the values
      ;; match.  In the case of a negative match, return nil
      ;; immediately.
      (and
       (let ((key-match (string-match-p keyword-pat keyword)))
         (if key-neg-p (not key-match) key-match))
       (if resource-neg-p
           (seq-every-p
            (lambda (resource)
              (not (string-match-p resource-pat resource)))
            resources)
         (seq-some
          (lambda (resource)
            (string-match-p resource-pat resource))
          resources))))))

(defun relationship-query-eval (block-name data part)
  "Test one relationship query against DATA.
This fixes PART as one thing. The goal is that there should be atleast
one match for this part of the query."
  (let ((a (car data))
        (f block-name)
        (d (cadr data)))
    (unless (stringp a)
      (error "Expected a string: got %S" a))
    (unless (listp d)
      (error "Expected a list: got %S" d))
    (let* ((kv (query-split part))
           (b  (nth 0 kv))
           (k  (nth 1 kv))
           (v  (nth 2 kv))
           (F  (string-prefix-p "@" b))
           (n  (string-prefix-p "@" k))
           (N  (string-prefix-p "@" v))
           (b  (string-remove-prefix "@" b))
           (k  (string-remove-prefix "@" k))
           (v  (string-remove-prefix "@" v)))
      (and (let ((M (string-match-p b f)))
             (if F (not M) M))
       (let ((m (string-match-p k a)))
             (if  n (not m) m))
           (seq-some
            (lambda (e)
              (let ((m (string-match-p v e)))
                (if N (not m) m)))
            d)))))

(defun concept-get-block-name ()
  "Get the block name"
  (if (or (concept-on-resource-line)
          (concept-on-focus-line))
      (save-excursion
        (beginning-of-line)
        (let* ((line  (concept-current-line))
               (start 2))
          (string-trim (substring-no-properties line start))))
    (save-excursion
      (outline-previous-heading)
      (concept-get-block-name))))

(defun resource-queries-succeeded (block-name attribute-data query-parts)
  "Simultaneously evaluate a set of regular expression queries for matches
against a resource block.

* A query gets evaluated part by part.
* Every part must succeed.
* Every part can hold a different negative pattern matching rule.
* Each of the three pattern clauses can have negative pattern matches.
* These are shared within parts.
* If all query clauses are positive and have atleast on pattern match, then return not nil.
* If some query clauses are negative and have pattern matches, then return
nil for the whole query immediately.
* If some query clauses are negative but none have matches, then return non-nil.

Let's think about some examples.

query u~a:u~q has two parts. For each part, the attribute query is
blank. It should match blocks where both question: and answer: keywords
are specified.

query d~@^pdf-page$:d~^page$ also has two parts. For each part, the
attribute query is blank. It should match blocks where page: is found
but pdf-page is not.

query d~guide~ecm has but one part. The attribute query is not blank. It
should match document blocks where there is a guide: keyword and it's
value matches the pattern ecm like: ecm3.
"
  (seq-every-p
   (lambda (part)
     (let* ((keywords  (delete-dups (mapcar #'car attribute-data)))
            (clauses   (query-split part))
            (blk-pat   (nth 0 clauses))
            (key-pat   (nth 1 clauses))
            (atr-pat   (nth 2 clauses))
            (blk-neg-p (string-prefix-p      "@" blk-pat))
            (key-neg-p (string-prefix-p      "@" key-pat))
            (atr-neg-p (string-prefix-p      "@" atr-pat))
            (blk-pat   (string-remove-prefix "@" blk-pat))
            (key-pat   (string-remove-prefix "@" key-pat))
            (atr-pat   (string-remove-prefix "@" atr-pat)))
       (and
        (not (string-match-p "\s+" blk-pat))
        (not (string-match-p "\s+" key-pat))
        (or (string-empty-p blk-pat)
            (let ((blk-match (string-match-p blk-pat block-name)))
              (if blk-neg-p  (not blk-match) blk-match)))
        (or (string-empty-p key-pat)
            (let ((keys-matched
                   (seq-some
                    (lambda (word)
                      (string-match-p key-pat word))
                    keywords)))
              (if key-neg-p (not keys-matched) keys-matched)))
        (or (string-empty-p atr-pat)
            (let ((atr-matched
                   (seq-some
                    (lambda (key-group)
                      (let ((key-attributes (nth 1 key-group))
                            (key-parent     (nth 0 key-group)))
                        (seq-some
                         (lambda (attribute)
                           ;; We shoudn't have to worry about negative
                           ;; parents since they should have failed the
                           ;; and-expression already.
                           (let ((parent-match (string-match-p key-pat key-parent))
                                 (child-match  (string-match-p atr-pat attribute)))
                             (and parent-match child-match)))
                         key-attributes)))
                    attribute-data)))
              (if atr-neg-p (not atr-matched) atr-matched))))))
   query-parts))

(defun relationship-queries-succeeded (block-name data query-parts)
  "Simultaneously evaluate a set of regular expression queries for matches
against a relationship block.

If all queries have valid pattern matches, then return non-nil. There
can be negative pattern matches."
  (seq-every-p
   (lambda (part)
     (let* ((relationships (delete-dups (mapcar #'car data)))
            (clauses   (query-split part))
            (blk-pat   (nth 0 clauses))
            (rel-pat   (nth 1 clauses))
            (dat-pat   (nth 2 clauses))
            (blk-neg-p (string-prefix-p      "@" blk-pat))
            (rel-neg-p (string-prefix-p      "@" rel-pat))
            (dat-neg-p (string-prefix-p      "@" dat-pat))
            (blk-pat   (string-remove-prefix "@" blk-pat))
            (rel-pat   (string-remove-prefix "@" rel-pat))
            (dat-pat   (string-remove-prefix "@" dat-pat)))
       (and
        (or (string-empty-p blk-pat)
            (let ((blk-match (string-match-p blk-pat block-name)))
              (if blk-neg-p  (not blk-match) blk-match)))
        (or (string-empty-p rel-pat)
            (let* ((rel-match-p (lambda (word) (string-match-p rel-pat word)))
                   (rel-matched (seq-some rel-match-p relationships)))
              (if rel-neg-p (not rel-matched) rel-matched)))
        (or (string-empty-p dat-pat)
            (let ((dat-matched
                   (seq-some
                    (lambda (rel-group)
                      (let* ((data-concepts  (nth 1 rel-group))
                             (rel-parent     (nth 0 rel-group))
                             (rel-match-p
                              (lambda (data-concept)
                                (let ((parent-match (string-match-p rel-pat rel-parent))
                                      (child-match  (string-match-p dat-pat data-concept)))
                                  (and parent-match child-match)))))
                        (seq-some rel-match-p data-concepts)))
                    data)))
              (if dat-neg-p (not dat-matched) dat-matched))))))
     query-parts))

(defun concept--at-prefixed-strings (string)
  "Detect at-prefixed strings."
  (string-match-p "^@[^@]+$" string))

(defun concept-take-positive-clause-data (take-fun parts)
  "Take the positive clause data from a query part.

Remove any regular expression anchors."
  (delete-dups
   (mapcar (lambda (x)
             (string-remove-suffix
              "$"
              (string-remove-prefix "^" x)))
           (seq-remove
            #'concept--at-prefixed-strings
            (seq-remove
             #'string-empty-p
             (mapcar take-fun parts))))))

(defun concept--count-matches (pattern str)
  (let ((count 0)
        (pos 0))
    (while (string-match pattern str pos)
      (setq count (1+ count))
      (setq pos (match-end 0)))
    count))

(defun concept--is-invalid-resource-query-p (query)
  "A query is valid if there are no spaces in the first two sections.

I am not sure about later sections."
  (or (string-empty-p query)
      (string-match-p "::"  query)
      (string-match-p "^:"  query)
      (string-match-p ":$"  query)
      (string-match-p "\s+" query)
      (string-match-p "@+:" query)
      (string-match-p "@$"  query)))

(defun concept--is-invalid-idea-query-p (query)
  "A query is valid if there are no spaces in the first two sections.

I am not sure about later sections."
  (or (string-empty-p              query)
      (string-match-p "::"         query)
      (string-match-p ";;"         query)
      (and (string-match-p ";"     query)
           (or (string-match-p ":" query)
               (string-match-p "~" query)))
      (string-match-p "^;$"        query)
      (string-match-p ":$"         query)
      (string-match-p "\s+"        query)
      (string-match-p "@+:"        query)
      (string-match-p "@+;"        query)
      (string-match-p "@$"         query)))

(defun concept--is-relationship-agnostic-idea-query-p (query)
  "Test if a search query is relationship agnostic.

These are specified using ; separators. If there is one query, then  the last character is a semi-colon."
  (and (string-match-p ";" query)
       (not (concept--is-invalid-idea-query-p query))))

(defvar search-resource-blocks-history nil
  "History for concept-search-resource-blocks command.")

(defun concept-search-resource-blocks (&optional first-match-only)
  "Search for resource blocks with certain key-value pairs.
The query syntax should look like: KEY1~VAL1:KEY2 which finds matching
resource blocks which have atleast two keys: one that matches the
pattern KEY1 and a different one which matches the pattern KEY2. For the
keys that match the pattern KEY1, check that their values have a
substring which matches the pattern VAL1. If so, then consider that
resource block a pattern match. This scans the whole concept for
matches.

Here are some example queries to illustrate solving interesting search tasks.

The query `doc~page~127:doc~guid~football' should find resources concerning
page 127 of the football guide.

Note that like `concept-search-concept-blocks' this takes a prefix
argument. When that prefix argument is `C-u' it conducts a search from
right after the current match. When that prefix argument is `C-u C-u' or
there is no prefix argument, or anything else, it starts the search from
the beginning of the buffer.
"
  (interactive)
  (when (null first-match-only)
    (setq first-match-only nil))
  (let ((query (read-string "Resource Query: " nil 'search-resource-blocks-history))
        (found-first-match nil))
    (when (concept--is-invalid-resource-query-p query)
      (error  "Invalid query syntax!"))
    (let* ((parts (split-string query ":" t))
           (first-parts
            (concept-take-positive-clause-data
             #'concept--substring-before-tilde parts))
           (second-parts
            (concept-take-positive-clause-data
             #'concept--substring-between-tildes parts))
           (matching-blocks '()))
      (save-excursion
        (if (or (null first-match-only)
                (eq first-match-only 16))
            (goto-char (point-min))
          (concept-goto-next-resource))
        (while (and (or (not first-match-only) (not found-first-match))
                    (concept-map-has-more-resources))
          (concept-goto-next-resource)
          (when first-parts
            (while (and (not (eobp))
                        (concept-map-has-more-resources)
                        (concept-map-has-more-resources-matching first-parts)
                        (concept-map-has-more-keywords-matching second-parts)
                        (or (not (concept-on-resource-line))
                            (not (concept-resource-line-matches-all first-parts))
                            (and second-parts
                                 (not (concept-resource-keywords-match-all second-parts)))))
              (concept-goto-next-resource-line-with-any-of first-parts)))
          (when (not first-parts)
            (while (and (not (eobp))
                        (concept-map-has-more-resources)
                        (concept-map-has-more-keywords-matching second-parts)
                        (or (not (concept-on-resource-line))
                            (and second-parts
                                 (not (concept-resource-keywords-match-all second-parts)))))
              (concept-goto-next-resource)))
          (save-excursion
            (save-restriction
              (concept-narrow-to-resource-block)
              (let ((block-name (concept-get-block-name))
                    (block-pt   (point-min))
                    (block-end  (point-max)))
                (unless (stringp block-name)
                  (error "Expected a string but got: %s" block-name))
                (concept-goto-next-attribute)
                (let ((attribute-data  '()))
                  (while (concept-on-attribute-line)
                    (let ((a (concept-get-attribute))
                          (d (concept-get-attribute-data)))
                      (push (list a d) attribute-data))
                    (if (concept-map-has-more-attributes)
                        (concept-goto-next-attribute)
                      (forward-line)))
                  (when (resource-queries-succeeded block-name attribute-data parts)
                    (setq found-first-match t)
                    (push
                     (cons block-pt block-name)
                     matching-blocks))))))))
      (nreverse matching-blocks))))

(defun concept--substring-before-tilde (string)
  (let ((pos (string-search "~" string)))
    (substring string 0 pos)))

(defun concept--substring-between-tildes (string)
  (let ((N (length (split-string string "~"))))
    (cond ((eq N 1) "")
          ((eq N 2) (substring string (1+ (string-search "~" string))))
          ((eq N 3)
           (let* ((before (string-search "~" string))
                  (after  (string-search "~" string (1+ before))))
             (substring string (1+ before) after)))
          (t (error "Too many ~ characters in the string!")))))

(defun concept--substring-final-clause (string)
    (let ((N (length (split-string string "~"))))
    (cond ((eq N 1) "")
          ((eq N 2) "")
          ((eq N 3)
           (let* ((before (string-search "~" string))
                  (after  (string-search "~" string (1+ before))))
             (substring string (1+ after))))
          (t (error "Too many ~ characters in the string!")))))

(defun concept--form-partial-match (items)
  (concat concept-group-name-restriction-regexp "*\\(?:"
          (mapconcat #'regexp-quote items "\\|")
          "\\)"
          concept-group-name-restriction-regexp "*"))

(defun concept-map-has-more-focus-lines-with-any-of (first-parts)
  "Check if there are more relationship blocks to search through in the concept map."
  (let ((re (concat "^~ +" (concept--form-partial-match first-parts))))
    (save-excursion
      (end-of-line)
      (re-search-forward re nil t))))

(defun concept-goto-next-focus-with-any-of (first-parts)
  "Move forward to initially promising focus lines."
  (let ((re (concat "^~ +" (concept--form-partial-match first-parts))))
    (end-of-line)
    (or
     (prog1
       (re-search-forward re nil t)
       (forward-line -1)
       (end-of-line))
     (goto-char (point-max)))))

(defun concept-goto-next-focus-with-data-like (third-parts)
  "Move forward to initially promising focus lines."
  (concept-goto-next-concept-block)
  (let ((re (concat "^| +" concept-group-name-restriction-regexp "*"
                    (concept--form-partial-match third-parts))))
    (end-of-line)
    (let ((match (re-search-forward re nil t)))
      (cond (match
             (beginning-of-line)
             (outline-previous-heading)
             (end-of-line))
            (t
             (goto-char (point-max)))))))

(defun concept-goto-next-focus-with-relationships-like (second-parts)
  "Move forward to initially promising focus lines."
  (concept-goto-next-concept-block)
  (let ((re (concat
             "^| +:" concept-group-name-restriction-regexp "*"
             (concept--form-partial-match second-parts))))
    (end-of-line)
    (let ((match (re-search-forward re nil t)))
      (cond (match
             (outline-previous-heading)
             (end-of-line))
            (t
             (goto-char (point-max)))))))

(defun concept-focus-line-matches-all (parts)
  "Look forward for multiple parts which much"
  (and (concept-on-focus-line)
       (seq-every-p
        (lambda (part)
          (save-excursion
            (beginning-of-line)
            (looking-at
             (concat "^~ +" concept-group-name-restriction-regexp "*"
                     (regexp-quote part) "[^: ]*"))))
        parts)))

(defun concept-resource-line-matches-all (parts)
  "Look forward for multiple parts which much"
  (and (concept-on-resource-line)
       (seq-every-p
        (lambda (part)
          (save-excursion
            (beginning-of-line)
            (looking-at
             (concat "^@ +" concept-group-name-restriction-regexp "*"
                     (regexp-quote part) "[^: ]*"))))
        parts)))

(defun concept-resource-keywords-match-all (second-parts)
  (when (concept-on-resource-line)
    (let ((attributes (concept-get-resource-block-attributes)))
      (seq-every-p
       (lambda (part)
         (seq-some
          (lambda (attrib) (string-match-p part attrib))
          attributes))
       second-parts))))

(defun concept-relationships-match-all (second-parts)
  (when (concept-on-focus-line)
    (let ((relationships (concept-get-concept-block-relationships)))
      (seq-every-p
       (lambda (part)
         (seq-some
          (lambda (relationship)
            (string-match-p part relationship))
          relationships))
       second-parts))))

(defun concept-data-concepts-match-all (third-parts)
  (when (concept-on-focus-line)
    (let ((data-concepts (concept-get-concept-block-data-concepts)))
      (seq-every-p
       (lambda (part)
         (seq-some
          (lambda (concept) (string-match-p part concept))
          data-concepts))
       third-parts))))

(defun concept-concepts-match-all (parts)
  "Get the focus concepts."
  (when (concept-on-focus-line)
    (let* ((focus    (concept-get-block-name))
           (data     (concept-get-concept-block-data-concepts))
           (concepts (cons focus data)))
      (seq-every-p
       (lambda (part)
         (seq-some
          (lambda (concept) (string-match-p part concept))
          concepts))
       parts))))

(defun concept-data-concepts-match-any (parts)
  "Test if any of the concepts match this stuff.
This is used to do things."
  (when (concept-on-focus-line)
    (let ((data-concepts (concept-get-concept-block-data-concepts)))
      (seq-some
       (lambda (part)
         (seq-some
          (lambda (concept) (string-match-p part concept))
          data-concepts))
       parts))))

(defun concept-concepts-match-any (parts)
  "Test if any of the concepts match this stuff.

This is used to do things."
  (when (concept-on-focus-line)
    (let* ((data  (concept-get-concept-block-data-concepts))
           (focus (concept-get-block-name))
           (concepts (cons focus data)))
      (seq-some
       (lambda (part)
         (seq-some
          (lambda (concept) (string-match-p part concept))
          concepts))
       parts))))

(defun concept--take-negative-idea-parts (parts)
  "Keep only the negative query parts and make them positive.

This is used to perform relationship agnostic idea queries."
  (mapcar
   (lambda (part) (string-remove-prefix "@" part))
   (seq-filter
    (lambda (part) (string-prefix-p "@" part)) parts)))

(defun concept--take-positive-idea-parts (parts)
  "Keep only the positive query parts.

This is used to perform relationship agnostic idea queries."
  (seq-filter
   (lambda (part) (not (string-prefix-p "@" part))) parts))

(defun concept-relationship-agnostic-idea-matches-p (query)
  "Perform a relationship agnostic idea search."
  (save-excursion
    (concept-goto-current-focus)
    (let ((parts (string-split query ";" t)))
    (if (not (string-match-p "@" query))
        (concept-concepts-match-all parts)
      (let ((neg (concept--take-negative-idea-parts parts))
            (pos (concept--take-positive-idea-parts parts)))
        (and (or (eq (length neg) 0)
                 (not (concept-concepts-match-any neg)))
             (or (eq (length pos) 0)
                 (concept-concepts-match-all pos))))))))

(defvar search-concept-blocks-history nil
  "History for concept-search-concept-blocks command.")

(defun concept-search-concept-blocks (&optional first-match-only)
  "Search for concept blocks with certain relationships or combinations of concepts.
With FIRST-MATCH-ONLY, return immediately after the first
match. Depending on the value of FIRST-MATCH-ONLY, start from either the
beginning of the buffer or the next idea after previous match.

For searching relationships, the query syntax should look like:
`CON1~REL1~CON2:~REL2~CON3:CON4~REL3:CON5' which finds matching resource
blocks which have atleast 5 concept name fragments and three
relationships. For the relevant concepts and relationships, check that
their values have matching substrings corresponding to each part of the
query. If so, then consider that concept block a pattern match. This
scans the whole concept for matches.

Here are some example queries to illustrate the solving interesting
search tasks.

The query `~incl~portion:~incl~part' should match concept blocks where
both portion and part are present simultaneously as part of
data concepts.

The query `~in~val' should match concept blocks where val is found in a
data concept and the relationship should have in.

The query `~in~par:~in~val' matches ideas with partial and fully data concepts.

The query `@ammu~~@ammu' matches all ideas that are not about ammunition
at all. This negative match can be quite slow for large concept maps
since the logic has to traverse each idea in turn.

The query `amm~~@amm' should match:

~ hammers
| :include
| mallets

But it should fail to match the query below (because of claw-hammers):

~ hammers
| :include
| claw-hammers
| mallets

The query `^variables$~in~env' should match ideas like:

~ variables
| :include
| environment-variables

For just searching through combinations of concepts we use `\;' as a separator instead.

The query `@amm\;' matches all query blocks with no amm anywhere inside them.

The query `old\;new' matches all query blocks involving matches for both old and new.

The query `old\;@new' matches all query blocks with old but not new terms.
"
  (interactive)
  (when (null first-match-only)
    (setq first-match-only nil))
  (let ((query (read-string  "Idea Query: " nil 'search-concept-blocks-history))
        (matching-blocks '())
        (found-first-match nil))
    (when (concept--is-invalid-idea-query-p query)
      (error "Invalid idea query syntax!"))
    (if (concept--is-relationship-agnostic-idea-query-p query)
        (save-excursion
          (if (or (null first-match-only)
                  (eq first-match-only 16))
              (goto-char (point-min))
            (concept-goto-next-focus))
          (while (and (or (not first-match-only)
                          (not found-first-match))
                      (concept-map-has-more-concept-blocks))
            (re-search-forward "^~" nil t)
            (let ((block-name (concept-get-block-name))
                  (block-pt   (line-beginning-position)))
              (when (concept-relationship-agnostic-idea-matches-p query)
                (setq found-first-match t)
                (push (cons block-pt block-name) matching-blocks)))
            (end-of-line)))
      (let* ((parts (split-string query ":" t))
             (first-parts
              (concept-take-positive-clause-data
               #'concept--substring-before-tilde parts))
             (second-parts
              (concept-take-positive-clause-data
               #'concept--substring-between-tildes parts))
             (third-parts
              (concept-take-positive-clause-data
               #'concept--substring-final-clause parts)))
        (save-excursion
          (if (or (null first-match-only)
                  (eq first-match-only 16))
              (goto-char (point-min))
            (concept-goto-next-focus))
          (while (and (or (not first-match-only)
                          (not found-first-match))
                      (concept-map-has-more-concept-blocks))
            (re-search-forward "^~" nil t)
            (if (or first-parts second-parts third-parts)
                (while (and (not (eobp))
                            (concept-map-has-more-concept-blocks)
                            (or (and first-parts
                                     (not (concept-focus-line-matches-all first-parts)))
                                (and second-parts
                                     (not (concept-relationships-match-all second-parts)))
                                (and third-parts
                                     (not (concept-data-concepts-match-all third-parts)))))
                  (cond (third-parts
                         (concept-goto-next-focus-with-data-like third-parts))
                        (first-parts
                         (concept-goto-next-focus-with-any-of first-parts))
                        (second-parts
                         (concept-goto-next-focus-with-relationships-like second-parts))))
              (while (and (not (eobp))
                          (concept-map-has-more-concept-blocks)
                          (not (concept-on-focus-line)))
                (concept-goto-next-concept-block)))
            (when (not (eobp))
              (save-restriction
                (concept-narrow-to-concept-block)
                (let ((block-name (concept-get-block-name))
                      (block-pt   (point-min))
                      (block-end  (point-max)))
                  (concept-goto-next-relationship)
                  (let ((relationship-data '()))
                    (while (concept-on-relationship-line)
                      (let ((r (concept-get-relationship))
                            (c (concept-get-child-concepts)))
                        (push (list r c) relationship-data))
                      (if (concept-map-has-more-relationships)
                          (concept-goto-next-relationship)
                        (forward-line)))
                    (when (relationship-queries-succeeded
                           block-name relationship-data parts)
                      (setq found-first-match t)
                      (push (cons block-pt block-name) matching-blocks))))))))))
    (nreverse matching-blocks)))

(put 'narrow-to-region 'disabled nil)

(defun concept-search-consult-resource-blocks ()
  "Pick a resource block with buffer preview."
  ;; TODO: This doesn't seem to be used!
  (interactive)
  (let* ((matches (concept-search-resource-blocks))
         (cands (mapcar #'car matches))
         (pos (consult--read
               cands
               :prompt "Resource block: "
               :sort nil
               :require-match t
               :state (consult--jump-state))))
    (when pos
      (goto-char pos)
      (save-restriction
        (widen)
        (concept-narrow-to-resource-block)))))

(defvar concept-consult--preview-overlay nil
  "This variable helps highlight the line during the consult search")

(defface concept-consult-preview-line
  '((t (:inherit highlight :extend t)))
  "Face for the currently previewed line in consult previews.")

(defun concept--show-preview-line (pos)
  (when (overlayp concept-consult--preview-overlay)
    (delete-overlay concept-consult--preview-overlay))
  (save-excursion
    (goto-char pos)
    (recenter)
    (let ((beg (line-beginning-position))
          (end (min (point-max)
                    (1+ (line-end-position)))))
      (setq concept-consult--preview-overlay
            (make-overlay beg end))
      (overlay-put concept-consult--preview-overlay
                   'face 'concept-consult-preview-line)
      (overlay-put concept-consult--preview-overlay 'priority 999))))

(defun concept-consult-search-resource-blocks (arg)
  "Browse matching resource blocks with buffer preview."
  (interactive "P")
  (unless (require 'concept nil t)
    (user-error concept--consult-uninstalled-message))
  (let ((buf (current-buffer))
        (found-first-match nil))
    (unwind-protect
        (let* ((matches (concept-search-resource-blocks arg))
               (alist (mapcar (lambda (m)
                                (cons (format "@ %s at position %d" (cdr m) (car m))
                                      (car m)))
                              matches))
               (choice
                (consult--read
                 (mapcar #'car alist)
                 :prompt "Resource block: "
                 :sort nil
                 :require-match t
                 :state (lambda (action cand)
                          (when (eq action 'preview)
                            (when-let* ((pos (cdr (assoc cand alist))))
                              (with-current-buffer buf
                                (goto-char pos)
                                (concept--show-preview-line pos))))))))
          (when-let* ((pos (cdr (assoc choice alist))))
            (with-current-buffer buf
              (goto-char pos)
              (save-restriction
                (widen)
                (concept-narrow-to-resource-block)))))
      (with-current-buffer buf
        (when (overlayp concept-consult--preview-overlay)
          (delete-overlay concept-consult--preview-overlay)
          (setq concept-consult--preview-overlay nil))))))

(defvar concept--consult-uninstalled-message
  "Please install the `consult' package from ELPA first!"
  "Error message indicating that this command needs consult.")

(defun concept-consult-search-concept-blocks (arg)
  "Browse matching concept blocks with buffer preview."
  (interactive "P")
  (unless (require 'consult nil t)
    (user-error concept--consult-uninstalled-message))
  (let ((buf (current-buffer)))
    (unwind-protect
        (let* ((matches (concept-search-concept-blocks arg))
               (alist (mapcar (lambda (m)
                                (cons (format "~ %s at position %d" (cdr m) (car m))
                                      (car m)))
                              matches))
               (choice
                (consult--read
                 (mapcar #'car alist)
                 :prompt "Concept block: "
                 :sort nil
                 :require-match t
                 :state (lambda (action cand)
                          (when (eq action 'preview)
                            (when-let* ((pos (cdr (assoc cand alist))))
                              (with-current-buffer buf
                                (goto-char pos)
                                (concept--show-preview-line pos))))))))
          (when-let* ((pos (cdr (assoc choice alist))))
            (with-current-buffer buf
              (goto-char pos)
              (save-restriction
                (widen)
                (concept-narrow-to-concept-block)))))
      (with-current-buffer buf
        (when (overlayp concept-consult--preview-overlay)
          (delete-overlay concept-consult--preview-overlay)
          (setq concept-consult--preview-overlay nil))))))

(defun concept-copy-resource-at-point ()
  (interactive)
  (when (concept-in-resource-block)
    (save-restriction
      (concept-goto-last-resource-or-stay)
      (beginning-of-line)
      (let ((beg (point)))
        (outline-end-of-subtree)
        (let ((end (point)))
          (kill-new (buffer-substring beg end))
          (when (called-interactively-p 'interactive)
            (message "Resource copied to kill ring")))))))

(defun concept-copy-all-resources ()
  "Copy all the resource blocks into the kill ring."
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (while (concept-map-has-more-resources)
      (concept-goto-next-resource)
      (concept-copy-resource-at-point))))

(defun concept-copy-idea-at-point ()
  "Copy all the idea blocks into the kill ring."
  (interactive)
  (save-restriction
    (ignore-errors
      (outline-up-heading 1))
    (beginning-of-line)
    (let ((beg (point)))
      (outline-end-of-subtree)
      (let ((end (point)))
        (kill-new (buffer-substring beg end))
        (when (called-interactively-p 'interactive)
          (message "Idea copied to kill ring"))))))

(defun concept-copy-all-ideas ()
  "Copy all the ideas in the buffer.
This is used for completion tasks such as yanking from ideas."
  ;; TODO: why is this a command?
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (while (concept-map-has-more-concept-blocks)
      (concept-goto-next-concept-block)
      (concept-copy-idea-at-point))))

(defun concept--bare-integer-p (segment)
  "Non-nil if SEGMENT is an unpadded decimal integer."
  (string-match-p "\\`[1-9][0-9]*\\'" segment))

(defun concept--number-token-p (segment)
  "Non-nil if SEGMENT denotes a number in any supported notation."
  (or (string-match-p "\\`[0-9]+\\(?:st\\|nd\\|rd\\|th\\)?\\'" segment)
      (ignore-errors (concept-roman-to-number segment))
      (ignore-errors (concept-english-to-number segment))
      (ignore-errors (concept-ordinal-english-to-english segment))))

(defun concept--single-letter-p (segment)
  "Non-nil if SEGMENT is a single letter."
  (string-match-p "\\`[[:alpha:]]\\'" segment))

(defun concept--only-numeric-segment-p (prefixes position)
  "Non-nil if the varying POSITION is the only numeric segment in PREFIXES."
  (seq-every-p
   (lambda (prefix)
     (let ((parts (split-string prefix "-")))
       (seq-every-p (lambda (i)
                      (or (= i position)
                          (not (concept--number-token-p (nth i parts)))))
                    (number-sequence 0 (1- (length parts))))))
   prefixes))

(defun concept--varying-order-keys (varying)
  "Return numeric sort keys for VARYING, or nil if not uniformly orderable."
  (cond
    ((seq-every-p (lambda (s) (ignore-errors (concept-roman-to-number s))) varying)
     (mapcar #'concept-roman-to-number varying))
    ((seq-every-p (lambda (s) (string-match-p "\\`[0-9]+\\'" s)) varying)
     (mapcar #'string-to-number varying))
    ((seq-every-p (lambda (s) (ignore-errors (concept-english-to-number s))) varying)
     (mapcar #'concept-english-to-number varying))
    ((seq-every-p #'concept--single-letter-p varying)
     (mapcar #'aref varying))
    (t nil)))

(defun concept--intrinsic-class (segments)
  "Classify intrinsic SEGMENTS by case, or `intrinsic-number' if digits appear."
  (cond
    ((seq-some (lambda (s) (string-match-p "[0-9]" s)) segments) 'intrinsic-number)
    ((seq-every-p (lambda (s) (string-match-p "\\`[a-z]+\\'" s)) segments) 'intrinsic-lower)
    ((seq-every-p (lambda (s) (string-match-p "\\`[A-Za-z]+\\'" s)) segments) 'intrinsic-upper)
    (t 'intrinsic-other)))

(defun concept--extrinsic-order-class (prefixes position)
  "Return `extrinsic-sequence' if PREFIXES first appear in sorted order."
  (let* ((varying (mapcar (lambda (p) (nth position (split-string p "-"))) prefixes))
         (keys (concept--varying-order-keys varying)))
    (if (and keys (equal keys (sort (copy-sequence keys) #'<)))
        'extrinsic-sequence
      'extrinsic-class)))

(defun concept--classify-varying (prefixes position varying)
  "Classify a group whose single varying POSITION holds VARYING segments."
  (cond
    ((seq-every-p #'concept--number-token-p varying)
     (if (and (seq-every-p #'concept--bare-integer-p varying)
              (concept--only-numeric-segment-p prefixes position))
         'quantitative-extrinsic
       (concept--extrinsic-order-class prefixes position)))
    ((seq-every-p #'concept--single-letter-p varying)
     (concept--extrinsic-order-class prefixes position))
    (t (concept--intrinsic-class varying))))

(defun concept--classify-group-uncached (prefixes)
  "Return the class symbol of category group PREFIXES."
  (let ((positions (concept--varying-positions prefixes))
        (seglens (mapcar (lambda (p) (length (split-string p "-"))) prefixes)))
    (cond
      ((and (concept--unique-p seglens) (= (length positions) 1))
       (concept--classify-varying
        prefixes (car positions)
        (mapcar (lambda (p) (nth (car positions) (split-string p "-"))) prefixes)))
      ;; Multiple varying positions or ragged shapes: classify by the
      ;; case of every segment that varies.
      (t (concept--intrinsic-class
          (apply #'append
                 (mapcar (lambda (pos)
                           (mapcar (lambda (p) (nth pos (split-string p "-"))) prefixes))
                         positions)))))))

(defvar concept--group-class-cache (make-hash-table :test 'equal)
  "Cache of category-group class, keyed by order-independent prefix key.
No invalidation needed: a key always maps to the same prefix set, so the
class it implies never changes.")

(defun concept--classify-group (prefixes)
  "Return the class symbol of category group PREFIXES, with caching."
  (let ((key (concept--category-group-key prefixes)))
    (or (gethash key concept--group-class-cache)
        (puthash key (concept--classify-group-uncached prefixes)
                 concept--group-class-cache))))

(defconst concept--class-labels
  '((intrinsic-lower        . "1-intrinsic-lower")
    (intrinsic-upper        . "2-intrinsic-upper")
    (intrinsic-number       . "2-intrinsic-number")
    (intrinsic-other        . "2-intrinsic-other")
    (extrinsic-class        . "3-extrinsic-class")
    (extrinsic-sequence     . "4-extrinsic-sequence")
    (quantitative-extrinsic . "5-quantitative-extrinsic"))
  "Digit-prefixed display labels for category classes.")

(defconst concept--digit-classes
  '((1 . (intrinsic-lower))
    (2 . (intrinsic-upper intrinsic-number intrinsic-other))
    (3 . (extrinsic-class))
    (4 . (extrinsic-sequence))
    (5 . (quantitative-extrinsic)))
  "Prefix-arg digit to class set.")

(defun concept--classes-for-arg (arg)
  "Return the list of class symbols selected by numeric prefix ARG."
  (let ((digits (and (integerp arg)
                     (mapcar #'string-to-number
                             (split-string (number-to-string arg) "" t)))))
    (if (or (null digits)
            (> (length digits) 3)
            (seq-some (lambda (d) (or (< d 1) (> d 5))) digits))
        (apply #'append (mapcar #'cdr concept--digit-classes))
      (apply #'append
             (mapcar (lambda (d) (cdr (assq d concept--digit-classes)))
                     (delete-dups digits))))))

(defun concept--unique-p (list)
  (= (length list) (length (delete-dups (copy-sequence list)))))

(defun concept-relationship-group-is-category-group ()
 (and (concept-on-relationship-line)
      (< 1 (concept-relationship-group-concept-count)) ; 2 or more categories
      (let ((focus (concept-current-focus))
            (concepts (concept-get-child-concepts)))
       (and (seq-every-p
             (lambda (concept)
               (and (string-suffix-p focus concept)
                    (string-match-p
                     (format "^\\([a-z]+-\\|[A-Z]+-\\)+%s$" focus)
                     concept)))
             concepts)
            (concept--unique-p concepts)))))

(defun concept-category-group-prefixes ()
  "If the current relationship group is a category group, return its prefixes.
A prefix is the part of a child concept preceding the `-FOCUS' suffix."
  (when (concept-relationship-group-is-category-group)
    (let* ((focus  (concept-current-focus))
           (suffix (concat "-" focus)))
      (mapcar (lambda (concept)
                (substring concept 0 (- (length concept) (length suffix))))
              (concept-get-child-concepts)))))

(defun concept--sorted-category-groups ()
  "Shared interface: return (PREFIXES . COUNT) cells in deterministic order."
  (mapcar (lambda (rec)
            (cons (plist-get rec :prefixes)   ; NOT (car rec) — rec is a plist
                  (plist-get rec :count)))
          (concept--collect-category-groups)))

(defun concept--include-line-position ()
  "Position of the `:include' line in the current focus block, or nil."
  (save-excursion
    (when (re-search-backward "^~ " nil t)
      (let ((block-end (save-excursion
                         (forward-line 1)
                         (if (re-search-forward "^~ " nil t)
                             (match-beginning 0)
                           (point-max)))))
        (when (re-search-forward "^| :include\\_>" block-end t)
          (match-beginning 0))))))

(defun concept--category-group-key (prefixes)
  "Order-independent key for PREFIXES, so reorderings map to one group."
  (mapconcat #'identity (sort (copy-sequence prefixes) #'string<) "\0"))

(defun concept--collect-category-groups ()
  "Scan the buffer for category groups.
Visits each focus block with `concept-goto-next-focus', hopping onto the
block's `:include' line to test it (the predicate requires that position)."
  (let ((ht (make-hash-table :test 'equal))
        (counter 0)
        (blocks 0))
    (save-excursion
      (concept--goto-first-heading)
      (let ((last-point -1))
        (while (and (concept-map-has-more-concept-blocks)
                    (> (point) last-point))          ; belt-and-suspenders
          (setq last-point (point)
                blocks (1+ blocks))
          (when (zerop (mod blocks 250))
            (message "Scanning concept map... %d blocks" blocks))
          (when-let* ((inc (concept--include-line-position)))
            (save-excursion
              (goto-char inc)
              (when-let* ((prefixes (concept-category-group-prefixes)))
                (let ((key (concept--category-group-key prefixes)))
                  (if-let* ((rec (gethash key ht)))
                      (plist-put rec :count (1+ (plist-get rec :count)))
                    (puthash key (list :prefixes prefixes :count 1 :order counter) ht)
                    (setq counter (1+ counter)))))))
          (concept-goto-next-focus))))
    (message "Scanned %d blocks; %d distinct category groups" blocks counter)
    (let ((result nil))
      (maphash (lambda (_key rec) (push rec result)) ht)
      (sort result
            (lambda (a b)
              (let ((ca (plist-get a :count)) (cb (plist-get b :count))
                    (la (length (plist-get a :prefixes)))
                    (lb (length (plist-get b :prefixes))))
                (cond ((/= ca cb) (> ca cb))
                      ((/= la lb) (< la lb))
                      (t (< (plist-get a :order) (plist-get b :order))))))))))

(defun concept--category-debug-scan ()
  "Temporary: dump what the collector sees at each block."
  (interactive)
  (let ((lines nil) (n 0) (cat 0) (last-point -1))
    (save-excursion
      (concept--goto-first-heading)
      (while (and (concept-map-has-more-concept-blocks)
                  (> (point) last-point))
        (setq last-point (point) n (1+ n))
        (let* ((heading (buffer-substring-no-properties
                         (line-beginning-position) (line-end-position)))
               (inc (ignore-errors (concept--include-line-position)))
               (prefixes (when inc
                           (save-excursion
                             (goto-char inc)
                             (ignore-errors (concept-category-group-prefixes))))))
          (when prefixes (setq cat (1+ cat)))
          (push (format "#%d pt=%d heading=%S inc=%S prefixes=%S"
                        n last-point heading inc prefixes)
                lines))
        (concept-goto-next-focus)))
    (with-current-buffer (get-buffer-create "*concept-scan-debug*")
      (erase-buffer)
      (insert (format "visited %d blocks; %d category groups\n\n" n cat))
      (dolist (l (nreverse lines)) (insert l "\n"))
      (goto-char (point-min)))
    (pop-to-buffer "*concept-scan-debug*")))

(defun concept--category-debug-probe ()
  "Temporary: probe helper contracts at the first block."
  (interactive)
  (save-excursion
    (concept--goto-first-heading)
    (let ((p0 (point)))
      (message "heading: pt=%d line=%S" p0
               (buffer-substring-no-properties (line-beginning-position)
                                               (line-end-position)))
      (when (re-search-forward "^|" nil t)
        (message "on |: pt=%d line=%S on-rel=%S cnt=%S kids=%S cat=%S"
                 (point)
                 (buffer-substring-no-properties (line-beginning-position)
                                                 (line-end-position))
                 (ignore-errors (concept-on-relationship-line))
                 (ignore-errors (concept-relationship-group-concept-count))
                 (ignore-errors (concept-get-child-concepts))
                 (ignore-errors (concept-relationship-group-is-category-group))))
      (goto-char p0)
      (concept-next-focus)
      (message "after next-focus: pt=%d (was %d) has-more=%S"
               (point) p0
               (ignore-errors (concept-map-has-more-concept-blocks))))))

(defun concept--category-debug-collect ()
  "Temporary: list collected category groups only, no classification."
  (interactive)
  (let ((n 0))
    (dolist (cell (concept--sorted-category-groups))
      (message "%3d  %s" (cdr cell) (mapconcat #'identity (car cell) " / "))
      (setq n (1+ n)))
    (message "%d distinct groups" n)))

(defun concept--varying-positions (prefixes)
  "Return segment positions at which PREFIXES differ."
  (let* ((segs (mapcar (lambda (p) (split-string p "-")) prefixes))
         (n (apply #'min (mapcar #'length segs)))
         (positions nil))
    (dotimes (i n)
      (unless (concept--unique-p (mapcar (lambda (s) (nth i s)) segs))
        (push i positions)))
    (nreverse positions)))

(defun concept--unique-p (list)
  (= (length list) (length (delete-dups (copy-sequence list)))))

(defun concept-relationship-group-is-category-group ()
  "Non-nil if the current relationship group looks like a category group.
That is: two or more distinct child concepts, each of the form
PREFIX-FOCUS, where FOCUS is the current focus concept."
  (and (concept-on-relationship-line)
       (< 1 (concept-relationship-group-concept-count))
       (let ((focus (concept-current-focus))
             (concepts (concept-get-child-concepts)))
         (and (seq-every-p
               (lambda (concept)
                 (and (string-suffix-p focus concept)
                      (string-match-p
                       (format "\\`\\(?:[a-z]+-\\|[A-Z]+-\\)+%s\\'"
                               (regexp-quote focus))
                       concept)))
               concepts)
              (concept--unique-p concepts)))))

(defun concept-category-group-prefixes ()
  "If the current relationship group is a category group, return its prefixes.
A prefix is the part of a child concept preceding the `-FOCUS' suffix."
  (when (concept-relationship-group-is-category-group)
    (let* ((focus  (concept-current-focus))
           (suffix (concat "-" focus)))
      (mapcar (lambda (concept)
                (substring concept 0 (- (length concept) (length suffix))))
              (concept-get-child-concepts)))))

(defun concept--category-group-key (prefixes)
  "Order-independent key for PREFIXES, so reorderings map to one group."
  (mapconcat #'identity (sort (copy-sequence prefixes) #'string<) "\0"))

(defun concept--sorted-category-groups ()
  "Shared interface: return (PREFIXES . COUNT) cells in deterministic order."
  (mapcar (lambda (rec)
            (cons (plist-get rec :prefixes) (plist-get rec :count)))
          (concept--collect-category-groups)))

(defun concept--category-annotation (prefixes count total)
  "Annotation string for a category group, with a truncated percentage."
  (format "  categories: (%s) statistics: (%d of %d giving %d%%)"
          (mapconcat #'identity prefixes " / ")
          count total
          (if (zerop total) 0 (truncate (* 100.0 count) total))))

(defun concept--include-insertion-point ()
  "Return a marker at the end of the enclosing `:include' line."
  (let ((focus-pos (save-excursion
                     (when (re-search-backward "^~ " nil t) (point)))))
    (unless focus-pos (user-error "Not inside a concept relationship block"))
    (save-excursion
      (goto-char focus-pos)
      (let ((block-end (save-excursion
                         (forward-line 1)
                         (if (re-search-forward "^~ " nil t)
                             (match-beginning 0)
                           (point-max)))))
        (unless (re-search-forward "^| :include\\_>" block-end t)
          (user-error "No :include line in this block"))
        (copy-marker (line-end-position))))))

(defun concept--realize-category-lines (text)
  "Return TEXT with each line prefixed by `| ', ready for insertion."
  (mapconcat (lambda (line) (concat "| " line))
             (split-string text "\n")
             "\n"))

(defun concept--placeholder-end (pos)
  "If the line following POS is a bare `| ' relationship line, return a
marker at its end; otherwise nil."
  (save-excursion
    (goto-char pos)
    (forward-line 1)
    (when (looking-at "[ \t]*|[ \t]*$")
      (copy-marker (line-end-position)))))

(defun concept--apply-category-lines (insert-pos placeholder-end text)
  "Insert TEXT (already `| '-prefixed) after INSERT-POS.
If PLACEHOLDER-END is non-nil, consume the placeholder line instead."
  (goto-char insert-pos)
  (when placeholder-end
    (delete-region insert-pos placeholder-end))
  (insert "\n" text))

(defun concept--category-preview (cand insert-pos placeholder-end)
  "Show or clear the category preview at the insertion site.
CAND nil clears any existing preview."
  (let ((buf (marker-buffer insert-pos)))
    (when (buffer-live-p buf)
      (with-current-buffer buf
        (dolist (ov (overlays-in (point-min) (point-max)))
          (when (overlay-get ov 'concept-category-preview)
            (delete-overlay ov)))
        (when cand
          (let* ((start (marker-position insert-pos))
                 (end (if placeholder-end
                          (marker-position placeholder-end)
                        start))
                 (ov (make-overlay start end))
                 (text (concat "\n" (concept--realize-category-lines cand))))
            (overlay-put ov 'concept-category-preview t)
            (if placeholder-end
                (overlay-put ov 'display text)
              (overlay-put ov 'after-string text))))))))

(defun concept-consult-yank-from-categories (&optional arg)
  "Offer category-prefixed idea lines from prefixes found across the buffer.
With no prefix argument, offer every category group.  With a numeric
prefix argument (C-1, C-12, C-1314, ...), offer only the groups whose
class is selected by the digits."
  (interactive "P")
  (unless (require 'consult nil t)
    (user-error concept--consult-uninstalled-message))
  (let* ((classes (concept--classes-for-arg arg))
         (focus   (concept-current-focus))
         (all     (concept--sorted-category-groups))
         (total   (apply #'+ (mapcar #'cdr all)))
         (groups  (seq-filter
                   (lambda (cell)
                     (memq (concept--classify-group (car cell)) classes))
                   all)))
    (unless focus  (user-error "Not inside a concept relationship block"))
    (unless groups (user-error "No category groups match that selection"))
    (let* ((completion-ignore-case t)
           (info  (make-hash-table :test 'equal))
           (insert-pos (concept--include-insertion-point))
           (placeholder-end (concept--placeholder-end insert-pos))
           (candidates
            (mapcar (lambda (cell)
                      (let ((text (mapconcat (lambda (p) (concat p "-" focus))
                                             (car cell) "\n")))
                        (puthash text cell info)
                        text))
                    groups))
           (string
            (consult--read
             candidates
             :prompt "Category group: "
             :require-match t
             :sort nil
             :group (lambda (cand &optional transform)
                      (if transform
                          cand
                        (let* ((cell (gethash cand info))
                               (class (concept--classify-group (car cell))))
                          (or (cdr (assq class concept--class-labels))
                              (symbol-name class)))))
             :annotate (lambda (cand)
                         (let ((cell (gethash cand info)))
                           (concept--category-annotation
                            (car cell) (cdr cell) total)))
             :state (lambda (action cand)
                      (concept--category-preview
                       (if (eq action 'preview) cand nil)
                       insert-pos placeholder-end)))))
      (when string
        (let ((buf (marker-buffer insert-pos)))
          (when (buffer-live-p buf)
            (with-current-buffer buf
              (goto-char insert-pos)
              (push-mark)
              (concept--apply-category-lines
               insert-pos placeholder-end
               (concept--realize-category-lines string))
              (setq this-command 'yank))))))))

(defvar concept--adjacent-last-search-spec nil
  "Last spec string used by `concept-search-adjacent-lines'.")

(defun concept--adjacent-line-matches-p (pattern)
  "Return non-nil if current line contains literal PATTERN."
  (let ((line (buffer-substring-no-properties
               (line-beginning-position) (line-end-position))))
    (string-match-p (regexp-quote pattern) line)))

(defun concept--adjacent-constraint-satisfied-p (pattern neg)
  "Return non-nil if PATTERN's constraint holds on current line.
If NEG is non-nil, the pattern must NOT appear; else it must."
  (if neg
      (not (concept--adjacent-line-matches-p pattern))
    (concept--adjacent-line-matches-p pattern)))

(defun concept--adjacent-match-unordered (patterns negs indices)
  "Backtrack matching remaining constraints (by INDICES) on consecutive lines."
  (if (null indices)
      t
    (and (not (eobp))
         (seq-some (lambda (i)
                     (when (concept--adjacent-constraint-satisfied-p
                            (nth i patterns) (nth i negs))
                       (save-excursion
                         (forward-line 1)
                         (concept--adjacent-match-unordered
                          patterns negs
                          (seq-remove (lambda (j) (= j i)) indices)))))
                   indices))))

(defun concept--adjacent-match-p (patterns negs)
  "Return non-nil if current line starts a block matching PATTERNS.
Lines may match in any order; NEQS entries mark negations."
  (concept--adjacent-match-unordered
   patterns negs (number-sequence 0 (1- (length patterns)))))

(defun concept--adjacent-search-start (patterns negs)
  "Start position for an adjacent-lines search given point's context.
If the current line begins a match, return the line after it;
otherwise return `point-min'."
  (save-excursion
    (if (concept--adjacent-match-p patterns negs)
        (progn (forward-line 1) (point))
      (point-min))))

(defun concept--adjacent-search (patterns negs)
  "Search for consecutive lines matching PATTERNS (with negations NEQS).
Returns a cons (START . END) of the matched block, or nil."
  (unless (= (length patterns) (length negs))
    (error "PATTERNS and NEGS must have the same length"))
  (let ((start (concept--adjacent-search-start patterns negs)))
    (unless (integer-or-marker-p start)
      (error "Start position must be an integer or marker, got %S" start))
    (goto-char start))
  (let (found)
    (while (and (not found) (not (eobp)))
      (let ((block-start (point))
            (matched (save-excursion
                       (concept--adjacent-match-p patterns negs))))
        (if matched
            (setq found (cons block-start
                              (save-excursion
                                (goto-char block-start)
                                (forward-line (length patterns))
                                (point))))
          (forward-line 1))))
    found))

(defun concept--adjacent-parse-spec (spec)
  "Parse SPEC like \"foo;bar;@baz\" into (PATTERNS NEGS)."
  (let (patterns negs)
    (dolist (part (split-string spec ";" t))
      (if (string-prefix-p "@" part)
          (progn (push (substring part 1) patterns)
                 (push t negs))
        (push part patterns)
        (push nil negs)))
    (list (nreverse patterns) (nreverse negs))))

(defun concept--adjacent-pulse (start end)
  "Pulse the region between START and END."
  (when (fboundp 'pulse-momentary-highlight-region)
    (pulse-momentary-highlight-region start end)))

;;;###autoload
(defun concept-search-adjacent-lines (spec)
  "Prompt for SPEC like \"foo;bar;@baz\" and search adjacent lines.
SPEC defaults to the previous query.  Matching is always literal
substring matching, and the lines may match in any order.  A
leading `@' marks a negation, meaning that substring must NOT
appear on its line.  The matched block is pulsed."
  (interactive
   (list (read-string "Search spec (semi-colon-separated, @ = negation): "
                      (and concept--adjacent-last-search-spec
                           (cons concept--adjacent-last-search-spec 0)))))
  (setq concept--adjacent-last-search-spec spec)
  (let* ((parsed (concept--adjacent-parse-spec spec))
         (patterns (car parsed))
         (negs (cadr parsed))
         (block (concept--adjacent-search patterns negs)))
    (if block
        (let ((start (car block)) (end (cdr block)))
          (goto-char start)
          (concept--adjacent-pulse start end)
          (message "Found at line %d" (line-number-at-pos start)))
      (message "No match for %S" spec))))

(defun concept-consult-yank-from-resources (string &optional arg)
  "Like `consult-yank-from-kill-ring', but uses a temporary kill-ring.
It copies the current kill-ring, clears it, fills it with buffer
resource data, runs the yank logic, then restores the original
kill-ring."
  (interactive (list nil current-prefix-arg))
  (unless (require 'consult nil t)
    (user-error concept--consult-uninstalled-message))
  (let ((saved-kill-ring              (copy-sequence kill-ring))
        (saved-kill-ring-yank-pointer kill-ring-yank-pointer)
        (saved-yank-window-start      yank-window-start)
        (saved-this-command           this-command)
        (completion-ignore-case       t)
        (completion-styles '(orderless basic))
        (vertico-sort-override-function #'vertico-sort-length-alpha)
        (kill-ring-max                9999))
    (outline-end-of-subtree)
    (unless (looking-at-p "^[:space:]*$")
      (newline))
    (unwind-protect
        (progn
          (setq kill-ring nil
                kill-ring-yank-pointer nil)
          (concept-copy-all-resources)
          (setq string (consult--read-from-kill-ring))
          (when string
            (setq yank-window-start (window-start))
            (push-mark)
            (insert-for-yank string)
            (setq this-command 'yank)
            (when yank-from-kill-ring-rotate
              (if-let* ((pos (seq-position kill-ring string)))
                  (setq kill-ring-yank-pointer (nthcdr pos kill-ring))
                (kill-new string)))
            (when (consp arg)
              (goto-char (prog1 (mark t)
                           (set-marker (mark-marker) (point) (current-buffer)))))))
      ;; Restore original state.
      (delete-blank-lines)
      (setq kill-ring saved-kill-ring
            kill-ring-yank-pointer saved-kill-ring-yank-pointer
            yank-window-start saved-yank-window-start
            this-command saved-this-command))))

(defun concept-consult-yank-from-ideas (string &optional arg)
  "Like `consult-yank-from-kill-ring', but uses a temporary kill-ring.
It copies the current kill-ring, clears it, fills it with buffer
relationship data, runs the yank logic, then restores the original
kill-ring.

See also `concept-consult-yank-from-resources', which does the same
sort of thing with resource blocks, and `concept-consult-yank-from-categories'
which does something similar, but by empirically scanning the buffer
for patterns among the structure of certain kinds of relationship blocks
which follow a specific pattern."
  (interactive (list nil current-prefix-arg))
  (unless (require 'consult nil t)
    (user-error concept--consult-uninstalled-message))
  (let ((saved-kill-ring (copy-sequence kill-ring))
        (saved-kill-ring-yank-pointer kill-ring-yank-pointer)
        (saved-yank-window-start yank-window-start)
        (saved-this-command this-command)
        (completion-ignore-case t)
        (kill-ring-max 9999))
    (outline-end-of-subtree)
    (unless (looking-at-p "^[:space:]*$")
      (newline))
    (unwind-protect
        (progn
          (setq kill-ring nil
                kill-ring-yank-pointer nil)
          (concept-copy-all-ideas)
          (setq string (consult--read-from-kill-ring))
          (when string
            (setq yank-window-start (window-start))
            (push-mark)
            (insert-for-yank string)
            (setq this-command 'yank)
            (when yank-from-kill-ring-rotate
              (if-let* ((pos (seq-position kill-ring string)))
                  (setq kill-ring-yank-pointer (nthcdr pos kill-ring))
                (kill-new string)))
            (when (consp arg)
              (goto-char (prog1 (mark t)
                           (set-marker (mark-marker) (point) (current-buffer)))))))
      (delete-blank-lines)
      ;; Restore original state.
      (setq kill-ring saved-kill-ring
            kill-ring-yank-pointer saved-kill-ring-yank-pointer
            yank-window-start saved-yank-window-start
            this-command saved-this-command))))

(defun concept-next-double-heading ()
  "Find the next double heading in a concept map.
I had written a better function than this but lost it in file
corruption when my laptop lost power. This, however, is good
enough for now."
  (interactive)
  (let ((current-line (line-number-at-pos (point)))
        (max-lisp-eval-depth (count-lines (point-min) (point-max))))
    (forward-char)
    (if (search-forward-regexp "^~" nil t 1)
        (when (not (= (line-number-at-pos (point)) (+ current-line 1)))
          (concept-next-double-heading))
      (progn
        (concept--goto-line 0)
        (concept-next-double-heading)))))

(defvar-local concept-eww-buffer-has-rendered nil
  "Check if EWW buffer has finished rendering.")

(defun concept-set-eww-buffer-as-rendered ()
  "Flag the current EWW buffer as having finished rendering."
  (setq-local concept-eww-buffer-has-rendered t))

(defun concept-search-gemipedia (term)
  "Conduct a wikipedia search via gemipedia."
  (if (require 'elpher nil t)
    (let ((url (concat "gemini://gemi.dev/cgi-bin/wp.cgi/view?"
                       (url-hexify-string term)))
          (elpher-buffer-name (concat "*Gemipedia*<" term ">")))
      (progn
        (if (bufferp (get-buffer elpher-buffer-name))
            (switch-to-buffer elpher-buffer-name)
          (elpher-go url))))
    (message "You do not have 'elpher installed. Please install it!")))

(defun concept-parse-date (string)
  "This currently only understands two date formats common in the United
States: MM/DD/YYYY and YYYY-MM-DD."
  (if (string-match-p "[/]" string)
      (mapcar #'string-to-number (split-string string "[/]" t))
    (nreverse (mapcar #'string-to-number (split-string string "-" t)))))

(defun concept-open-calendar (date &optional diary)
  (let ((date (concept-parse-date date)))
    (calendar)
    (setq-local diary-file diary)
    (calendar-goto-date date)))

(defun concept-search-duckduckgo (query)
  "Search the web for QUERY."
  (interactive "sSearch the web: ")
  (let ((browse-url-browser-function 'concept-browse-url)
        (eww-search-prefix "https://lite.duckduckgo.com/html/?q="))
    (browse-url query)))

(defun concept-browse-url (url &optional new-window)
  "Ask the EWW browser to load URL but return the buffer.

This is a fork of `eww-browse-url'. It returns a reference to the
buffer it creates so that it can be subsequently manipulated.

Interactively, if the variable `browse-url-new-window-flag' is non-nil,
loads the document in a new buffer tab on the window tab-line.  A non-nil
prefix argument reverses the effect of `browse-url-new-window-flag'.

If `tab-bar-mode' is enabled, then whenever a document would
otherwise be loaded in a new buffer, it is loaded in a new tab
in the tab-bar on an existing frame.  See more options in
`eww-browse-url-new-window-is-tab'.

Non-interactively, this uses the optional second argument NEW-WINDOW
instead of `browse-url-new-window-flag'."
  (unless (require 'elpher nil t)
    (user-error "Please install `elpher' first to use this procedure!"))
  (let ((url-allow-non-local-files t)
        (start-time (float-time))
        (type (url-type (url-generic-parse-url url))))
    (cond ((member type (list "gopher" "gemini" "finger"))
           (elpher-go url))
          ((and (equal ".gmi" (url-file-extension url))
                (or (not type)
                    (not (string-match-p type url))))
           (let ((elpher-buffer-name (concat "*Local Gem*<" url ">")))
             (elpher-go (concat "file://" (expand-file-name url)))))
          (t
           (eww url)
           (add-hook 'eww-after-render-hook
                     'concept-set-eww-buffer-as-rendered
                     nil
                     t)
           (while (and (not concept-eww-buffer-has-rendered)
                       (< (- (float-time) start-time) 30))
             (accept-process-output nil 0.1))
           (remove-hook 'eww-after-render-hook
                        'concept-set-eww-buffer-as-rendered
                        t)
           (current-buffer)))))

(defconst concept-info-ref-regexp
  "(\\([^()\n]+\\)) *\\([[:alnum:]]+ \\)*[[:alnum:]]+"
  "Matches an Info reference such as \"(emacs-mime) Top\".")

(defun concept-info-ref-at-point ()
  "Return (MANUAL . FULL-STRING) for the longest Info ref covering point."
  (let ((pt (point)) best-end best-beg manual)
    (save-excursion
      (when (looking-at-p "(") (forward-char 1))   ; include a ( at point
      (while (search-backward "(" nil t)
        (when (looking-at concept-info-ref-regexp)
          (let ((mb (match-beginning 0)) (me (match-end 0)))
            (when (and (<= mb pt) (<= pt me)
                       (or (null best-end) (> me best-end)))
              (setq best-end me best-beg mb
                    manual (match-string-no-properties 1)))))))
    (when best-end
      (cons manual (buffer-substring-no-properties best-beg best-end)))))

(defun concept-info-follow-at-point ()
  "Follow the Info reference at point."
  (interactive)
  (if-let* ((ref (concept-info-ref-at-point)))
      (info (cdr ref))
    (user-error "No Info reference at point")))

(defun concept-info-follow ()
  "Make an info-follow analogous to what man-follow does for man pages."
  (interactive)
  (if (and  (derived-mode-p 'concept-mode)
            (concept-on-exposition-line))
        (let ((manual-name
               (concept-get-expository-data)))
          (when manual-name
            (info manual-name)))
    (concept-info-follow-at-point)))

(defun concept-find-file ()
  "Find files on the current line."
  (interactive)
  (when (concept-on-exposition-line)
    (save-excursion
      (beginning-of-line)
      (re-search-forward "[^| ]" (line-end-position) t)
      (let ((beg (point)))
        (end-of-line)
        (re-search-backward "[^ ]" (line-beginning-position) t)
        (let* ((end (point))
               (name (buffer-substring-no-properties beg end)))
          (find-file name))))))

(defun concept-exposition-parent-key ()
  "Find the parent key to this key."
  (save-excursion
    (let ((pt (point)))
      (concept-goto-current-focus)
      (forward-line)
      (beginning-of-line)
      (let ((bnd (point)))
        (goto-char pt)
        (beginning-of-line)
        (when (re-search-backward concept-attribute-group-name-regexp bnd t)
          (string-trim (substring-no-properties (match-string 1))))))))

(defun concept--is-image-file (path)
  "Test if the file has an image file format Emacs recognizes."
  (image-supported-file-p path))

(defun concept--is-pdf (path)
  "Test if the file looks like a PDF file."
  (string= "pdf" (downcase (file-name-extension path))))

(defun concept--is-file-binary-p (path)
  "Test if the file looks like a binary file."
  (string-match-p
   "charset=binary"
   (shell-command-to-string
    (format "file -i -- %s"
            (shell-quote-argument (expand-file-name path buffer-file-name))))))

(defun concept-describe-symbol-follow (symbol)
  "Follow *Help* buffers documenting Emacs symbols."
  (let ((sym (intern-soft symbol)))
    (unless (and sym
                 (seq-some
                  (lambda (x) (funcall (nth 1 x) sym))
                  describe-symbol-backends))
      (user-error "Emacs doesn't know anything about this symbol: %s" symbol))
    (describe-symbol sym)
    (display-buffer (get-buffer "*Help*"))))

(defun concept-describe-package-follow (package)
  "Follow *Help* buffers documenting Emacs symbols."
  (let ((pkg (intern package)))
    (if (or (package-installed-p pkg)
            (assq pkg package-archive-contents))
        (let ((inhibit-interaction t))
          (describe-package pkg)
          (display-buffer (get-buffer "*Help*")))
      (message (format "The package (%s) is not available for this Emacs configuration." package)))))

(defun concept-describe-keybinding-follow (key)
  "Follow *Help* buffers documenting Emacs keybindings."
  (describe-key (kbd key))
  (display-buffer (get-buffer "*Help*")))

(defun concept-kill-all-elisp-evaluation-buffers ()
  "Kill all open *Emacs Evaluation* buffers."
  (interactive)
  (mapc (lambda (buf)
          (let ((name (buffer-name buf)))
            (when (string-match-p "^[*]Elisp Evaluation[*]" name)
              (kill-buffer buf))))
        (buffer-list)))

(defun concept-kill-all-shell-command-buffers ()
  "Kill all open *Shell Command* buffers."
  (interactive)
  (mapc (lambda (buf)
          (let ((name (buffer-name buf)))
            (when (string-match-p "^[*]Shell Command[*]" name)
              (kill-buffer buf))))
        (buffer-list)))

(defun concept-kill-all-snapshot-buffers ()
  "Kill all open snapshot buffers."
  (interactive)
  (mapc (lambda (buf)
          (let ((name (buffer-name buf)))
            (when (string-match-p concept-map-buffer-snapshot-name name)
              (kill-buffer buf))))
        (buffer-list)))

(defun concept-eval-elisp (string &optional side-effects)
  "Evaluate an Emacs Lisp STRING in a new dedicated buffer."
  (let* ((origin (current-buffer))
         (origin-name (buffer-name origin))
         (dir default-directory)
         (lexical lexical-binding)
         (lex (if lexical-binding "lexical" "dynamic")))
    (if side-effects
        (with-current-buffer origin
          (eval (read string) lexical-binding))
      (let* ((hash (sha1 (concat string origin-name dir lex)))
             (buf-name (format "*Elisp Evaluation*<%s>" (substring hash 0 6)))
             (buf-new-p (not (bufferp (get-buffer buf-name))))
             (buffer (get-buffer-create buf-name)))
        (when buf-new-p
          (let ((messages '())
                (output-buffer (generate-new-buffer " *Elisp Standard Output*"))
                form
                pretty-code
                result)
            (setq form (read string))
            (setq pretty-code
                  (let ((pp-fill t)
                        (fill-column 30))
                    (pp-to-string form)))
            (when (not pretty-code)
              (user-error "No valid code passed to function!"))
            (unwind-protect
                (with-current-buffer buffer
                  (insert "# Lisp Computation\n\n"
                          "Metadata:\n\n"
                          "```\n"
                          "EmacsVersion: " emacs-version
                          "\nRunDate: "
                          (format-time-string "%Y-%m-%d %H:%M:%S" (current-time))
                          "\nHash: " hash
                          "\nBuffer: " origin-name
                          "\nDirectory: " dir
                          "\nBinding: " lex
                          "\n```\n\n"
                          "## Input\n\n"
                          "Code:\n\n"
                          "```elisp\n"
                          pretty-code
                          "```"
                          "\n\n## Output\n\n")
                  (let ((original-message (symbol-function 'message)))
                    (unwind-protect
                        (progn
                          (fset 'message
                                (lambda (format-string &rest arguments)
                                  (let ((text (apply #'format
                                                     format-string
                                                     arguments)))
                                    (setq messages
                                          (append messages (list text))))))
                          (let ((standard-output output-buffer))
                            (condition-case err
                                (progn
                                  (let ((default-directory dir))
                                    (setq result
                                          (with-current-buffer origin
                                            (eval (read string) lexical))))
                                  (insert "Returns:\n\n"
                                          "```\n"
                                          (prin1-to-string result)
                                          "\n```\n"))
                              (error
                               (insert "Returns:\n\n"
                                       (format "Error: %S" err))))))
                      (fset 'message original-message)))
                  (when (> (buffer-size output-buffer) 0)
                    (insert "\n\nOutput:\n\n"
                            "```text\n"
                            (with-current-buffer output-buffer
                              (buffer-substring-no-properties
                               (point-min)
                               (point-max)))
                            "```\n")))
              (setq messages
                    (seq-filter (lambda (x) (not (string-empty-p x))) messages))
              (when (< 0 (length messages))
                (with-current-buffer buffer
                  (insert "\nMessages:\n\n" "```text\n")
                  (dolist (message messages)
                    (insert (string-trim message) "\n"))
                  (insert "```\n")))
              (when (buffer-live-p output-buffer)
                (kill-buffer output-buffer)))))
      (switch-to-buffer buffer)
      (goto-char (point-min))
      (special-mode)))))

(defun concept-resource-block-keys ()
  "Return a list of all keys in the current resource block."
  (save-excursion
    (when (concept-in-resource-block)
      (concept-goto-current-resource)
      (concept-get-resource-block-attributes))))

(defun concept-goto-key-in-resource-block (key)
  "Navigate to the attribute group line with keyword KEY.
This depends on `concept-resource-block-keys' being in the same order as
they are inside the block."
  (when (and (concept-in-resource-block)
             (let ((keys (concept-resource-block-keys)))
               (when (member key keys)
                 (let ((pos (seq-position keys key)))
                   (concept-goto-current-resource)
                   (dotimes (i (1+ pos))
                     (concept-goto-next-attribute-boundary)
                     (end-of-line))))))))

(defvar concept-last-shell-command-hash
  nil
  "6-digit shell command string hash code.")

(defun concept-shell-command-compilation-buffer-name-function (mode)
  "Name the shell command with part of its hash."
  (format "*Shell Command*<%s>" concept-last-shell-command-hash))

(defun concept-shell-compilation-with-color ()
  (ansi-color-apply-on-region
   compilation-filter-start
   (point-max)))

(defvar concept-compilation-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "w") #'concept-copy-current-buffer-name)
    map))

(define-minor-mode concept-compilation-mode
  "Add features to compilation mode tailored for the needs of concept mapping."
  :lighter "CONCOMP"
  :keymap concept-compilation-mode-map
  (if concept-compilation-mode
      (add-hook 'compilation-filter-hook
                #'concept-shell-compilation-with-color
                nil t)
    (remove-hook
     'compilation-filter-hook
     #'concept-shell-compilation-with-color
     t)))

(defun concept-shell-command (string &optional expect-prompt side-effect)
  "Run shell command found in STRING with compilation-mode.
When EXPECT-PROMPT is not nil, place into comint mode."
  (let ((compilation-buffer-name-function
         'concept-shell-command-compilation-buffer-name-function)
        (concept-last-shell-command-hash
         (substring (sha1 string) 0 6)))
    (let ((buf (concept-shell-command-compilation-buffer-name-function "shell"))
          (cur (current-buffer))
          (compilation-ask-about-save nil)
          (compilation-mode-hook
           (cons #'concept-compilation-mode compilation-mode-hook))
          (compilation-filter-hook
           (cons #'concept-shell-compilation-with-color compilation-filter-hook)))
      (if (and (bufferp (get-buffer buf)) (null side-effect))
          (switch-to-buffer buf)
        (if expect-prompt
            (compile string t)
          (compile string)
          (kill-new concept-last-shell-command-hash))
        (when side-effect
          (switch-to-buffer cur))))))

(defun concept--in-git-repo-p ()
  "Non-nil if `default-directory' is inside a git work tree."
  (unless (executable-find "git")
    (user-error "git is not installed. Please install it first before using this command!"))
  (let ((dir (or (and buffer-file-name (file-name-directory buffer-file-name))
                 default-directory)))
    (zerop (call-process "git" nil nil nil
                         "-C" dir "rev-parse" "--is-inside-work-tree"))))

(defun concept--most-recent-git-buffer (&rest excluded)
  "Return the most recently used file buffer that's inside a git repo.
EXCLUDED is a list of buffer names or buffer objects to skip."
  (let ((skip (delq nil (mapcar #'get-buffer excluded))))
    (seq-find (lambda (buf)
                (with-current-buffer buf
                  (and buffer-file-name
                       (concept--in-git-repo-p))))
              (seq-difference (buffer-list) skip))))

(defun concept--most-recent-file-buffer (&rest excluded)
  "Return the most recently used file buffer.
EXCLUDED is a list of buffer names or buffer objects to skip."
  (let ((skip (delq nil (mapcar #'get-buffer excluded))))
    (seq-find (lambda (buf)
                (with-current-buffer buf
                  buffer-file-name))
              (seq-difference (buffer-list) skip))))

(defun concept--most-recent-pdf-buffer ()
  "Return the most recently used buffer in `pdf-view-mode'."
  (seq-find (lambda (buf)
              (with-current-buffer buf
                (derived-mode-p 'pdf-view-mode)))
            (buffer-list)))

(defun concept--most-recent-elisp-buffer (&rest excluded)
  "Return the most recently used emacs lisp buffer.
EXCLUDED is a list of buffer names or buffer objects to skip."
  (let ((skip (delq nil (mapcar #'get-buffer excluded))))
    (seq-find (lambda (buf)
                (with-current-buffer buf
                  (derived-mode-p 'emacs-lisp-mode)))
              (seq-difference (buffer-list) skip))))

(defun concept--most-recent-info-buffer (&rest excluded)
  "Return the most recently used info buffer.
EXCLUDED is a list of buffer names or buffer objects to skip."
  (let ((skip (delq nil (mapcar #'get-buffer excluded))))
    (seq-find (lambda (buf)
                (with-current-buffer buf
                  (derived-mode-p 'Info-mode)))
              (seq-difference (buffer-list) skip))))

(defun concept--most-recent-man-buffer (&rest excluded)
  "Return the most recently used man page buffer.
EXCLUDED is a list of buffer names or buffer objects to skip."
  (let ((skip (delq nil (mapcar #'get-buffer excluded))))
    (seq-find (lambda (buf)
                (with-current-buffer buf
                  (derived-mode-p 'Man-mode)))
              (seq-difference (buffer-list) skip))))

(defun concept--git-file-info ()
  "Return a plist of repo path, file path, branch, and short SHA."
  (unless (executable-find "git")
    (user-error "git is not installed. Please install it first before using this command!"))
  (unless (concept--in-git-repo-p)
    (user-error "No git repository detected!"))
  (let* ((file (buffer-file-name))
         (dir (or (and file (file-name-directory file))
                  default-directory))
         (git (lambda (args)
                (string-trim
                 (shell-command-to-string
                  (format "git -C %s %s 2>/dev/null"
                          (shell-quote-argument dir) args)))))
         (sha (funcall git "rev-parse HEAD"))
         (info (list :repository (funcall git "rev-parse --show-toplevel")
                     :file       file
                     :hash       (unless (string-empty-p sha) sha)
                     :branch     (funcall git "rev-parse --abbrev-ref HEAD"))))
    (let ((s (format "%S" info)))          ; plist -> string
      (when (use-region-p) (kill-new s))
      (message "%s" s))
    info))

(defun concept-expand-git-file-resources ()
  "Expand metadata about the previously visited git-backed file."
  (interactive)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This is not a concept map. Aborting!"))
  (when-let* ((mapbuf (current-buffer))
              (gitbuf (concept--most-recent-git-buffer mapbuf))
              (file-info (with-current-buffer gitbuf (concept--git-file-info))))
    (let ((text (with-temp-buffer
                  (insert "@ source")
                  (while file-info
                    (let ((key   (pop file-info))
                          (value (pop file-info)))
                      (insert (format "\n| %s:\n| {%s}"
                                      (substring (symbol-name key) 1)
                                      value))))
                  (buffer-string))))
      (atomic-change-group
        (insert text)))))

(defun concept--info-node-name ()
  (if (derived-mode-p 'Info-mode)
      (let ((kill-ring nil))
        (Info-copy-current-node-name)
        (car kill-ring))
    (user-error "It only makes sense to copy an Info node name from an info buffer!")))

(defun concept-resource-is-bare (keyword name)
  "Test if a resource is simple.
Simple, in the sense that it only has one attribute keyword with zero or
more pieces of data associated with it."
  (unless (concept-in-resource-block)
    (user-error "Not called in a resource block!"))
  (and (eq 1 (concept-resource-keyword-count))
       (let ((key (car (concept-resource-block-keys)))
             (nm  (concept-current-resource-name)))
         (and (string= key keyword)
              (string= nm  name)))))

(defun concept--last-resource-was-bare-info-document ()
  "Test whether the last resource was a bare info document.

A bare info document has a single attribute with zero or more exposition
lines."
  (save-excursion
    (when (< 0 (concept-resource-block-count))
      (concept-goto-last-resource)
      (concept-resource-is-bare "info" "document"))))

(defun concept--last-resource-was-bare-file-document ()
  "Test whether the last resource was a bare file document.

A bare file document has a single attribute with zero or more exposition
lines."
  (save-excursion
    (when (< 0 (concept-resource-block-count))
      (concept-goto-last-resource)
      (concept-resource-is-bare "file" "document"))))

(defun concept--last-resource-was-bare-man-page ()
  "Test whether the last resource was a bare man page document.

A bare man page document has a single attribute with zero or more
exposition lines."
  (save-excursion
    (when (< 0 (concept-resource-block-count))
      (concept-goto-last-resource)
      (concept-resource-is-bare "man" "document"))))

(defun concept-expand-info-node-resources ()
  "Expand metadata about the previously visited Info-mode buffer."
  (interactive)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This is not a concept map. Aborting!"))
  (when-let* ((mapbuf (current-buffer))
              (infobuf (concept--most-recent-info-buffer mapbuf))
              (inode (with-current-buffer infobuf (concept--info-node-name))))
    (let* ((prev-info (concept--last-resource-was-bare-info-document))
           (text (with-temp-buffer
                   (unless prev-info
                     (insert "@ document")
                     (insert "\n| info:\n"))
                   (insert (format "| {%s}" inode))
                   (buffer-string))))
      text)))

(defun concept--man-page-name ()
  "Find the name of the current man page."
  (when (eq major-mode 'Man-mode)
    (let ((entry (substring-no-properties (buffer-name))))
      (let (manual)
        (cond ((string-match "[*]Man \\([[:digit:]]+\\) \\([^* ]+\\)[*]" entry)
               (let* ((manual-number (match-string 1 entry))
                      (manual-name   (match-string 2 entry)))
                 (setq manual (format "%s(%s)" manual-name manual-number))))
              ((string-match "[*]Man \\([^* ]+\\)[*]" entry)
               (setq manual (match-string 1 entry)))
              (t (error "Failed to parse man-page name!")))
        (when (called-interactively-p)
          (message manual))
        (kill-new manual)
        manual))))

(defun concept-expand-man-page-resources ()
  "Expand metadata about the previously visited man page buffer."
  (interactive)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This is not a concept map. Aborting!"))
  (when-let* ((mapbuf  (current-buffer))
              (manbuf  (concept--most-recent-man-buffer mapbuf))
              (manpage (with-current-buffer manbuf (concept--man-page-name))))
    (let* ((prev-manpage (concept--last-resource-was-bare-man-page))
           (text (with-temp-buffer
                   (unless prev-manpage
                     (insert "@ document")
                     (insert "\n| man:\n"))
                   (insert (format "| {%s}" manpage))
                   (buffer-string))))
      text)))

(defun concept-expand-file-resources ()
  "Expand metadata about the previously visited file."
  (interactive)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This is not a concept map. Aborting!"))
  (when-let* ((mapbuf (current-buffer))
              (filebuf (concept--most-recent-file-buffer mapbuf))
              (file (with-current-buffer filebuf (buffer-file-name))))
    (let* ((prev-file (concept--last-resource-was-bare-file-document))
           (text (with-temp-buffer
                   (unless prev-file
                     (insert "@ document")
                     (insert "\n| file:\n"))
                   (insert (format "| {%s}" file))
                   (buffer-string))))
      text)))

(defun concept-follow-man (page)
  "Follow to the man page synchronously."
  (let ((Man-notify-method 'pushy)
        (Man-prefer-synchronous-call t))
    (let* ((buf (man-follow page)))
      buf)))

(defun concept-dictionary-search (string)
  "Make a dictionary search and open it's buffer.
Whether this works depends on if the dictionary.el package is installed."
  (if (require 'dictionary nil t)
      (if (not (stringp string))
          (message "The wrong data was passed to the function: %S" string)
        (dictionary-search string)
        (delete-other-windows))
    (message "The dictionary.el interface to rfc2229 dictionaries is not yet installed. Run (package-install 'dictionary) to install it!")))

(defvar concept-playback-process-name-prefix
  "concept-media-playback"
  "The name of the playback process.")

(defun concept-stop-playback ()
  "Stop all media playback associated with concept maps."
  (interactive)
  (dolist (proc (process-list))
    (when (and (process-live-p proc)
               (string-prefix-p concept-playback-process-name-prefix (process-name proc)))
      (delete-process proc))))

(defun concept-play-audio-or-video (path &optional start-time stop-time loop speed subtitles no-window debug)
  "Wrapper around mpv to perform video playback on file at PATH.
Optionally start playback from START-TIME and end it and STOP-TIME. If
LENGTH is non-nil, treat STOP-TIME as total playback time. Otherwise,
treat is as an absolute time stamp in the file.  If LOOP is non-nil,
then run the video in an infinite loop until dismissed. If speed is a
number, then adjust the playback speed of the video accordingly."
  (unless (file-exists-p path)
    (user-error "The supplied file does not exist: %s" path))
  (when (and subtitles no-window)
    (user-error "subtitles and no-window options are mutually exclusive. Aborting!"))
  (if (executable-find "mpv")
      (let ((debug-buffer (when debug (get-buffer-create "concept-mpv-debug")))
            (args (append
                   (delq nil
                         (list
                          (unless debug "--no-terminal")
                          (when debug "--msg-color=no")
                          (when start-time (format "--start=%s" start-time))
                          (when stop-time (format "--end=%s" stop-time))
                          (when speed (format "--speed=%s" (number-to-string speed)))
                          (if subtitles
                              (format "--sub=%s"
                                      (let ((is-number (and (not (booleanp subtitles))
                                                            (string-match-p "^[0-9]+$" subtitles))))
                                        (cond ((or (eq t subtitles) (not is-number)) "1")
                                              ((member subtitles '("auto" "no"))     subtitles)
                                              (is-number (number-to-string subtitles))
                                              (t (error "Invalid input was passed somehow! %s" subtitles)))))
                            "--sub=no")))
                   (when loop
                     (if (and (null start-time) (null stop-time))
                         (list "--loop-file=inf")
                       (list (format "--input-commands=set ab-loop-a %s,set ab-loop-b %s"
                                     (or start-time "0") (or stop-time "${=duration}"))
                             "--ab-loop-count=inf")))
                   (list (if no-window "--no-video" "--force-window"))
                   (list path))))
        (when debug
          (with-current-buffer debug-buffer
            (erase-buffer)
            (insert (format "mpv command: %S\n" (cons "mpv" args)))))
        (apply #'start-process
               (append
                (list concept-playback-process-name-prefix
                      debug-buffer
                      "mpv")
                args)))
    (message "mpv has not been installed in this environment. Please install it and try again!")))

(defun concept-can-prove-argument (statement)
  "Attempt to prove the logical argument given by the string STATEMENT.
If it is false, then it is refuted with a counterexample."
  (interactive "sArgument: ")
  (if (require 'canprove nil t)
      (message "%s" (can-prove-explain-argument statement))
    (message "The canprove package is not installed!")))

(defun concept-current-line-of-data-group ()
  "Returns the index of the current line in the data group.

See also `concept-get-attribute-data' and `concept-get-child-concepts'
where this index can be helpful."
  (cond ((concept-on-data-concept-line)
         (let ((end (line-number-at-pos))
               (beg (concept-current-relationship-line)))
           (- end beg 1)))
        ((concept-on-exposition-line)
         (let ((end (line-number-at-pos))
               (beg (concept-current-attribute-line)))
           (- end beg 1)))
        (t
         (user-error "This command only makes sense inside of relationship or attribute groups!"))))

(defun concept--line-number-list (start count)
  "Return COUNT consecutive numbers beginning at START."
  (number-sequence start (+ start (1- count))))

(defun concept--anchor-buffer (file)
  "Return the buffer visiting FILE, visiting it if necessary.
Signals `user-error' when FILE is neither visited nor readable."
  (let ((buffer (get-file-buffer file)))
    (cond (buffer buffer)
          ((file-readable-p file) (find-file-noselect file))
          (t (user-error "The follow tour's map file is gone: %s" file)))))

(defun concept-follow-anchor (file anchor)
  "In the buffer visiting FILE, move to ANCHOR's line and follow it.
ANCHOR is a plist (:line N :text DATA) recorded when the tour was built; N is
only a hint, and the line is re-resolved by matching DATA against exposition
lines near it, so edits elsewhere in the map do not redirect the stop.

FILE is a path rather than a buffer so the tour stays printable and resolves
to whichever buffer visits that map at run time.

This is public because it is named inside stored stop forms: it is part of
the tour format, not an implementation detail."
  (with-current-buffer (concept--anchor-buffer file)
    (let ((line (concept--resolve-anchor anchor)))
      (unless line
        (user-error "Cannot find %S in %s" (plist-get anchor :text) file))
      (goto-line line)
      (concept-follow-dwim nil))))

(defcustom concept-follow-anchor-radius 500
  "How many lines to either side of a stop's recorded line to search.
If the target has drifted further than this (because of a large edit),
the stop signals instead of finding an unrelated line.  Larger values
trade speed for tolerance of big insertions or deletions above the group."
  :type 'integer)

(defun concept--exposition-holds-p (lno data)
  "Non-nil if buffer line LNO is an exposition line whose data is DATA.
DATA is bare (as `concept-current-exposition' returns it), so `foo' cannot
match a line whose data is `foo-calls'."
  (when (and (>= lno 1) (<= lno (line-number-at-pos (point-max))))
    (save-excursion
      (goto-line lno)
      (and (concept-on-exposition-line)
           (equal (string-trim (or (concept-current-exposition) ""))
                  (string-trim data))))))

(defun concept--resolve-anchor (anchor)
  "Return the line number ANCHOR describes, or nil.
ANCHOR is a plist (:line N :text DATA).  The recorded line is tried first;
otherwise lines within `concept-follow-anchor-radius' are tried nearest first.
A line qualifies when it is an exposition line whose data is exactly DATA."
  (let* ((wanted (max 1 (or (plist-get anchor :line) 1)))
         (data (plist-get anchor :text))
         (limit (min concept-follow-anchor-radius
                     (line-number-at-pos (point-max))))
         (d 0) found)
    (when data
      (while (and (not found) (<= d limit))
        (cond ((concept--exposition-holds-p (- wanted d) data)
               (setq found (- wanted d)))
              ((and (/= d 0)
                    (concept--exposition-holds-p (+ wanted d) data))
               (setq found (+ wanted d))))
        (setq d (1+ d))))
    found))

(defcustom concept-follow-tour-safe-previews
  '("man" "info" "emacs-symbol" "emacs-package" "emacs-library" "file")
  "Attribute keywords whose follow is safe to run as a tour preview.

Previewing runs the stop body for real, so \"safe\" does not mean free of
side effects: it means the effects are contained and quick.  A safe follow
opens or switches to a buffer, moves point, and stops there.  It does not
prompt, run a shell command or arbitrary Lisp, start media playback, touch
the network, or block long enough to notice.

Never list `shell-command', `emacs-lisp', `url', `search', the media
keywords, or anything that consults a `prompt' resource key."
  :type '(repeat string))

(defun concept--follow-tour (&optional n)
  "Build a follow tour for the attribute group at point and enter it.

With N nil, every exposition line in the group becomes a stop.  With N a
positive number, only the lines from point onward are used, at most N of
them."
  (unless (concept-on-exposition-line)
    (user-error "Cursor must rest on an exposition line!"))
  (when (and n (<= n 0))
    (user-error "Stop count must be positive"))
  (let* ((file (buffer-file-name))
         (attribute (concept-current-attribute))
         (total (save-excursion
                  (concept-goto-last-attribute)
                  (length (concept-get-attribute-data))))
         (idx (concept-current-line-of-data-group))
         (start (if n idx 0))
         (count (if n (min n (- total idx)) total))
         (header (save-excursion
                   (concept-goto-last-attribute)
                   (line-number-at-pos)))
         (line (line-number-at-pos))
         (stamp (format-time-string "%Y-%m-%d %H:%M:%S")))
    (unless file
      (user-error "Follow tours require a buffer visiting a file"))
    (when (<= count 0)
      (user-error "No followable data at or after point"))
    (let ((name (format "follow %s:%d on %s at %s with %d stops"
                        (buffer-name) line attribute stamp count))
          (k 0)
          stops)
      (while (< k count)
        (let* ((jn (+ start k))
               (lno (+ header 1 jn))
               (text (save-excursion
                       (goto-line lno)
                       (concept-current-exposition))))
          (unless text
            (user-error "No exposition data on line %d of %s" lno file))
          (push (append (list :label (truncate-string-to-width
                                      text 60 nil nil " ... (truncated)")
                              :form (list 'concept-follow-anchor
                                          file
                                          (list 'quote (list :line lno
                                                             :text text))))
                        (and (member attribute concept-follow-tour-safe-previews)
                             (list :preview t)))
                stops))
        (setq k (1+ k)))
      (setq stops (nreverse stops))
      (tr--register-tour (list :name name :end nil :stops stops))
      (tr-switch-tour name)
      name)))

(defun concept-follow-tour (arg)
  "Construct a tour and then jump into it's stop menu.

Tours are provided by touring.el which first needs to be installed.

ARG determines the maximum number of stops in the tour. If ARG is a
list, then the maximum number of stops equals the number of exposition
lines at point."
  (unless (require 'touring nil t)
    (user-error "The touring.el package is not installed!"))
  (if (listp arg)
      (concept--follow-tour)
    (concept--follow-tour (prefix-numeric-value arg))))

(defun concept--follow-occur (value)
  (occur value)
  (pop-to-buffer "*Occur*")
  (forward-line))

(defun concept-follow-dwim (arg)
  "Follow the link if it recognizes the attribute group keyword and the file type.
If the keyword is `file' but the file is not one of the recognized types
that can be opened from Emacs, then try and `mailcap-view-file' to open
an external file viewer. It is recommended to configure these via
modifying `mailcap-user-mime-data'."
  (interactive "P")
  (when (concept-in-resource-block)
    (if arg
        (concept-follow-tour arg)
      (cond ((and (concept-on-exposition-line)
                  (string= "info" (concept-exposition-parent-key)))
             (save-excursion (concept-info-follow)))
            ((and (concept-on-exposition-line)
                  (string= "man" (concept-exposition-parent-key)))
             (save-excursion
               (concept-follow-man (concept-get-expository-data))))
            ((and (concept-on-exposition-line)
                  (string= "tour" (concept-exposition-parent-key)))
             (let ((keys (concept-resource-block-keys))
                   (target (string-trim (concept-current-exposition))))
               (if (and (member target keys)
                        (< 0 (concept-attribute-group-data-count)))
                   (save-excursion
                     (concept-goto-key-in-resource-block target)
                     (forward-line 1)
                     (concept-follow-dwim '(4)))
                 (user-error "Touring key %s not defined in block!" target))))
            ((let ((key (concept-exposition-parent-key)))
               (and (concept-on-exposition-line)
                    (member key  '("file-path" "directory"))))
             (save-excursion
               (dired (concept-get-expository-data))))
            ((and (concept-on-exposition-line)
                  (string= "line" (concept-exposition-parent-key)))
             (let ((keys (concept-resource-block-keys))
                   (value (concept-get-expository-data)))
               (cond ((member "man" keys)
                      (concept-goto-key-in-resource-block "man")
                      (forward-line)
                      (let ((mbuf (concept-follow-dwim nil)))
                        (sit-for 0.1)
                        (when (buffer-live-p mbuf)
                          (with-current-buffer mbuf
                            (concept--goto-line (string-to-number value))))))
                     ((and (member "emacs-package" keys)
                           (member "file-name" keys))
                      (let ((line (concept-get-expository-data)))
                        (concept-goto-key-in-resource-block "file-name")
                        (forward-line)
                        (let ((fbuf (concept-follow-dwim nil)))
                          (when (buffer-live-p fbuf)
                            (with-current-buffer fbuf
                              (concept--goto-line (string-to-number line))))))))))
            ((and (concept-on-exposition-line)
                  (or (string= "pdf-page" (concept-exposition-parent-key))
                      (string= "page"     (concept-exposition-parent-key))))
             (let ((keys (concept-resource-block-keys))
                   (value (concept-get-expository-data)))
               (cond ((member "file" keys)
                      (concept-goto-key-in-resource-block "file")
                      (forward-line)
                      (when (concept--is-pdf (concept-get-expository-data))
                        (let ((fbuf (concept-follow-dwim nil)))
                          (sit-for 0.1)
                          (when (buffer-live-p fbuf)
                            (with-current-buffer fbuf
                              (pdf-view-goto-page (string-to-number value))))))))))
            ((and (concept-on-exposition-line)
                  (string= "file-name" (concept-exposition-parent-key)))
             (let ((keys (concept-resource-block-keys))
                   (value (concept-get-expository-data)))
               (when (member "emacs-package" keys)
                 (let (fbuf)
                   (save-excursion
                     (concept-goto-key-in-resource-block "emacs-package")
                     (forward-line)
                     (let* ((pkg (concept-get-expository-data))
                            (pkg-file (file-name-concat (file-name-directory (locate-library pkg)) value))
                            (pkg-file-se (file-name-sans-extension pkg-file))
                            (pkg-p (file-exists-p pkg-file))
                            (pkg-se-p (file-exists-p pkg-file-se)))
                       (when (and (or (package-installed-p (intern (file-name-nondirectory pkg)))
                                      (locate-library pkg))
                                  (or pkg-p pkg-se-p))
                         (setq fbuf (if pkg-p (find-file pkg-file) (find-file pkg-file-se))))))
                   fbuf))))
            ((and (concept-on-exposition-line)
                  (string= "search-phrase" (concept-exposition-parent-key)))
             (let ((keys (concept-resource-block-keys))
                   (value (concept-get-expository-data)))
               (cond ((member "file" keys)
                      (concept-goto-key-in-resource-block "file")
                      (forward-line)
                      (cond ((not (concept--is-file-binary-p (concept-get-expository-data)))
                             (let ((fbuf (concept-follow-dwim nil)))
                               (when (buffer-live-p fbuf)
                                 (with-current-buffer fbuf
                                   (concept--follow-occur value)))))
                            ((concept--is-pdf (concept-get-expository-data))
                             (let ((pbuf (concept-follow-dwim nil)))
                               (sit-for 0.1)
                               (when (buffer-live-p pbuf)
                                 (with-current-buffer pbuf
                                   (pdf-occur value t)))))))
                     ((member "man" keys)
                      (concept-goto-key-in-resource-block "man")
                      (forward-line)
                      (let ((mbuf (concept-follow-dwim nil)))
                        (when (buffer-live-p mbuf)
                          (with-current-buffer mbuf
                            (concept--follow-occur value)))))
                     ((member "url" keys)
                      (save-excursion
                        (concept-goto-key-in-resource-block "url")
                        (forward-line)
                        (let ((wbuf (concept-follow-dwim nil)))
                          (sit-for 0.5)
                          (when (buffer-live-p wbuf)
                            (message "Buffer size is %d" (buffer-size))
                            (with-current-buffer wbuf
                              (concept--follow-occur value))))))
                     ((and (member "emacs-package" keys)
                           (member "file-name" keys))
                      (concept-goto-key-in-resource-block "file-name")
                      (forward-line)
                      (let ((fbuf (concept-follow-dwim nil)))
                        (when (buffer-live-p fbuf)
                          (with-current-buffer fbuf
                            (concept--follow-occur value)))))
                     ((member "directory" keys)
                      (let ((dir (save-excursion
                                   (concept-goto-key-in-resource-block "directory")
                                   (forward-line)
                                   (file-name-directory (concept-current-exposition)))))
                        (consult-grep dir value)))
                     ((member "info" keys)
                      (concept-goto-key-in-resource-block "info")
                      (forward-line)
                      (concept-follow-dwim nil)
                      (with-current-buffer "*info*"
                        (concept--follow-occur value))))))
            ((and (concept-on-exposition-line)
                  (string= "argument" (concept-exposition-parent-key)))
             (save-excursion
               (concept-goto-last-attribute)
               (let ((statement (mapconcat
                                 (lambda (data)
                                   (string-remove-suffix "." (string-trim data)))
                                 (concept-get-attribute-data)
                                 ". ")))
                 (concept-can-prove-argument statement))))
            ((and (concept-on-exposition-line)
                  (string= "point" (concept-exposition-parent-key)))
             (let ((keys (concept-resource-block-keys))
                   (value (concept-get-expository-data)))
               (cond ((member "file" keys)
                      (concept-goto-key-in-resource-block "file")
                      (forward-line)
                      (cond ((not (concept--is-file-binary-p (concept-get-expository-data)))
                             (let ((fbuf (concept-follow-dwim nil)))
                               (when (buffer-live-p fbuf)
                                 (with-current-buffer fbuf
                                   (goto-char (string-to-number value))))))))
                     ((member "man" keys)
                      (concept-goto-key-in-resource-block "man")
                      (forward-line)
                      (let ((mbuf (concept-follow-dwim nil)))
                        (when (buffer-live-p mbuf)
                          (with-current-buffer mbuf
                            (goto-char (string-to-number value))))))
                     ((and (member "emacs-package" keys)
                           (member "file-name" keys))
                      (concept-goto-key-in-resource-block "file-name")
                      (forward-line)
                      (let ((fbuf (concept-follow-dwim nil)))
                        (when (buffer-live-p fbuf)
                          (with-current-buffer fbuf
                            (goto-char (string-to-number value))))))
                     ((member "info" keys)
                      (concept-goto-key-in-resource-block "info")
                      (forward-line)
                      (concept-follow-dwim nil)
                      (with-current-buffer "*info*"
                        (goto-char (point-min))
                        (goto-char (string-to-number value)))))))
            ((and (concept-on-exposition-line)
                  (let ((key (concept-exposition-parent-key)))
                    (member key (list "definition" "synonym" "dictionary"))))
             (concept-dictionary-search (concept-current-exposition)))
            ((and (concept-on-exposition-line)
                  (string= "url" (concept-exposition-parent-key)))
             (save-excursion
               (concept-browse-url (concept-current-exposition))))
            ((and (concept-on-exposition-line)
                  (string= "search" (concept-exposition-parent-key)))
             (save-excursion
               (let ((browse-url-browser-function 'concept-browse-url))
                 (concept-search-duckduckgo (concept-current-exposition)))))
            ((and (concept-on-exposition-line)
                  (let ((key (concept-exposition-parent-key)))
                    (or (string= "wikipedia" key)
                        (string= "gemipedia" key)
                        (string= "wiki" key))))
             (save-excursion
               (concept-search-gemipedia (concept-current-exposition))))
            ((and (concept-on-exposition-line)
                  (string= "emacs-package" (concept-exposition-parent-key)))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (concept-describe-package-follow (thing-at-point 'sexp t))))
            ((and (concept-on-exposition-line)
                  (string= "emacs-library" (concept-exposition-parent-key)))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (apropos-library (thing-at-point 'sexp t))))
            ((and (concept-on-exposition-line)
                  (or (string= "M-x" (concept-exposition-parent-key))
                      (string= "emacs-command" (concept-exposition-parent-key))))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (call-interactively (intern (thing-at-point 'sexp t)))))
            ((and (concept-on-exposition-line)
                  (string= "emacs-buffer" (concept-exposition-parent-key)))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (let ((buf-id (concept-get-expository-data)))
                 (if (member buf-id (mapcar #'buffer-name (buffer-list)))
                     (switch-to-buffer buf-id)
                   (progn
                     (message "An exact match for %s could not be found. This is the closest match!" buf-id)
                     (concept-switch-to-buffer-with-longest-common-substring buf-id))))))
            ((and (concept-on-exposition-line)
                  (string= "emacs-symbol" (concept-exposition-parent-key)))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (concept-describe-symbol-follow (thing-at-point 'sexp t))))
            ((and (concept-on-exposition-line)
                  (or (string= "emacs-keybinding" (concept-exposition-parent-key))
                      (string= "kbd" (concept-exposition-parent-key))))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (concept-describe-keybinding-follow (concept-get-expository-data))))
            ((and (concept-on-exposition-line)
                  (or (string= "shell-command" (concept-exposition-parent-key))
                      (string= "shell" (concept-exposition-parent-key))))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (let ((resource-keys (concept-resource-block-keys)))
                 (let ((default-directory
                        (file-name-as-directory
                         (or
                          (and (member "directory" resource-keys)
                               (let ((proposed-directory
                                      (save-excursion
                                        (concept-goto-key-in-resource-block "directory")
                                        (forward-line)
                                        (concept-get-expository-data))))
                                 (when (file-exists-p proposed-directory)
                                   (expand-file-name proposed-directory))))
                          default-directory)))
                       (should-run (not (member "dont-run" resource-keys))))
                   (if should-run
                       (concept-shell-command
                        (concept-get-expository-data)
                        (member "prompt" resource-keys)
                        (member "side-effect" resource-keys))
                     (message "The shell command at point was not run because the `dont-run:' keyword was set!"))))))
            ((and (concept-on-exposition-line)
                  (or (string= "emacs-lisp" (concept-exposition-parent-key))
                      (string= "lisp" (concept-exposition-parent-key))))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (let ((code
                      (concept-get-expository-data))
                     (default-directory
                      (or
                       (and (member "directory" (concept-resource-block-keys))
                            (save-excursion
                              (concept-goto-key-in-resource-block "directory")
                              (forward-line)
                              (expand-file-name (concept-get-expository-data))))
                       default-directory))
                     (side-effects
                      (or (member "side-effect" (concept-resource-block-keys))))
                     (target-buffer
                      (if (member "emacs-buffer" (concept-resource-block-keys))
                          (concept--closest-buffer-by-longest-common-substring
                           (save-excursion
                             (concept-goto-key-in-resource-block "emacs-buffer")
                             (forward-line)
                             (concept-get-expository-data)))
                        (current-buffer))))
                 (with-current-buffer target-buffer
                   (concept-eval-elisp code side-effects)))))
            ((and (concept-on-exposition-line)
                  (string= "map" (concept-exposition-parent-key)))
             (when (require 'osm nil t)
               (osm (concept-current-exposition))))
            ((and (concept-on-exposition-line)
                  (string= "place" (concept-exposition-parent-key)))
             (when (require 'osm nil t)
               (osm-search (concept-current-exposition))))
            ((and (concept-on-exposition-line)
                  (string= "date" (concept-exposition-parent-key)))
             (let ((diary-file
                    (or (when (member "diary" (concept-resource-block-keys))
                          (save-excursion
                            (concept-goto-key-in-resource-block "diary")
                            (forward-line)
                            (expand-file-name (concept-get-expository-data))))
                        diary-file)))
               (concept-open-calendar (concept-current-exposition) diary-file)))
            ((and (concept-on-exposition-line)
                  (string= "file" (concept-exposition-parent-key))
                  (member (concept-current-resource-name) '("video" "audio" "media")))
             (let* ((keys (concept-resource-block-keys))
                    (file (concept-current-exposition))
                    (start-time (when (member "start-time" keys)
                                  (save-excursion
                                    (concept-goto-key-in-resource-block "start-time")
                                    (forward-line)
                                    (concept-current-exposition))))
                    (stop-time (when (member "stop-time" keys)
                                 (save-excursion
                                   (concept-goto-key-in-resource-block "stop-time")
                                   (forward-line)
                                   (concept-current-exposition))))
                    (loop (member "loop-playback" keys))
                    (speed (when (member "playback-speed" keys)
                             (save-excursion
                               (concept-goto-key-in-resource-block "playback-speed")
                               (forward-line)
                               (string-to-number (concept-current-exposition)))))
                    (subtitles (when (member "subtitles" keys)
                                 (save-excursion
                                   (concept-goto-key-in-resource-block "subtitles")
                                   (forward-line)
                                   (concept-current-exposition))))
                    (no-window (member "hide-window" keys)))
               (concept-play-audio-or-video file start-time stop-time loop speed subtitles no-window)))
            ((and (concept-on-exposition-line)
                  (string= "file" (concept-exposition-parent-key)))
             (save-excursion
               (beginning-of-line)
               (re-search-forward "[^| ]" (line-end-position) t)
               (let ((data (concept-get-expository-data)))
                 (if (or (not (concept--is-file-binary-p data))
                         (concept--is-image-file data)
                         (concept--is-pdf data))
                     (concept-find-file)
                   (mailcap-view-file data)))))))))

(defun concept-copy-current-file-path ()
  "Copy the current buffer's file path to the kill ring."
  (interactive)
  (if-let* ((file (buffer-file-name)))
      (progn
        (kill-new (expand-file-name file))
        (when (called-interactively-p 'interactive)
          (message "Copied Path: %s" file)))
    (user-error "Current buffer is not visiting a file")))

(defun concept-copy-current-buffer-name ()
  "Copy the current buffer's name to the kill ring."
  (interactive)
  (let ((buf (buffer-name)))
    (progn
      (kill-new buf)
      (when (called-interactively-p 'interactive)
        (message "Copied buffer named %s to the kill ring" buf)))))

(defun concept-insert-delimited--helper (arg separator)
  "This handles the internal logic."
  (when (number-or-marker-p arg)
    (setq arg (number-to-string arg)))
  (when (string-match-p separator arg)
    (error "Separator found in data string!"))
  (insert arg))

(defun concept-insert-delimited (separator &rest args)
  "Insert text separated by SEPARATOR."
  (dolist (arg (butlast args))
    (concept-insert-delimited--helper arg separator)
    (insert separator))
  (concept-insert-delimited--helper (car (last args)) separator)
  (insert "\n"))

(defun concept-map-has-more-data-concepts ()
  "Test whether the buffer has more data concepts in it."
  (save-excursion
    (end-of-line)
    (re-search-forward concept-object-line-regexp nil t)))

(defun concept-map-has-more-exposition-lines (&optional bound)
  "Test whether the buffer has more exposition lines in it."
  (save-excursion
    (end-of-line)
    (re-search-forward "^| +[[{‘]" bound t)))

(defun concept-map-has-more-data-concepts-or-exposition-lines ()
  "Check whether there are more lines to consume."
  (or (not (concept-on-last-line-in-block-p))
      (concept-map-has-more-resources)
      (concept-map-has-more-concept-blocks)))

(defun concept-current-focus-position ()
  "Return the line number for the current focus line."
  (save-excursion
    (concept-goto-current-focus)
    (line-number-at-pos (point))))

(defun concept-current-resource-position ()
  "Return the line number for the current resource line."
  (when (concept-in-resource-block)
    (save-excursion
      (concept-goto-current-resource)
      (line-number-at-pos (point)))))

(defun concept-on-last-line-in-block-p ()
  "Test whether the next line enters a new block.
In practice this means that the next line is either a focus line or a
resource line."
  (if (concept-in-temporary-block)
      (save-excursion
        (ignore-errors (forward-line))
        (not (concept-in-temporary-block)))
    (save-excursion
      (ignore-errors (forward-line))
      (or (concept-on-focus-line)
          (concept-on-resource-line)
          (concept-in-temporary-block)
          (progn (end-of-line) (eobp))))))

(defun concept-goto-next-data-concept-or-exposition-line ()
  "Move forward to the next data concept or exposition line."
  (interactive)
  (if (concept-in-relationship-block)
      (cond ((not (concept-on-last-line-in-block-p))
             (concept-goto-next-data-concept))
            ((and (concept-on-last-line-in-block-p)
                  (concept-idea-has-resources))
             (concept-goto-next-exposition))
            ((and (concept-on-last-line-in-block-p)
                  (not (concept-idea-has-resources)))
             (concept-goto-next-data-concept))
            (t (error "This relationship block condition should not have been reached!")))
    (cond ((or (concept-on-resource-line)
               (concept-on-attribute-line))
           (concept-goto-next-exposition))
          ((and (concept-on-exposition-line)
                (not (concept-on-last-line-in-block-p)))
           (concept-goto-next-exposition))
        ((and (concept-on-last-line-in-block-p)
              (concept-idea-has-more-resources))
         (concept-goto-next-exposition))
        ((and (concept-on-last-line-in-block-p)
              (not (concept-idea-has-more-resources)))
         (concept-goto-next-data-concept))
        (t (error "This resource block condition should not have been reached!")))))

(defvar concept-focus-editing-history nil
  "History for the concept map editing tools.")

(defvar concept-resource-editing-history nil
  "History for the concept map editing tools.")

(defvar concept-attribute-editing-history nil
  "History for the concept map editing tools.")

(defvar concept-relationship-editing-history nil
  "History for the concept map editing tools.")

(defvar concept-concept-editing-history nil
  "History for the concept map editing tools.")

(defvar concept--edit-group-restriction-failed-msg
    "Replace failed to pass group name restrictions"
  "Editing in the buffur failed due to group restrictions.")

(defvar concept--edit-is-the-same-msg
  "No changes found during edit!"
  "No changes were found. Let the user know.")

(defun concept-edit-focus ()
  "Edit the current focus concept and replace it with a new one if valid."
  (interactive)
  (save-excursion
    (concept-goto-current-focus)
    (let* ((candidates (concept-find-all-concepts))
           (old-text (concept-current-focus))
           (new-text
            (string-trim
             (concept-read-string-with-completion
              "Subject: " candidates
              old-text 'concept-focus-editing-history old-text)))
           (focus-regexp concept-group-name-regexp))
      (cond ((equal old-text new-text)
             (message concept--edit-is-the-same-msg))
            ((string-match-p focus-regexp new-text)
             (beginning-of-line)
             (kill-line)
             (insert "~ " new-text))
            (t (message concept--edit-group-restriction-failed-msg)))))
  (end-of-line))

(defun concept-edit-resource ()
  "Edit the current resource block and replace it with a new one if valid."
  (interactive)
  (when (concept-in-resource-block)
    (save-excursion
      (concept-goto-current-resource)
      (let* ((candidates (concept-find-all-resources))
             (old-text (concept-current-resource))
             (new-text
              (string-trim
               (concept-read-string-with-completion
                "Resource: " candidates
                old-text 'concept-resource-editing-history old-text)))
             (resource-regexp concept-group-name-regexp))
        (cond ((equal old-text new-text)
               (message concept--edit-is-the-same-msg))
              ((string-match-p resource-regexp new-text)
               (beginning-of-line)
               (kill-line)
               (insert "@ " new-text))
              (t (message concept--edit-group-restriction-failed-msg)))))
    (end-of-line)))

(defun concept-edit-data-concept ()
  "Edit the current resource block and replace it with a new one if valid."
  (interactive)
  (when (concept-on-data-concept-line)
    (let* ((candidates (concept-find-all-concepts))
           (old-text (concept-current-concept))
           (new-text
            (string-trim
             (concept-read-string-with-completion
              "Object: " candidates
              old-text 'concept-concept-editing-history old-text)))
           (concept-regexp concept-group-name-regexp))
      (cond ((equal old-text new-text)
             (message concept--edit-is-the-same-msg))
            ((string-match-p concept-regexp new-text)
             (beginning-of-line)
             (kill-line)
             (insert "| " new-text))
            (t (message concept--edit-group-restriction-failed-msg))))
    (end-of-line)))

(defun concept-edit-relationship ()
  "Edit the current resource block and replace it with a new one if valid."
  (interactive)
  (when (and (concept-in-relationship-block)
             (not (concept-on-focus-line)))
    (when (concept-on-data-concept-line)
      (concept-goto-last-relationship))
    (save-excursion
      (let* ((candidates (concept-find-all-relationships))
             (old-text (concept-current-relationship))
             (new-text
              (string-trim
               (concept-read-string-with-completion
                "Relationship: " candidates
                old-text 'concept-relationship-editing-history old-text)))
             (relationship-regexp concept-group-name-regexp))
        (cond ((equal old-text new-text)
               (message concept--edit-is-the-same-msg))
              ((string-match-p relationship-regexp new-text)
               (beginning-of-line)
               (re-search-forward "^| +:" (line-end-position) t)
               (kill-line)
               (insert new-text))
              (t (message concept--edit-group-restriction-failed-msg)))))
    (end-of-line)))

(defun concept-edit-keyword ()
  "Edit the current resource block and replace it with a new one if valid."
  (interactive)
  (when (and (concept-in-resource-block)
             (not (concept-on-resource-line)))
    (when (concept-on-exposition-line)
      (concept-goto-last-attribute))
    (save-excursion
      (let* ((candidates (concept-find-all-attributes))
             (old-text (concept-current-attribute))
             (new-text
              (string-trim
               (concept-read-string-with-completion
                "Keyword: " candidates
                old-text 'concept-attribute-editing-history old-text)))
             (keyword-regexp concept-group-name-regexp))
        (cond ((equal old-text new-text)
               (message "No changes were found between this edit and the original text!"))
              ((string-match-p keyword-regexp new-text)
               (beginning-of-line)
               (re-search-forward "^| +" (line-end-position) t)
               (kill-line)
               (insert new-text ":"))
              (t (message concept--edit-group-restriction-failed-msg)))))
    (end-of-line)))

(defun concept-pick-needed-data-delimiters (text)
  "Pick the simplest pair of delimiters needed to store the string in a concept map."
  (cond ((not (string-match-p "[{}]" text))
         "{}")
        ((not (or (string-match-p "\\]" text)
                  (string-match-p "\\[" text)))
         "[]")
        (t "‘’")))

(defvar concept-editing-exposition-history nil
  "History for the concept map editing tools relevant to expository data.")

(defun concept-edit-exposition ()
  "Edit the current piece of expository data and replace the previous entry."
  (interactive)
  (when (and (concept-in-resource-block)
             (concept-on-exposition-line))
    (save-excursion
      (let* ((keyword (concept-current-attribute))
             (candidates (concept-find-all-expositions keyword))
             (old-text (concept-current-exposition))
             (new-text
              (string-trim
               (concept-read-string-with-completion
                "Data: " candidates
                old-text 'concept-editing-exposition-history old-text)))
             (needed-delims (concept-pick-needed-data-delimiters new-text)))
        (when (not (equal old-text new-text))
          (beginning-of-line)
          (re-search-forward "^| +" (line-end-position) t)
          (kill-line)
          (insert needed-delims)
          (search-forward (substring needed-delims 0 1))
          (insert new-text))))
    (end-of-line)))

(defun concept-edit-line-dwim ()
  "Edit the line at point in the concept map. However that is done!"
  (interactive)
  (cond ((concept-on-focus-line)
         (concept-edit-focus))
        ((concept-on-resource-line)
         (concept-edit-resource))
        ((concept-on-data-concept-line)
         (concept-edit-data-concept))
        ((concept-on-exposition-line)
         (concept-edit-exposition))
        ((concept-on-relationship-line)
         (concept-edit-relationship))
        ((concept-on-attribute-line)
         (concept-edit-keyword))))

(defun concept-edit-group-dwim ()
  "Edit the parent group name for the piece of data at point."
  (interactive)
  (cond ((concept-on-data-concept-line)
         (concept-edit-relationship))
        ((concept-on-exposition-line)
         (concept-edit-keyword))
        ((concept-on-focus-line)
         (concept-edit-focus))
        ((concept-on-resource-line)
         (concept-edit-resource))
        ((concept-on-attribute-line)
         (forward-line)
         (concept-edit-exposition))))

(defun concept-edit-dwim (arg)
  "Edit the thing I want to edit relevant to the current point."
  (interactive "P")
  (if (null arg)
      (concept-edit-line-dwim)
    (concept-edit-group-dwim)))

(defun concept-map-export-to-table (&optional sep)
  "Convert a concept map into a TSV table.
This table is fairly convenient to work with from `igraph'."
  (interactive)
  (unless sep (setq sep "\t"))
  (when (derived-mode-p 'concept-mode)
    (let ((cbuf (current-buffer))
          (nbuf (get-buffer-create "*concept-map-export*")))
      (with-current-buffer nbuf
        (erase-buffer)
        (concept-insert-delimited
         sep "idea" "block" "type" "parent" "child" "link"))
      (with-current-buffer cbuf
        (goto-char (point-min))
        (while (concept-map-has-more-data-concepts-or-exposition-lines)
          (concept-goto-next-data-concept-or-exposition-line)
          (cond ((concept-on-concept-line)
                 (let ((idea          (concept-current-focus-position))
                       (type         "relationship")
                       (block        (concept-current-focus-position))
                       (subject     (concept-current-focus))
                       (relationship (concept-current-relationship))
                       (object       (concept-current-concept)))
                   (with-current-buffer nbuf
                     (concept-insert-delimited
                      sep idea block type subject object relationship))))
                ((concept-on-exposition-line)
                 (let ((idea           (concept-current-focus-position))
                       (type           "resource")
                       (block          (concept-current-resource-position))
                       (resource       (concept-current-resource-name))
                       (keyword        (concept-current-attribute))
                       (data           (concept-get-expository-data)))
                   (with-current-buffer nbuf
                     (concept-insert-delimited
                      sep idea block type resource data keyword))))
                (t (error "This should never get triggered!"))))
        (pop-to-buffer nbuf)))))

(defun concept-map-export-to-gexf ()
  (when (derived-mode-p 'concept-mode)
    (concept-map-export-to-table)
    (let ((buf (get-buffer "*concept-map-export*")))
      (concept-table-export-to-gexf))))

(defun concept-table-get--helper (field)
  (when (and (string= (buffer-name) "*concept-map-export*")
             (< 1 (line-number-at-pos (point))))
    (let ((line (concept-current-line)))
      (with-temp-buffer
        (insert line)
        (shell-command-on-region
         (point-min)
         (point-max)
         (format "cut -f%d" field)
         nil
         t)
        (string-trim-right ; TODO: probably don't need this anymore!
         (buffer-string))))))

(defun concept-table-get-parent ()
  "Get parent concept name on TSV line."
  (concept-table-get--helper 4))

(defun concept-table-get-child ()
  "Get parent concept name on TSV line."
  (concept-table-get--helper 5))

(defun concept-table-get-link ()
  "Get parent concept name on TSV line."
  (concept-table-get--helper 6))

(defvar concept-gephi-template
  "<gexf xmlns=\"http://gexf.net/1.3\"
       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"
       xsi:schemaLocation=\"http://gexf.net/1.3
                           http://gexf.net/1.3/gexf.xsd\"
       version=\"1.3\">
  <meta lastmodifieddate=\"2009-03-20\">
    <creator>Gephi.org</creator>
    <description>A sample GEXF file</description>
  </meta>
  <graph mode=\"static\" defaultedgetype=\"directed\">
    <nodes>
    NNNN
    </nodes>
    <edges>
    RRRR
    </edges>
  </graph>
</gexf>
"
  "Gephi GEXF template")

(defun concept-table-export-to-gexf ()
  "Export the relationship block data in the exported TSV table to GEXF."
  (interactive)
  (when (string= (buffer-name) "*concept-map-export*")
    (goto-char (point-min))
    (forward-line)
    (keep-lines "	relationship	" (line-beginning-position) (point-max))
    (let* ((n 0)
           (e 0)
           (gbuf (get-buffer-create "*relationship-export-gexf*"))
           (nodes (make-hash-table :test #'equal))
           (make-node
            (lambda (id lbl)
              ;; TODO: Would be nice to directly reference the lexical gbuf
              (let ((gbuf (get-buffer "*relationship-export-gexf*")))
                (with-current-buffer gbuf
                  (goto-char (point-min))
                  (search-forward "NNNN")
                  (beginning-of-line)
                  (open-line 1)
                  (insert "    ")
                  (insert "<node id=\"" (number-to-string id)
                          "\" label=\"" (string-replace "-" " " (xml-escape-string lbl))  "\" />")))))
           (make-edge
            (lambda (src tgt lbl)
              ;; TODO: Would be nice to directly reference the lexical gbuf
              (let ((gbuf (get-buffer "*relationship-export-gexf*")))
                (with-current-buffer gbuf
                  (goto-char (point-min))
                  (search-forward "RRRR")
                  (beginning-of-line)
                  (open-line 1)
                  (insert "    ")
                  (insert "<edge source=\"" (number-to-string src)
                          "\" target=\""    (number-to-string tgt)
                          "\" label=\""     (xml-escape-string lbl)
                          "\" />"))))))
      (with-current-buffer gbuf
        (erase-buffer)
        (insert concept-gephi-template))
      (while (not (eobp))
        (let ((parent (concept-table-get-parent))
              (child  (concept-table-get-child))
              (link   (concept-table-get-link)))
          (when (not (map-contains-key nodes parent))
            (setq n (1+ n))
            (puthash parent n nodes)
            (funcall make-node n parent))
          (when (not (map-contains-key nodes child))
            (setq n (1+ n))
            (puthash child n nodes)
            (funcall make-node n child))
          (let ((src (gethash parent nodes))
                (tgt (gethash child  nodes)))
            (funcall make-edge src tgt link)))
        (forward-line))
      (with-current-buffer gbuf
        (goto-char (point-min))
        (search-forward "NNNN")
        (kill-whole-line)
        (search-forward "RRRR")
        (kill-whole-line)
        (goto-char (point-min)))
      (pop-to-buffer gbuf))))

(defun concept-map-check-parse ()
  "Test whether the current concept map parses successfully.
If it doesn't parse, move the point to where the first failure is.
This function can be slow to execute on large buffers."
  (interactive)
  (condition-case error-signal
      (save-excursion
        (goto-char (point-min))
        (and (peg-parse
              (concept-map
               (and (bob) (+ idea) (* whitespace) (eob)))
              (whitespace (or " " "\n" "\t"))
              (idea
               (and subject
                    (+ (and relationship-group (+ object)))
                    (* (and resource-group
                            (+ (and attribute-group
                                    (+ (and attribute))))))))
              (subject
               (and subject-intro group-name ending))
              (group-name
               (substring (and (+ (not disallowed) (any))
                               (* (and (+ ":") (+ (not disallowed) (any)))))))
              (disallowed (or " " ":" ";" "\t" "\n"))
              (relationship-group
               (and data-intro ":" relationship ending))
              (relationship group-name)
              (data-intro     (and (bol) "|" (+ " ")))
              (resource-intro (and (bol) "@" (+ " ")))
              (subject-intro  (and (bol) "~" (+ " ")))
              (ending (and (* " ") (or "\n" (eob))))
              (object
               (and data-intro concept ending))
              (resource-group
               (and resource-intro resource ending))
              (resource group-name)
              (concept  group-name)
              (keyword  group-name)
              (attribute-group (and data-intro keyword ":" ending))
              (attribute
               (and data-intro data ending))
              (data (or braced-data bracketed-data unicode-data))
              (braced-data
               (and "{" braced-contents "}"))
              (braced-contents
               (substring (* (not (or "{" "}" "\n")) (any))))
              (bracketed-data
               (and "[" bracketed-contents "]"))
              (bracketed-contents
               (substring (* (not (or "[" "]" "\n")) (any))))
              (unicode-data
               (and "‘" unicode-contents "’"))
              (unicode-contents
               (substring (* (not (or "‘" "’" "\n")) (any)))))
             (message "Successful Parse!")
             t))
    (peg-search-failed
     (goto-char (nth 1 error-signal))
     (user-error "Parse failed at point!"))))

(defun concept-map-grammar-parses-p ()
  "Return t if the current concept map parses, otherwise return nil.
On failure, leave point at the first parse error."
  (let ((inhibit-message t))
    (save-excursion
      (condition-case nil
          (concept-map-check-parse)
        (user-error
         nil)))))

(defvar-local concept-map-network-is-stale
    nil
  "Declare the network to be stale.
The default intended behavior is that once there have been changes to
the buffer, check whether those changes concern relationship blocks. If
they do, then update the network hash table.

If there have been complex changes to the buffer, then remake the whole
network hash table from scratch. A complex change could be as simple as
making an addition and a deletion or it could involve making additions
to more than one relationship block. It will depend on how reliably we
can detect the relationship blocks. Deleting a single line or even a set
of contiguously ordered lines might not be a complex change as long as
those lines share a single relationship block.

If only a few additions were made on data lines inside of relationship
blocks, then add those concepts to the existing hash table incrementing
their child counts for each relevant parent. If a single deletion or a
set of contiguous deletions all within a shared relationship block and
all concerning data concepts was made, then peruse the child concept
count associated with the parent concept key of that relationship block
and decrement them. If a child concept count was originally 1, then
remove that child concept from the value list and set it to `nil' or 0.")

(defvar-local concept-map-should-update-stale-network
    t
  "Declare that stale networks should be updated.
Setting this variable to `nil' can be useful for debugging.")

(defface concept-mode-line-error-face
  '((t (:inherit (mode-line error)
        :inverse-video t
        :weight bold)))
  "Face for a stale Concept network.")

(defun concept-mode-line-face ()
  "Change the face of the mode line depending on whether the network is up-to-date."
  (when concept-map-network-is-stale
      'concept-mode-line-error-face))

(defvar-local concept-map-snapshot-diff-buffer
    nil
  "This holds a reference to the diff buffer associated with the snapshot buffer")

(defvar-local concept-map-snapshot-temp-file
    nil
  "Temporary file path for the snapshot file during the last diff.")

(defvar-local concept-map-source-temp-file
    nil
  "Temporary file path for the concept map source file during the last diff.")

(defvar-local concept-map-snapshot-diff-buffer
    nil
  "Buffer which holds the `snapshot' to `source' diff.")

(defun concept-diff--generate-new-buffer (source)
  (generate-new-buffer
   (format "*concept-map-diff:%s*"
           (buffer-name source))))

(defun concept-diff-goto-source ()
  "Jump to the corresponding source or snapshot buffer line."
  (interactive)
  (concept-diff--assert-diff-mode)
  (unless (and (buffer-live-p concept-map-snapshot-buffer)
               (buffer-live-p concept-map-concept-buffer))
    (user-error "This doesn't appear to be a conceptual diff buffer. Aborting!"))
  (save-excursion
    (beginning-of-line)
    (cond ((looking-at "^[+]")
           (let ((source-line (concept-diff--find-line-number-in-source)))
             (switch-to-buffer concept-map-concept-buffer)
             (concept--goto-line source-line)))
          ((looking-at "^-")
           (let ((snapshot-line (concept-diff--find-line-number-in-snapshot)))
             (switch-to-buffer concept-map-snapshot-buffer)
             (concept--goto-line snapshot-line)))
          ((looking-at "^ ")
           (let ((source-line (concept-diff--find-line-number-in-source)))
             (switch-to-buffer concept-map-concept-buffer)
             (concept--goto-line source-line)))
          (t
           (user-error "The selected line is not in either the `source' or `snapshot' buffers. Aborting!")))))

(defun concept-map-diff-snapshot-and-source ()
  "View the diff of the current concept map against it's snapshot buffer."
  (interactive)
  (when (derived-mode-p 'concept-mode)
    (unless (and (buffer-live-p concept-map-snapshot-buffer)
                 (buffer-live-p concept-map-concept-buffer))
      (error "For some reason the links to the snapshot and source buffers are broken. Aborting!"))
    (when (null concept-map-snapshot-diff-buffer)
      (setq concept-map-snapshot-diff-buffer
            (concept-diff--generate-new-buffer concept-map-concept-buffer)))
    (diff-no-select
     concept-map-snapshot-buffer
     concept-map-concept-buffer
     "-u"
     nil
     concept-map-snapshot-diff-buffer)
    (let ((source   concept-map-concept-buffer)
          (snapshot concept-map-snapshot-buffer))
      (with-current-buffer concept-map-snapshot-diff-buffer
        (concept-diff--set-snapshot-and-source-buffers snapshot source))
      (switch-to-buffer concept-map-snapshot-diff-buffer))))

(defun concept-line-classification ()
  "Compute the classification for the current line."
  (when (derived-mode-p 'concept-mode)
    (cond ((concept-in-relationship-block)
           (cond ((concept-on-focus-line)
                  'focus-concept)
                 ((concept-on-relationship-line)
                  'relationship)
                 ((concept-on-data-concept-line)
                  'data-concept)))
          ((concept-in-resource-block)
           (cond ((concept-on-resource-line)
                  'resource-concept)
                 ((concept-on-attribute-line)
                  'attribute)
                 ((concept-on-exposition-line)
                  'exposition)))
          (t (error "This is a program logic bug!")))))

(defun concept-visit-lines-one-at-a-time (&optional line-numbers)
  "Visit LINE-NUMBERS one at a time, waiting for the `n` key to be pressed.

LINE-NUMBERS should be a list of 1-based line numbers, such as
`(10 25 42)`.  If omitted or nil, read the list from the minibuffer.
Press `q` to quit.

This is a helper function to interactively validate the results of
`concept-map-changes-from-last-snapshot'."
  (interactive
   (list nil))
  (setq line-numbers
        (or line-numbers
            (read
             (read-string "Line numbers: "))))
  (let ((original-point (point))
        (continue t))
    (unwind-protect
        (dolist (line-number line-numbers)
          (when continue
            (goto-char (point-min))
            (forward-line (1- line-number))
            (recenter)
            (message "Line %d — press n for next, q to quit"
                     line-number)
            (let ((key (read-key)))
              (while (not (memq key '(?n ?q)))
                (beep)
                (message "Press n for next, or q to quit")
                (setq key (read-key)))
              (when (eq key ?q)
                (setq continue nil)))))
      (goto-char original-point))))

(defun concept-diff--previously-shared-line ()
  "Find the previously shared line in current unified diff output hunk.

At the top of the buffer there is no previously shared line."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (concept-diff--assert-not-hunk-header)
    (when (looking-at "^[+-]")
      (re-search-backward "^ " nil t)) ; TODO: should I move back to the first ^+?
    (list
     (line-number-at-pos (point))
     (concept-diff--find-line-number-in-snapshot)
     (concept-diff--find-line-number-in-source))))

(defun concept-diff--first-line-in-edit ()
  "Find the first line of a group of edited lines in a diff hunk."
  (concept-diff--assert-diff-mode)
  (concept-diff--assert-not-hunk-header)
  (save-excursion
    (beginning-of-line)
    (when (looking-at "^[+-]")
      (cond ((looking-at "^+")
             (re-search-backward "^[^+]")
             (if (looking-at "^ ")
                 (re-search-forward "^+")
               (re-search-backward "^[^-]")
               (re-search-forward "^-"))
             (list (line-number-at-pos (point))
                   (concept-diff--find-line-number-in-source)))
            ((looking-at "^-")
             (re-search-backward "^[^-]")
             (re-search-forward "^-")
             (list (line-number-at-pos (point))
                   (concept-diff--find-line-number-in-snapshot)))))))

(defun concept-diff--last-line-in-edit ()
  "Find the last line of the current edit in the unified diff output hunk."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (beginning-of-line)
    (when (looking-at "^[+-]")
      (cond ((looking-at "^+")
             (re-search-forward "^[^+]")
             (re-search-backward "^+")
             (list (line-number-at-pos (point))
                   (concept-diff--find-line-number-in-source)))
            ((looking-at "^-")
             (re-search-forward "^[^-]")
             (beginning-of-line)
             (cond ((looking-at "^ ")
                    (re-search-backward "^-")
                    (list (line-number-at-pos (point))
                          (concept-diff--find-line-number-in-snapshot)))
                   (t
                    (re-search-forward "^[^+]")
                    (re-search-backward "^[+]")
                    (list (line-number-at-pos (point))
                          (concept-diff--find-line-number-in-source)))))))))

(defun concept--sequence-edit-distance (a b)
  "Return Damerau-Levenshtein edit distance between vectors A and B.
Insertion, deletion, replacement, and adjacent transposition each cost 1."
  (let* ((n (length a))
         (m (length b))
         (d (make-vector (1+ m) nil)))
    (dotimes (i (1+ m))
      (aset d i (make-vector (1+ n) 0)))
    (dotimes (i (1+ m))
      (aset (aref d i) 0 i))
    (dotimes (j (1+ n))
      (aset (aref d 0) j j))
    (dotimes (i m)
      (dotimes (j n)
        (let* ((row (1+ i))
               (col (1+ j))
               (cost (if (equal (aref b i) (aref a j)) 0 1))
               (value
                (min
                 (1+ (aref (aref d (1- row)) col))
                 (1+ (aref (aref d row) (1- col)))
                 (+ cost (aref (aref d (1- row)) (1- col))))))
          (when (and (> i 0) (> j 0)
                     (equal (aref a (1- j)) (aref b i))
                     (equal (aref a j) (aref b (1- i))))
            (setq value (min value (+ 1 (aref (aref d (- row 2)) (- col 2))))))
          (aset (aref d row) col value))))
    (aref (aref d m) n)))

(defun concept-word-edit-distance (this-concept that-concept)
  "Return word-level Damerau-Levenshtein edit distance between two
hyphenated phrases.  E.g. \"foo-bar-baz\" vs \"bar-foo-baz\" is 1."
  (concept--sequence-edit-distance
   (vconcat (split-string this-concept "-" t))
   (vconcat (split-string that-concept "-" t))))

(defun concept-diff--assert-not-hunk-header ()
  (beginning-of-line)
  (when (looking-at "^@@")
    (user-error "This function is supposed to be called inside the body of a hunk.")))

(defun concept--line-edit-distance (old-lines new-lines)
  "Return line-level Damerau-Levenshtein edit distance.

Insertion, deletion, replacement, and adjacent transposition operations
each cost 1."
  ;; TODO: implement in terms of concept--sequence-edit-distance
  ;;       (concept--sequence-edit-distance (vconcat old-lines) (vconcat new-lines))
  (let* ((a (vconcat old-lines))
         (b (vconcat new-lines))
         (n (length a))
         (m (length b))
         (d (make-vector (1+ m) nil)))
    (dotimes (i (1+ m))
      (aset d i (make-vector (1+ n) 0)))
    (dotimes (i (1+ m))
      (aset (aref d i) 0 i))
    (dotimes (j (1+ n))
      (aset (aref d 0) j j))
    (dotimes (i m)
      (dotimes (j n)
        (let* ((row (1+ i))
               (col (1+ j))
               (cost (if (equal (aref b i) (aref a j)) 0 1))
               (value
                (min
                 (1+ (aref (aref d (1- row)) col))
                 (1+ (aref (aref d row) (1- col)))
                 (+ cost
                    (aref (aref d (1- row)) (1- col))))))
          (when (and (> i 0)
                     (> j 0)
                     (equal (aref a (1- j)) (aref b i))
                     (equal (aref a j) (aref b (1- i))))
            (setq value
                  (min value
                       (+ 1
                          (aref (aref d (- row 2))
                                (- col 2))))))
          (aset (aref d row) col value))))
    (aref (aref d m) n)))

(defun concept-diff--line-kind ()
  "Return the diff marker for the current line, or nil.

The result is one of `?+', `?-', `? ', `?\\\\', or nil."
  (when (> (line-end-position) (line-beginning-position))
    (let ((char (char-after (line-beginning-position))))
      (when (memq char '(?+ ?- ?  ?\\))
        char))))

(defun concept-diff--add-line (marker text old-lines new-lines keep-context)
  "Add TEXT, whose diff MARKER is given, to OLD-LINES and NEW-LINES.

Return the updated pair of lists."
  (cond ((= marker ?-)
         (list (cons text old-lines) new-lines))
        ((= marker ?+)
         (list old-lines (cons text new-lines)))
        ((and (= marker ? ) keep-context)
         (list (cons text old-lines)
               (cons text new-lines)))
        (t
         (list old-lines new-lines))))

(defun concept-diff--lines-to-edit (beg end keep-context)
  "Convert diff lines from BEG through END into an old/new pair."
  (let ((old-lines nil)
        (new-lines nil))
    (save-excursion
      (goto-char beg)
      (while (< (point) end)
        (let ((marker (concept-diff--line-kind)))
          (when marker
            (let* ((text (buffer-substring-no-properties
                          (min (1+ (line-beginning-position))
                               (line-end-position))
                          (line-end-position)))
                   (result (concept-diff--add-line
                            marker text old-lines new-lines
                            keep-context)))
              (setq old-lines (car result)
                    new-lines (cadr result)))))
        (forward-line 1)))
    (list (nreverse old-lines)
          (nreverse new-lines))))

(defun concept-diff--hunk-body-end ()
  "Return the end position of the hunk whose header is at point."
  (save-excursion
    (forward-line 1)
    (while (and (not (eobp))
                (not (looking-at "^@@"))
                (concept-diff--line-kind))
      (forward-line 1))
    (point)))

(defun concept-diff--edit-bounds-at-point ()
  "Return `(BEG . END)' for the changed-line group at point."
  (unless (memq (concept-diff--line-kind) '(?+ ?-))
    (user-error "Point is not on an added or removed diff line"))
  (let (beg end)
    (save-excursion
      (beginning-of-line)
      (while (and (not (bobp))
                  (progn
                    (forward-line -1)
                    (memq (concept-diff--line-kind) '(?+ ?-))))
        nil)
      ;; We may have stepped onto the line before the edit.
      (unless (memq (concept-diff--line-kind) '(?+ ?-))
        (forward-line 1))
      (setq beg (point))
      (while (and (not (eobp))
                  (memq (concept-diff--line-kind) '(?+ ?-)))
        (forward-line 1))
      (setq end (point)))
    (cons beg end)))

(defun concept-diff--hunk-header-p ()
  "Return non-nil if point is on a unified-diff hunk header."
  (save-excursion
    (beginning-of-line)
    (looking-at "^@@")))

(defun concept-diff-edited-lines-in-region (beg end)
  "Return old and new diff lines selected by the current context.

If the region is active, return the selected diff lines. If point is on
a hunk header, return the complete hunk, including context lines in both
returned lists. Otherwise, point must be on an added or removed line,
and the contiguous added/removed edit containing point is returned.

The result has the form:

    (OLD-LINES NEW-LINES)

where each element is a list of line strings without diff prefixes. If
placed on a context line, this returns `(list nil nil)'."
  (interactive
   (if (use-region-p)
       (list (region-beginning) (region-end))
     (list nil nil)))
  (let (result)
    (cond
     ;; An active region takes precedence.
     ((and beg end)
      (setq result
            (concept-diff--lines-to-edit beg end t)))
     ;; Point is on a hunk header: return the whole hunk.
     ((concept-diff--hunk-header-p)
      (let ((hunk-beg (save-excursion
                        (forward-line 1)
                        (point)))
            (hunk-end (concept-diff--hunk-body-end)))
        (setq result
              (concept-diff--lines-to-edit hunk-beg hunk-end t))))
     ((eq (concept-diff--line-kind) 32)
      (setq result
            (list nil nil)))
     ;; Otherwise return the edit containing point.
     (t
      (let* ((bounds (concept-diff--edit-bounds-at-point))
             (edit-beg (car bounds))
             (edit-end (cdr bounds)))
        (setq result
              (concept-diff--lines-to-edit edit-beg edit-end nil)))))
    (when (called-interactively-p 'interactive)
      (message "%S" result))
    result))

(defun concept-diff-edit-size (beg end)
  "Return the line-edit distance for the selected diff content.

With an active region, this measures the selected lines. On a hunk
header, measure the entire hunk, including context lines. On an added
or removed line, measure the contiguous edit containing point."
  (interactive
   (if (use-region-p)
       (list (region-beginning) (region-end))
     (list nil nil)))
  (let* ((lines (concept-diff-edited-lines-in-region beg end))
         (old-lines (car lines))
         (new-lines (cadr lines))
         (distance (concept--line-edit-distance old-lines new-lines)))
    (when (called-interactively-p 'interactive)
      (message "%d" distance))
    distance))

(defun concept-diff--first-line-in-change-group ()
  "Find the first line sharing the same change symbol in the diff hunk.
As with `concept-diff--last-line-in-change-group', this reports both
the line in the `diff' buffer as well as the line in either the
`snapshot' or `source' buffers, depending on whether the line is in an
insertion group or a deletion group.

What is a `change group'? There are two possible definitions for a
change group. It could be contiguous block of additions or a contiguous
block of deletions. Or, it could be a contiguous block of deletions
followed by additions as in a replacement situation. The eliminate
confusion, we make some additional terminology.

A contiguous group of one or more lines corresponding to edits creates a
change group. There are addition change groups, deletion change groups,
and replacement/modification change groups.

Note that is is different from, but related to, looking at an edit. An
edit is a more general operation. An edit looks at a whole contiguous
block of changes in the buffer. A change group corresponds to a smaller
unit, which only sometimes corresponds to an edit in the case of pure
insertions or deletions."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (concept-diff--assert-not-hunk-header)
    (when (looking-at "^[+-]")
      (cond ((looking-at "^+")
             (re-search-backward "^[^+]")
             (re-search-forward "^+")
             (list (line-number-at-pos (point))
                   (concept-diff--find-line-number-in-source)))
            ((looking-at "^-")
             (re-search-backward "^[^-]")
             (re-search-forward "^-")
             (list (line-number-at-pos (point))
                   (concept-diff--find-line-number-in-snapshot)))))))

(defun concept-diff--last-line-in-change-group ()
  "Find the last line sharing the same change symbol in the unified diff output hunk.
As with `concept-diff--first-line-in-change-group', this reports both
the line in the `diff' buffer as well as the line in either the
`snapshot' or `source' buffers, depending on whether the line is in an
insertion group or a deletion group."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (beginning-of-line)
    (when (looking-at "^[+-]")
      (cond ((looking-at "^+")
             (re-search-forward "^[^+]")
             (re-search-backward "^+")
             (list (line-number-at-pos (point))
                   (concept-diff--find-line-number-in-source)))
            ((looking-at "^-")
             (re-search-forward "^[^-]")
             (re-search-backward "^-")
             (list (line-number-at-pos (point))
                   (concept-diff--find-line-number-in-snapshot)))))))

(defun concept-diff--find-line-number-in-snapshot ()
  "Find the associated line number of the diff line in the snapshot buffer."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (beginning-of-line)
    (when (looking-at "^[ -]")
      (let* ((pt (point))
             (diff-line-number (line-number-at-pos pt))
             line-number)
        (re-search-backward "^@@") ; this puts us at the beginning of the header line
        (let ((hunk-header (buffer-substring-no-properties (line-beginning-position) (line-end-position))))
          (or (string-match "^@@ -\\([0-9]+\\)\\(?:,[0-9]+\\)? +\\+\\([0-9]+\\)" hunk-header)
              (error "Unexpected format for hunk header: %s" hunk-header))
          (let ((snapshot-start
                 (string-to-number
                  (match-string 1 hunk-header))))
            (setq line-number snapshot-start)
            (forward-line)
            (while (not (eq (line-number-at-pos (point)) diff-line-number))
              (when (looking-at "^[ -]")
                (setq line-number (1+ line-number)))
              (forward-line)))
            line-number)))))

(defun concept-diff--find-line-number-in-source ()
  "Find the associated line number of the diff line in the source buffer."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (concept-diff--assert-not-hunk-header)
    (when (looking-at "^[+ ]")
      (let* ((pt (point))
             (diff-line-number (line-number-at-pos pt))
             line-number)
        (re-search-backward "^@@") ; this puts us at the beginning of the header line
        (let ((hunk-header (buffer-substring-no-properties (line-beginning-position) (line-end-position))))
          (or (string-match "^@@ -\\([0-9]+\\)\\(?:,[0-9]+\\)? +\\+\\([0-9]+\\)" hunk-header)
              (error "Unexpected format for hunk header: %s" hunk-header))
          (let ((snapshot-start
                 (string-to-number
                  (match-string 2 hunk-header))))
            (setq line-number snapshot-start)
            (forward-line)
            (while (not (eq (line-number-at-pos (point)) diff-line-number))
              (when (looking-at "^[+ ]")
                (setq line-number (1+ line-number)))
              (forward-line)))
          line-number)))))

(defun concept-diff--next-shared-line ()
  "Find the next shared line in unified diff output.
This returns a list of three line numbers. The first is the line number
in the `diff' buffer. The second is the line number in the `snapshot'
buffer, and the third is the line number in the `source' buffer.

See also the procedure `concept-diff--previously-shared-line' which does
the almost the same, but in the other direction."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (concept-diff--assert-not-hunk-header)
    (when (looking-at "^[+-]")
      (re-search-forward "^ " nil t)) ; TODO: Should I be moving forward to the last ^+?
    (concept-diff--assert-not-hunk-header)
    (list
     (line-number-at-pos (point))
     (concept-diff--find-line-number-in-snapshot)
     (concept-diff--find-line-number-in-source))))

(defun concept-diff--detect-replacement ()
  "Detect that a replacement is occurring on the current line in the unified diff output.
Nil means that a replacement is not occurring. Non-nil gives where in
the replacement process you are: either `'addition' or `'deletion'."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (concept-diff--assert-not-hunk-header)
    (cond ((looking-at "^[+]")
           (re-search-backward "^[^+]")
           (and (looking-at "^-") 'addition))
          ((looking-at "^-")
           (re-search-forward "^[^-]")
           (beginning-of-line)
           (and (looking-at "^[+]") 'deletion))
          (t nil))))

(defun concept--assert-buffer-holds-concept-map ()
  (unless (or (derived-mode-p 'concept-mode)
              (derived-mode-p 'concept-map-snapshot-mode))
    (user-error "This function should be run inside of a buffer holding a concept map.")))

(defun concept--find-focus-relationship-pair-by (last-line)
  "Helper function for `concept-diff--change-group-holds-focus-relationship-pair'.
It is designed to work in either the `source' or `snapshot' buffer."
  (concept--assert-buffer-holds-concept-map)
  (catch 'both
    (while (<= (line-number-at-pos (point)) last-line)
      (cond ((concept-on-focus-line)
             (forward-line)
             (when (and (<= (line-number-at-pos (point)) last-line)
                        (concept-on-relationship-line))
               (throw 'both t)))
            (t
             (if (concept-map-has-more-concept-blocks)
                 (concept-goto-next-focus)
               (throw 'both nil)))))
    nil))

(defun concept-diff--change-group-holds-focus-relationship-pair ()
  "See if a change group has both a focus line and a relationship line.

The relationship line must immediately follow the focus line for this to
be true. This is a necessary result of a merge or split occurring. When
a merge occurs, a deletion change group holds the pair. When a split
occurs, the insertion group holds the pair.

It's possible that during a replacement operation, both the deletion and
insertion change groups hold the pair. However, the final decision as to
whether a merge or split has occurred is not up to this function, but to
`concept-diff--detect-merge' or `concept-diff--detect-split'. This is
but a hopefully useful helper function.

This involves looking at either the `snapshot' or `source' buffers
depending on what type of change group the point is on."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (beginning-of-line)
    (when (looking-at "^[+-]")
      (cond ((looking-at "^-")
             (let ((first-line (nth 1 (concept-diff--first-line-in-change-group)))
                   (last-line  (nth 1 (concept-diff--last-line-in-change-group))))
               (with-current-buffer concept-map-snapshot-buffer
                 (concept--goto-line first-line)
                 (concept--find-focus-relationship-pair-by last-line))))
            ((looking-at "^[+]")
             (let ((first-line (nth 1 (concept-diff--first-line-in-change-group)))
                   (last-line  (nth 1 (concept-diff--last-line-in-change-group))))
               (with-current-buffer concept-map-concept-buffer
                 (save-excursion
                   (concept--goto-line first-line)
                   (concept--find-focus-relationship-pair-by last-line)))))))))

(defun concept-diff--change-group-holds-new-focus-before-relationship ()
  "See if a change group has a new focus line before a relationship line.
The relationship line must immediately follow the focus line as the next
shared line for this to be true for a split to have possibly
occurred. This test only makes sense within an insertion change block."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (concept-diff--assert-not-hunk-header)
    (when (looking-at "^[+]")
      (when (not (concept-diff--detect-replacement))
        (let ((last-line   (nth 1 (concept-diff--last-line-in-edit)))
              (next-shared (nth 2 (concept-diff--next-shared-line))))
          (with-current-buffer concept-map-concept-buffer
            (save-excursion
              (concept--goto-line next-shared)
              (and (concept-on-relationship-line)
                   (progn
                     (forward-line -1)
                     (and (concept-on-focus-line)
                          (eq last-line (line-number-at-pos (point)))))))))))))

(defun concept-diff--only-idea-extension ()
  "Detect when an edit merely extends an existing relationship block."
  (concept-diff--assert-diff-mode)
  (catch 'met
    (save-excursion
      (beginning-of-line)
      (and (looking-at "^[+]")
           (not (concept-diff--detect-replacement))
           (let ((first-line (nth 1 (concept-diff--first-line-in-edit)))
                 (last-line  (nth 1 (concept-diff--last-line-in-edit))))
             (with-current-buffer concept-map-concept-buffer
               (save-excursion
                 (concept--goto-line first-line)
                 (or (while (<= (line-number-at-pos (point)) last-line)
                       (unless (or (concept-on-relationship-line)
                                   (concept-on-data-concept-line))
                         (throw 'met nil))
                       (forward-line))
                     t))))))))

(defun concept-diff--setup-keymap ()
  (let ((map (copy-keymap (current-local-map))))
    (setq-local diff-mode-map map)
    (use-local-map map)
    (define-key map (kbd "<return>") #'concept-diff-goto-source)))

(defun concept-diff--set-snapshot-and-source-buffers (&optional snapshot source)
  "Set buffer-local variables for the buffers named in a diff header.
The first `#<buffer ...>` label is treated as the `snapshot' buffer, and
the second as the `source' buffer. This is only done if these buffers
are not explicitly provided to the function."
  (concept-diff--assert-diff-mode)
  (if (and (not (null snapshot))
           (bufferp snapshot)
           (not (null source))
           (bufferp source))
      (progn
        (setq-local concept-map-snapshot-buffer snapshot
                    concept-map-concept-buffer source)
        (concept-diff--setup-keymap))
    (save-excursion
      (goto-char (point-min))
      (let* ((diff-line (buffer-substring-no-properties (line-beginning-position) (line-end-position)))
             (diff-line (replace-regexp-in-string "\\\\" "" diff-line)))
        (string-match "--label #<buffer \\(.+\\)> --label #<buffer \\(.+\\)> /tmp" diff-line)
        (when-let* ((snapshot-name (match-string 1 diff-line))
                    (source-name   (match-string 2 diff-line)))
          (let ((snapshot (get-buffer snapshot-name))
                (source   (get-buffer source-name)))
          (unless (bufferp snapshot)
            (user-error "Snapshot buffer doesn't exist: %s" snapshot-name))
          (unless (bufferp source)
            (user-error "Source buffer doesn't exist: %s" source-name))
          (setq-local concept-map-snapshot-buffer snapshot
                      concept-map-concept-buffer  source)
          (concept-diff--setup-keymap))))
      t)))

(defun concept-diff--only-new-relationship-block-insertions ()
  "Detect when an edit merely creates one or more new relationship blocks."
  (concept-diff--assert-diff-mode)
  (unless (bufferp concept-map-concept-buffer)
    (user-error "This `diff' buffer is not yet associated with a snapshot "))
  (save-excursion
    (beginning-of-line)
    (and (looking-at "^[+]")
         (not (concept-diff--detect-replacement))
         (let ((first-line  (nth 1 (concept-diff--first-line-in-edit)))
               (last-line   (nth 1 (concept-diff--last-line-in-edit)))
               (next-shared (nth 2 (concept-diff--next-shared-line))))
           (catch 'met
             (with-current-buffer concept-map-concept-buffer
               (save-excursion
                 (concept--goto-line first-line)
                 (when (not (concept-on-focus-line))
                   (throw 'met nil))
                 (concept--goto-line last-line)
                 (when (not (concept-on-data-concept-line))
                   (throw 'met nil))
                 (concept--goto-line next-shared)
                 (when (not (or (concept-on-focus-line)
                                (concept-on-resource-line)))
                   (throw 'met nil))))
             t)))))

(defun concept-diff--only-new-resource-block-insertions ()
  "Detect when an edit merely creates one or more new resource blocks."
  (concept-diff--assert-diff-mode)
  (unless (bufferp concept-map-concept-buffer)
    (user-error "This `diff' buffer is not yet associated with a snapshot "))
  (save-excursion
    (beginning-of-line)
    (and (looking-at "^[+]")
         (not (concept-diff--detect-replacement))
         (let ((first-line  (nth 1 (concept-diff--first-line-in-edit)))
               (last-line   (nth 1 (concept-diff--last-line-in-edit)))
               (next-shared (nth 2 (concept-diff--next-shared-line))))
           (catch 'met
             (with-current-buffer concept-map-concept-buffer
               (save-excursion
                 (concept--goto-line first-line)
                 (when (not (concept-on-resource-line))
                   (throw 'met nil))
                 (concept--goto-line last-line)
                 (when (not (concept-on-exposition-line))
                   (throw 'met nil))
                 (concept--goto-line next-shared)
                 (when (not (or (concept-on-focus-line)
                                (concept-on-resource-line)))
                   (throw 'met nil))))
             t)))))

(defun concept-diff--only-complete-relationship-block-deletions ()
  "Detect when an edit merely deletes one or more relationship blocks."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (beginning-of-line)
    (and (looking-at "^-")
         (not (concept-diff--detect-replacement))
         (let ((first-line  (nth 1 (concept-diff--first-line-in-edit)))
               (last-line   (nth 1 (concept-diff--last-line-in-edit)))
               (next-shared (nth 1 (concept-diff--next-shared-line))))
           (catch 'met
             (with-current-buffer concept-map-snapshot-buffer
               (concept--goto-line first-line)
               (when (not (concept-on-focus-line))
                 (throw 'met nil))
               (concept--goto-line last-line)
               (when (not (concept-on-data-concept-line))
                 (throw 'met nil))
               (concept--goto-line next-shared)
               (when (not (or (concept-on-focus-line)
                              (concept-on-resource-line)))
                 (throw 'met nil))))
             t))))

(defun concept-diff--assert-diff-mode ()
  "Make sure you are inside a `diff' buffer."
  (unless (derived-mode-p 'diff-mode)
    (user-error "This function is meant to be run inside of a `diff' buffer.")))

(defun concept-diff--only-idea-retraction ()
  "Detect when an edit merely retracts parts of an existing relationship block.
See also `concept-diff--detect-idea-extension' which corresponds to the
opposite of this situation."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (beginning-of-line)
    (and (looking-at "^-")
         (not (concept-diff--detect-replacement))
         (let ((first-line (nth 1 (concept-diff--first-line-in-edit)))
               (last-line  (nth 1 (concept-diff--last-line-in-edit))))
           (catch 'met
             (with-current-buffer concept-map-snapshot-buffer
               (save-excursion
                 (concept--goto-line first-line)
                 (while (<= (line-number-at-pos (point)) last-line)
                   (unless (or (concept-on-relationship-line)
                               (concept-on-data-line))
                     (throw 'met nil))
                   (forward-line))))
             t)))))

(defun concept-diff--detect-merge ()
  "Detect whether a merge is occurring on a deletion line in diff output.

A merge occurs when two or more relationship blocks fuse together. When
this happens, a focus line must be destroyed. In addition, it's
subsequent relationship line will usually also be destroyed. However,
this is optional. It is entirely possible that a relationship group get
slurped inside a previous relationship block.

causes the number of focus lines to decrease from the `snapshot' buffer
to the `source' buffer. This can happen in two ways. Either via
replacement operation or a pure deletion. Both ways involve deleting a
relationship line and a focus line. A focus line can be removed either
by deletion or modifying it to become a data concept line.

This procedure counts the number of focus lines on either side of a
replacement edit and subtracts one from the other. Positive numbers
indicate splits. Negative numbers indicate merges or deletions. In the
case of an addition operation, this procedure looks at the first and
last shared line to verify that they are both data concepts."
  (concept-diff--assert-diff-mode)
  (save-excursion
    (concept-diff--assert-not-hunk-header)
    (when (looking-at "^-")
      (let ((first-line (nth 1 (concept-diff--first-line-in-change-group)))
            (last-line  (nth 1 (concept-diff--last-line-in-change-group))))
        (if (concept-diff--detect-replacement)
            (let (snap-count src-count)
              (progn
                (with-current-buffer concept-map-snapshot-buffer
                  (concept--goto-line first-line)
                  (setq snap-count
                        (how-many
                         "^~"
                         (progn (concept--goto-line first-line) (line-beginning-position))
                         (progn (concept--goto-line last-line)  (line-end-position))))))
              (re-search-forward "^[+]") ; reached new change group!
              (beginning-of-line)
              (let ((first-line (car (concept-diff--first-line-in-change-group)))
                    (last-line  (car (concept-diff--last-line-in-change-group))))
                (with-current-buffer concept-map-concept-buffer
                  (setq src-count
                        (how-many
                         "^~"
                         (progn (concept--goto-line first-line) (line-beginning-position))
                         (progn (concept--goto-line last-line)  (line-end-position))))))
              (< src-count snap-count))
          (with-current-buffer concept-map-snapshot-buffer
            (< 0 (how-many
                  "^~"
                  (progn (concept--goto-line first-line) (line-beginning-position))
                  (progn (concept--goto-line last-line)  (line-end-position))))))))))

(defun concept-diff--detect-split ()
  "Detect if a split happened during an edit.

This inspects the `diff' hunk for irrefutable evidence of a split. One
or more splits occur when a new focus line is inserted into the `source'
buffer inside a relationship block. This insertion must happen either
before a secondary relationship line or before a new data concept line
where it must also be immediately followed by a new relationship
line.

In a split, the next shared line is a data concept line."
  (unless (derived-mode-p 'diff-mode)
    (user-error "This should only be called against unified diff output."))
  (save-excursion
    (beginning-of-line)
    (when (looking-at "^[+]")
      (let ((first-line (concept-diff--first-line-in-edit))
            (last-line  (concept-diff--last-line-in-edit)))
        (if (concept-diff--detect-replacement)
            (progn
              (concept--goto-line (car first-line))
              (let (snap-count src-count)
                (progn
                  (with-current-buffer concept-map-snapshot-buffer
                    (concept--goto-line (nth 1 first-line))
                    (setq snap-count
                          (how-many
                           "^~"
                           (progn (concept--goto-line first-line) (line-beginning-position))
                           (progn (concept--goto-line last-line)  (line-end-position))))))
                (re-search-forward "^[+]")
                (beginning-of-line)
                (let ((first-line (concept-diff--first-line-in-change-group))
                      (last-line  (concept-diff--last-line-in-change-group)))
                  (with-current-buffer concept-map-concept-buffer
                    (concept--goto-line (nth 1 first-line))
                    (setq src-count
                          (how-many
                           "^~"
                           (progn (concept--goto-line first-line) (line-beginning-position))
                           (progn (concept--goto-line last-line)  (line-end-position))))))
                (<  snap-count src-count)))
          (with-current-buffer concept-map-concept-buffer
            (re-search-backward "^[^+]")
            (re-search-forward "^[+]")
            (beginning-of-line)
            (< 0 (how-many
                  "^~"
                  (progn (concept--goto-line first-line) (line-beginning-position))
                  (progn (concept--goto-line last-line)  (line-end-position))))))))))

(defun concept-diff--setup-buffer-connections (source-buffer)
  "Setup buffer connections between the diff buffer and the original buffers."
  (concept-diff--assert-diff-mode)
  (setq-local concept-map-concept-buffer
              (with-current-buffer source-buffer concept-map-concept-buffer)
              concept-map-snapshot-buffer
              (with-current-buffer source-buffer concept-map-snapshot-buffer)))

(defun concept-map-changes-from-last-snapshot ()
  "Return line numbers for all focus concepts that have changed.
This function finds the focus lines of all affected relationship blocks
for both the `snapshot' buffer and the `source' buffer. It has a deep
understanding of the unified diff format.

When an additional line added to the document, it identifies the line
number for the new version in the `source' buffer. Then, it navigates
inside that buffer to classify it and decide if that line is part of a
relationship block. If it is, then the line number of its focus line is
included in the second list in a list of lists. When a line is removed
from a document, a similar process happens but for the `snapshot'
buffer. This process repeats itself for all the edits in all the hunks
in the `diff' buffer.

These focus line numbers identify the relationship blocks in the
`snapshot' and `source' buffers which must be recounted in order to
perform an accurate incremental update of the adjacency hash table
encoding the full conceptual relationship network.

See the `concept-map-snapshot-buffer' for details about the `snapshot'
buffer. Similarly, `concept-map-concept-buffer' holds a reference to the
concept map `source' buffer. Both variables are buffer-local, so the
pair should be unique when multiple concept maps are open."
  (when (derived-mode-p 'concept-mode)
    (let ((snapshot concept-map-snapshot-buffer))
      (when (bufferp snapshot)
        (let* ((source (current-buffer))
               diff-buffer
               old-line
               new-line
               offset
               old-focus
               new-focus)
          (save-excursion
            (unwind-protect
                (progn
                  (when (null concept-map-snapshot-diff-buffer)
                    (setq concept-map-snapshot-diff-buffer
                          (concept-diff--generate-new-buffer concept-map-concept-buffer)))
                  (setq diff-buffer (diff-no-select snapshot source "-u" t concept-map-snapshot-diff-buffer))
                  (when diff-buffer
                    (if-let* ((diff (with-current-buffer diff-buffer (buffer-string)))
                              (diff-changes
                               (and diff
                                    (not (string-empty-p diff))
                                    (not (string-match-p "Diff finished (no differences)" diff)))))
                        (with-current-buffer diff-buffer
                          ;; Ignore all of the irrelevant parts
                          (concept-diff--set-snapshot-and-source-buffers snapshot source)
                          (goto-char (point-min))
                          (re-search-forward "^@@") ; goto first hunk
                          (while (not (looking-at "^$"))
                            ;; there will never be a completely blank line in
                            ;; a diff buffer until the end of hunks
                            (let ((diff-line
                                   (buffer-substring-no-properties
                                    (line-beginning-position)
                                    (line-end-position))))
                              (cond
                               ;; Hunk header, for example:
                               ;; @@ -10,3 +15,2 @@
                               ((string-match
                                 "^@@ -\\([0-9]+\\)\\(?:,[0-9]+\\)? +\\+\\([0-9]+\\)"
                                 diff-line)
                                ;; A new hunk starts.
                                (setq old-line
                                      (string-to-number
                                       (match-string 1 diff-line))
                                      new-line
                                      (string-to-number
                                       (match-string 2 diff-line)))
                                (setq offset (- new-line old-line))) ; TODO: do we need the offset?
                               ;; Added lines in the source buffer start with +.
                               ((and (< 0 (length diff-line))
                                     (string-prefix-p "+" diff-line))
                                ;; Look at the snapshot buffer to see if the old line
                                ;; before it is in a relationship block. If so, then
                                ;; it could be relevant. The network hash table
                                ;; doesn't depend on stuff outside of relationship
                                ;; blocks. However, it still may be irrelevant for
                                ;; other reasons.
                                (let (in-src-block on-src-focus prev-shared next-shared)
                                  (with-current-buffer source
                                    (concept--goto-line new-line)
                                    (when (concept-in-relationship-block)
                                      (setq in-src-block t)
                                      (if (concept-on-focus-line)
                                          (progn
                                            (setq on-src-focus t)
                                            (push new-line new-focus))
                                        (concept-goto-current-focus)
                                        (let ((proposal (line-number-at-pos)))
                                          (unless (memq proposal new-focus)
                                            (push proposal new-focus))))))
                                  (when on-src-focus
                                    (setq prev-shared (nth 2 (concept-diff--previously-shared-line))
                                          next-shared (nth 2 (concept-diff--next-shared-line)))
                                    (with-current-buffer source
                                      (save-excursion
                                        (when (and (progn
                                                     (concept--goto-line prev-shared)
                                                     (concept-on-data-concept-line))
                                                   (progn
                                                     (concept--goto-line next-shared)
                                                     (concept-on-data-concept-line)))
                                          (concept--goto-line prev-shared)
                                          (concept-goto-current-focus)
                                          (let ((proposal (line-number-at-pos)))
                                            (unless (memq proposal new-focus)
                                              (push proposal new-focus)))))))
                                  (with-current-buffer snapshot
                                    (concept--goto-line old-line)
                                    (when (and in-src-block
                                               (concept-in-relationship-block)
                                               (concept-on-data-line))
                                      (concept-goto-current-focus)
                                      (let ((proposal (line-number-at-pos (point))))
                                        (unless (memq proposal old-focus)
                                          (push proposal old-focus))))))
                                ;; Since there is a new line in the source buffer,
                                ;; increment it.
                                (setq new-line (1+ new-line)))
                               ;; Deleted line start with -.
                               ((and (< 0 (length diff-line))
                                     (string-prefix-p "-" diff-line))
                                ;; Since this old line was in the snapshot buffer,
                                ;; increment it there.
                                ;; Deleted lines are particularly interesting when
                                ;; they are focus lines. If they are focus lines, then
                                ;; two situations are plausible: either the focus line
                                ;; is being modified, or two or more relationship
                                ;; blocks are being merged together. If the merge case
                                ;; is true, then the previous relationship block
                                ;; becomes relevant. How do we know there is a merge
                                ;; case? We can know by examining the extent of the
                                ;; relationship block in the snapshot buffer. This
                                ;; might be what that pending deletions thing is
                                ;; about.
                                (let (in-snp-block on-snp-focus prev-shared next-shared)
                                  (with-current-buffer snapshot
                                    (concept--goto-line old-line)
                                    (if (concept-on-focus-line)
                                        (progn
                                          (setq on-snp-focus t)
                                          (push old-line old-focus))
                                      (when (concept-in-relationship-block)
                                        (setq in-snp-block t)
                                        (concept-goto-current-focus)
                                        (let ((proposal (line-number-at-pos)))
                                          (unless (memq proposal old-focus)
                                            (push proposal old-focus))))))
                                  (when on-snp-focus
                                    (setq prev-shared (nth 1 (concept-diff--previously-shared-line))
                                          next-shared (nth 1 (concept-diff--next-shared-line)))
                                    (with-current-buffer snapshot
                                      (concept--goto-line prev-shared)
                                      (when (concept-on-data-concept-line)
                                        (concept-goto-current-focus)
                                        (let ((proposal (line-number-at-pos)))
                                          (unless (memq proposal old-focus)
                                            (push proposal old-focus))))))
                                  (with-current-buffer source
                                    (concept--goto-line new-line)
                                    (when (concept-in-relationship-block)
                                      (concept-goto-current-focus)
                                      (let ((proposal (line-number-at-pos)))
                                        (unless (memq proposal new-focus)
                                          (push proposal new-focus))))))
                                (setq old-line (1+ old-line)))
                               ;; Unchanged context lines begin with blank
                               ;; spaces. These are in both buffers, so we increment
                               ;; both lines.
                               ((and (< 0 (length diff-line))
                                     (string-prefix-p " " diff-line))
                                (setq old-line (1+ old-line)
                                      new-line (1+ new-line))))
                              (forward-line 1)))
                          (list (sort old-focus) (sort new-focus)))
                      (list nil nil)))))))))))

(defun concept-map--relationship-block-changed-p ()
  "Return NON-NIL if any changed block is a relationship block."
  (when (bufferp concept-map-snapshot-buffer)
    (let ((changes (concept-map-changes-from-last-snapshot)))
      (or (car changes) (cadr changes)))))

(defvar-local concept-map--network-update-timer nil
  "Update the concept map network after buffer modifications and inactivity.
This is the short term updating system. It might not always work. There
is a another system which operates at a longer time interval because it
is not triggered by a save. That time regular interval is determined by
the local variable `concept-map-idle-network-update-time-interval'.")

(defvar concept-map-wait-time-before-network-update
  2
  "Seconds to wait during idle time before trying to update the concept map
network graph hash table.")

(defun concept-map--after-change (&rest _args)
  "Mark the network stale when a relationship block has changed."
  (if (or (not (buffer-live-p concept-map-snapshot-buffer))
          (concept-map--relationship-block-changed-p))
      (setq concept-map-network-is-stale t)
    (setq concept-map-network-is-stale nil)))

(defun concept-map--post-command (&rest _args)
  "Mark the network stale when a relationship block has changed."
  (when (or (null concept-map-network-graph)
            (null concept-map-network-edge-counts)
            (null concept-map-concept-buffer)
            (null concept-map-snapshot-buffer))
    (setq concept-map-network-is-stale t)))

(defun concept-map--after-save ()
  "Mark the network stale when a relationship block has changed."
  (when (and concept-map-network-is-stale
             concept-map-should-update-stale-network)
    (concept-map--schedule-network-update)))

(defvar concept-map-idle-network-update-time-interval
  11
  "Default length of time for which to check the buffer for a needed network update on idle.")

(defvar-local concept-map-idle-network-update-timer
    nil
  "Timer object which records how long it has been since the last network update check after a long idle.")

(defun concept-map--start-idle-network-update-check ()
  "Start checking for stale networks during idle time."
  (setq concept-map-idle-network-update-timer
        (run-with-idle-timer
         concept-map-idle-network-update-time-interval
         t ; REPEAT every N seconds of idle time
         (lambda (buffer)
           (when (buffer-live-p buffer)
             (with-current-buffer buffer
               (concept-map--schedule-network-update-after-long-idle))))
         (current-buffer))))

(defun concept-map--cancel-network-update-after-long-idle-timer ()
  "Stop checking the buffer on idle when the concept map buffer is closed."
  (when (timerp concept-map-idle-network-update-timer)
    (concept-map--debug "Canceled long idle network update timer in %s" (buffer-name))
    (cancel-timer concept-map-idle-network-update-timer)
    (setq concept-map-idle-network-update-timer nil)))

(defun concept-map--schedule-network-update-after-long-idle ()
  "Update the variable if it is stale."
  (when (and (derived-mode-p 'concept-mode)
             (not (buffer-modified-p))
             concept-map-network-is-stale
             concept-map-should-update-stale-network)
    (concept-map--schedule-network-update)))

(defun concept-map--schedule-network-update ()
  "Schedule a network update after a period of user inactivity."
  (when (timerp concept-map--network-update-timer)
    (cancel-timer concept-map--network-update-timer)
    (concept-map--debug "Canceled previous timer in %s" (buffer-name)))
  (setq concept-map--network-update-timer
        (run-with-idle-timer
         concept-map-wait-time-before-network-update
         nil
         #'concept-map--run-scheduled-network-update
         (current-buffer)))
  (concept-map--debug
   "Scheduled update for %s; modified=%S"
   (buffer-name)
   (buffer-modified-p)))

(defun concept-map--run-scheduled-network-update (buffer)
  "Update BUFFER's concept map network.
This variable is stored in `concept-map-network-graph'."
  (cond ((not (buffer-live-p buffer))
         (concept-map--debug "Skipped update: buffer no longer exists"))
        ((with-current-buffer buffer (not (concept-map-grammar-parses-p)))
         (concept-map--debug "Skipped update: buffer syntax is invalid"))
        ((with-current-buffer buffer
           (or (null concept-map-network-graph)
             (null concept-map-network-edge-counts)
             (null concept-map-snapshot-buffer)
             (null concept-map-concept-buffer)))
         (concept-map--debug
          "Running concept-map-make-full-network-update in %s"
          (buffer-name))
         (when concept-map-should-update-stale-network
           (with-current-buffer buffer
             (setq concept-map--network-update-timer nil)
             (concept-map-make-full-network-update))))
        (t
         (with-current-buffer buffer
           (setq concept-map--network-update-timer nil)
           (when (and (derived-mode-p 'concept-mode)
                      concept-map-network-is-stale
                      concept-map-should-update-stale-network)
             (concept-map--debug
              "Running concept-map-update-network in %s"
              (buffer-name))
             (concept-map-update-network nil nil t))))))

(defun concept-map--cancel-network-update-timer ()
  "Cancel any pending network update for the current buffer."
  (when (timerp concept-map--network-update-timer)
    (cancel-timer concept-map--network-update-timer))
  (setq concept-map--network-update-timer nil))

(defun concept-map--kill-snapshot-and-diff-buffer ()
  "Also Kill the snapshot buffer when it's concept map is killed."
  (when (buffer-live-p concept-map-snapshot-buffer)
    (kill-buffer concept-map-snapshot-buffer))
  (when (buffer-live-p concept-map-snapshot-diff-buffer)
    (kill-buffer concept-map-snapshot-diff-buffer)))

(defun concept-map--setup-network-updating-hooks ()
  (add-hook 'after-change-functions
            #'concept-map--after-change
            nil
            t)
  (add-hook 'post-command-hook
            #'concept-map--post-command
            nil
            t)
  (add-hook 'after-save-hook
            #'concept-map--after-save
            nil
            t)
  (add-hook 'kill-buffer-hook
            #'concept-map--cancel-network-update-timer
            nil
            t)
  (add-hook 'kill-buffer-hook
            #'concept-map--kill-snapshot-and-diff-buffer
            nil
            t)
  (add-hook 'kill-buffer-hook
            #'concept-map--cancel-network-update-after-long-idle-timer
            nil
            t))

(defun concept-map-setup-network-updating ()
  "Enable automatic network updates for the current buffer."
  (concept-map--setup-network-updating-hooks)
  (concept-map--start-idle-network-update-check)
  (when concept-map-should-update-stale-network
    (concept-map--schedule-network-update)))

(defun concept-map--tear-down-network-updating-hooks ()
  (remove-hook 'after-change-functions
               #'concept-map--after-change
               t)
  (remove-hook 'post-command-hook
               #'concept-map--post-command
               t)
  (remove-hook 'after-save-hook
               #'concept-map--after-save
               t)
  (remove-hook 'kill-buffer-hook
               #'concept-map--cancel-network-update-timer
               t)
  (remove-hook 'kill-buffer-hook
               #'concept-map--kill-snapshot-and-diff-buffer
               t)
  (remove-hook 'kill-buffer-hook
               #'concept-map--cancel-network-update-after-long-idle-timer
               t))

(defun concept-map-tear-down-network-updating ()
  "Disable automatic network updates for the current buffer."
  ;; TODO: consider whether we need to force it
  (concept-map--cancel-network-update-after-long-idle-timer)
  (concept-map--cancel-network-update-timer)
  (concept-map--tear-down-network-updating-hooks))

(defun concept-map--debug (format-string &rest args)
  "Log concept-map update activity."
  (with-current-buffer (get-buffer-create "*concept-map-debug*")
    (goto-char (point-max))
    (insert (format-time-string "[%H:%M:%S] "))
    (insert (apply #'format format-string args))
    (insert "\n")))

(define-minor-mode concept-map-network-update-mode
  "Setup network updating."
  :lighter " CNUP"
  (if concept-map-network-update-mode
      (concept-map-setup-network-updating)
    (concept-map-tear-down-network-updating)))

(add-hook 'concept-mode-hook
          #'concept-map-network-update-mode)

(defvar concept-map-buffer-snapshot-name
  "concept-map-snapshot"
  "Set the name of the snapshot buffer.")

(defvar-local concept-map-snapshot-buffer
  nil
  "Variable that holds a reference to the snapshot buffer associated with
each concept map.")

(defvar concept-map-snapshot-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "q") #'quit-window)
    map)
  "Keymap for concept map snapshot buffers.")

(define-derived-mode concept-map-snapshot-mode text-mode
  "SNAPSHOT"
  "Mode for viewing a concept map snapshot buffer."
  (setq-local outline-regexp "^[~@]"
	      outline-heading-alist concept-heading-alist)
  (outline-minor-mode)
  (setq outline-minor-mode-cycle t)
  (font-lock-mode -1)
  (read-only-mode 1))

(defun concept-map-snapshot-buffer ()
  "Open the corresponding snapshot buffer."
  (interactive)
  (switch-to-buffer concept-map-snapshot-buffer))

(defvar-local concept-map-concept-buffer
    nil
  "Reverse lookup from the snapshot buffer to its concept map buffer.")

(defun concept-map-concept-buffer ()
  "Open the corresponding concept map buffer."
  (interactive)
  (when (derived-mode-p 'concept-map-snapshot-mode)
    (switch-to-buffer concept-map-concept-buffer)))

(defun concept-map--take-buffer-snapshot ()
  "Take a snapshot of the current buffer."
  (if (derived-mode-p 'concept-mode)
    (let ((map-buf (current-buffer)))
      (unless (buffer-live-p concept-map-snapshot-buffer)
        (setq concept-map-snapshot-buffer
              (generate-new-buffer
               (format
                (concat "*" concept-map-buffer-snapshot-name ":%s*")
                (buffer-name map-buf))))
        (with-current-buffer concept-map-snapshot-buffer
          (concept-map-snapshot-mode)
          (setq concept-map-concept-buffer map-buf))
        (setq concept-map-concept-buffer map-buf))
      (with-current-buffer concept-map-snapshot-buffer
        (let ((inhibit-read-only t))
          (erase-buffer)
          (insert-buffer-substring-no-properties map-buf))))
    (with-current-buffer concept-map-concept-buffer
      (concept-map--take-buffer-snapshot))))

(defcustom concept-recent-edits-max 128
  "Maximum number of recently edited blocks to remember per buffer.

Once the history exceeds this many entries, the oldest are
discarded.  Buffer-local; each file has its own history."
  :type '(integer 1 *)
  :safe #'natnump
  :group 'concept)

(defvar-local concept-recent-edits-ring nil
  "Markers to recently edited ideas in the concept map, most recent first.")

(defvar-local concept-recent-edits--tick nil)

(defun concept-recent-edits--record (beg _end _old-len)
  (unless (eq (buffer-chars-modified-tick) concept-recent-edits--tick)
    (setq concept-recent-edits--tick (buffer-chars-modified-tick))
    (let ((start (save-excursion
                   (goto-char beg)
                   (concept-beginning-of-idea))))
      (when start
        (when nil ; useful for debugging
          (message "Recording edit: beg=%S start=%S ring-len=%d"
                   beg start (length concept-recent-edits-ring)))
      ;; Move an existing entry for this idea to the front, else push new.
        (setq concept-recent-edits-ring
              (cons (copy-marker start)
                    (seq-remove (lambda (m) (= (marker-position m) start))
                                concept-recent-edits-ring)))
        (while (> (length concept-recent-edits-ring) concept-recent-edits-max)
          (set-marker (car (last concept-recent-edits-ring)) nil)
          (setq concept-recent-edits-ring (butlast concept-recent-edits-ring)))))))

(defun concept-recent-edits ()
  "Jump to a recently edited idea in the current concept map."
  (interactive)
  (if (require 'consult nil t)
      (let ((mark-ring nil)
            (global-mark-ring nil))
        (if (null concept-recent-edits-ring)
            (message "No recent edits to the concept map!")
          (consult--read
           (consult--mark-candidates
            concept-recent-edits-ring)
           :prompt "Go to edited idea: "
           :category 'consult-location
           :sort nil
           :require-match t
           :lookup #'consult--lookup-location
           :history '(:input consult--line-history)
           :add-history (thing-at-point 'symbol)
           :state (consult--jump-state))))
    (message concept--consult-uninstalled-message)))

(define-minor-mode concept-recent-edits-mode nil
  :lighter nil
  (if concept-recent-edits-mode
      (add-hook 'after-change-functions #'concept-recent-edits--record nil t)
    (remove-hook 'after-change-functions #'concept-recent-edits--record t)
    (mapc (lambda (m) (set-marker m nil)) concept-recent-edits-ring)
    (setq concept-recent-edits-ring nil)))

(add-hook 'concept-mode-hook
          #'concept-recent-edits-mode)

(defvar-local concept-map-network-relationship-regexp
    ".+"
  "Buffer local setting for picking the relationships added to the network
representation of the concept map.")

(defvar-local concept-map-network-graph
    nil
  "Buffer local representation of the concept map as a network.")

(defvar-local concept-map-network-edge-counts
    nil
  "Count the multiplicity of parent child relationships in a network.")

(defun concept-map-network-edge-counts-key (parent child)
  (cons parent child))

(defun concept-map-network-adjust-edge-count (parent child change)
  "Adjust the count for the relationship edge PARENT -> CHILD by CHANGE."
  (if (eq (current-buffer) concept-map-concept-buffer)
      (let* ((key (concept-map-network-edge-counts-key parent child))
             (counts concept-map-network-edge-counts)
             (old-count (gethash key counts 0))
             (new-count (+ old-count change)))
        (if (<= new-count 0)
            (remhash key counts)
          (puthash key new-count counts))
        (setq concept-map-network-edge-counts counts))
    (with-current-buffer concept-map-concept-buffer
      (concept-map-network-adjust-edge-count parent child change))))

(defun sign (x)
  "Compute the sign of a signed integer."
  (cond ((< x 0) -1)
        ((= x 0)  0)
        (t        1)))

(defun concept--goto-line (N)
  (goto-char (point-min))
  (forward-line (1- N)))

(defun concept-map-adjust-edge-counts-for-relationship-block (line-number change &optional relationship-regexp on-line)
  "Adjust the edge counts by CHANGE for one relationship block at a time.

By default RELATIONSHIP-REGEXP follows the value of `concept-map-network-relationship-regexp'.

You can optionally assert that you are on the right line number
already. When you know that you don't have to incur another buffer scan."
  (save-excursion
    (when (null relationship-regexp)
      (setq relationship-regexp concept-map-network-relationship-regexp))
    (when (not on-line)
      (concept--goto-line line-number))
    (when (concept-in-relationship-block)
      (concept-goto-current-focus)
      (concept-goto-next-concept)
      (while (concept-on-data-concept-line)
        (let ((relationship (concept-current-relationship)))
          (when (string-match-p relationship-regexp relationship)
            (concept-map-network-adjust-edge-count
             (concept-current-focus)
             (concept-current-concept)
             change))
          (concept-goto-next-concept))))))

(defun concept-map-fix-edge-counts-from-last-snapshot ()
  "Rescan the buffer to perform an incremental update of the edge counts."
  (when (derived-mode-p 'concept-mode)
    (let* ((snapshot concept-map-snapshot-buffer)
           (source   (current-buffer))
           (line-numbers
            (concept-map-changes-from-last-snapshot))
           (old-lines
            (car line-numbers))
           (new-lines
            (cadr line-numbers)))
      (dolist (line-number old-lines)
        (with-current-buffer snapshot
          (concept-map-adjust-edge-counts-for-relationship-block line-number -1)))
      (dolist (line-number new-lines)
        (with-current-buffer source
          (concept-map-adjust-edge-counts-for-relationship-block line-number  1))))))

(defun concept-map-count-relationship-network-edges (&optional overwrite)
  "Take a count of every network edge in the buffer."
  (if (derived-mode-p 'concept-mode)
      (progn
        (when (or (null concept-map-network-edge-counts) overwrite)
          (setq concept-map-network-edge-counts (make-hash-table :test #'equal)))
        (save-excursion
          (concept--goto-first-heading)
          (while (concept-on-focus-line)
            (let ((line-number (line-number-at-pos)))
              (concept-map-adjust-edge-counts-for-relationship-block line-number 1 nil t)
              (concept-goto-next-focus)))))
    (error "We expect this to be called from the source buffer. Aborting!")))

(defun concept--propertize-pair-as-subjects (x)
  (cons (propertize (car x) 'face 'concept-subject)
        (propertize (cdr x) 'face 'concept-subject)))

(defun concept-map-inspect-edge-counts-hash-table ()
  "Display the hash table keys and values in a temporary tabulated-list buffer."
  (interactive)
  (let ((table-buffer (get-buffer-create "*Edge Counts*"))
        (table concept-map-network-edge-counts)
        (inhibit-read-only t))
    (with-current-buffer table-buffer
      (erase-buffer)
      (tabulated-list-mode)
      ;; Define the columns: title and width.
      (setq tabulated-list-format
            (vector
             (list "Count" 10 t)
             (list "Relationship Edge" 100 #'concept--sort-by-number)))
      ;; Build one entry per hash-table key/value pair.
      (setq tabulated-list-entries
            (let (entries)
              (maphash
               (lambda (key value)
                 (setq key (concept--propertize-pair-as-subjects key))
                 (push (list (format "%s -> %s" (car key) (cdr key))
                             (vector (format "%d" value)
                                     (format "%s -> %s" (car key) (cdr key))))
                       entries))
               table)
              entries))
      (tabulated-list-init-header)
      (tabulated-list-print))
    (pop-to-buffer table-buffer)))

(defun concept-format-list (items)
  "Format ITEMS as an english list."
  (cond
   ((null items)
    "")
   ((null (cdr items))
    (car items))
   ((null (cddr items))
    (format
     "%s and %s"
     (car items)
     (cadr items)))
   (t
    (format
     "%s, and %s"
     (mapconcat #'identity
                (butlast items)
                ", ")
     (car (last items))))))

(defun concept-format-colored-list (items)
  "Format ITEMS as a colored English list."
  (let ((colored-items
         (mapcar
          (lambda (item)
            (propertize item 'face 'concept-subject))
          items)))
    (cond
     ((null colored-items)
      "")
     ((null (cdr colored-items))
      (car colored-items))
     ((null (cddr colored-items))
      (format "%s and %s"
              (car colored-items)
              (cadr colored-items)))
     (t
      (format
       "%s, and %s"
       (mapconcat
        #'identity
        (butlast colored-items)
        ", ")
       (car (last colored-items)))))))

(defun concept--sort-by-number (entry-1 entry-2)
  "Sort network graph entries by their child count."
  (< (string-to-number
      (aref (cadr entry-1) 1))
     (string-to-number
      (aref (cadr entry-2) 1))))

(defun concept-map-inspect-network-graph-hash-table ()
  "Display the network graph hash table in a temporary tabulated-list buffer."
  (interactive)
  (let* ((buffer (get-buffer-create "*Adjacency List*"))
         (table concept-map-network-graph)
         (max-width
          (apply
           #'max
           (mapcar (lambda (key)
                     (string-width
                      (propertize key 'face 'concept-subject)))
                   (hash-table-keys table))))
         (inhibit-read-only t))
    (with-current-buffer buffer
      (erase-buffer)
      (tabulated-list-mode)
      ;; Define the columns: title and width.
      (setq tabulated-list-format
            (vector
             (list "Parent"   (1+ max-width) t)
             (list "Count"    10             #'concept--sort-by-number)
             (list "Children" 150            t)))
    ;; Build one entry per hash-table key/value pair.
    (setq tabulated-list-entries
          (let (entries)
            (maphash
             (lambda (key value)
               (push (list (format "%s" key)
                           (vector (format "%s" (propertize key 'face 'concept-subject))
                                   (format "%d" (length value))
                                   (concept-format-colored-list value)))
                     entries))
             table)
            entries))
    (tabulated-list-init-header)
    (tabulated-list-print))
  (pop-to-buffer buffer)))

(defun concept-map-make-network-from-edge-counts ()
  "Build or rebuild the adjacency graph from `concept-map-network-edge-counts'."
  (when concept-map-network-edge-counts
    (let ((graph (make-hash-table :test #'equal)))
      (maphash
       (lambda (edge _count)
         (let ((parent (car edge))
               (child (cdr edge)))
           (puthash parent
                    (cons child (gethash parent graph))
                    graph)))
       concept-map-network-edge-counts)
      (setq concept-map-network-graph graph))))

(defun concept-map-can-do-partial-network-update-p (&optional skip-grammar-check)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This only works inside of a concept-mode buffer with a valid concept map!"))
  (and concept-map-network-graph
       concept-map-snapshot-buffer
       concept-map-concept-buffer
       concept-map-network-edge-counts
       concept-map-network-is-stale
       (or skip-grammar-check (concept-map-grammar-parses-p))
       (or skip-grammar-check
           (with-current-buffer concept-map-snapshot-buffer
             (concept-map-grammar-parses-p)))))

(defun concept-map-make-partial-network-update (&optional relationship-regexp skip-grammar-check)
  "Attempt to perform a partial network update.
When only new data is added to the buffer, it's relatively trivial to
make a partial network update, so we have done that."
  (unless (derived-mode-p 'concept-mode)
    (user-error "This only works inside of a concept-mode buffer with a valid concept map!"))
  (when (null relationship-regexp)
    (setq relationship-regexp ".+"))
  (when (concept-map-can-do-partial-network-update-p skip-grammar-check)
    (concept-map-fix-edge-counts-from-last-snapshot)
    (concept-map-make-network-from-edge-counts)
    (setq concept-map-network-is-stale nil)
    (concept-map--take-buffer-snapshot)
    (force-mode-line-update t)))
  
(defun concept-map-make-full-network-update-legacy (&optional relationship-regexp)
  "Extract the relationship network from the concept map.
This network is restricted to operating on relationship blocks. Store
the resulting data structure in `concept-map-network-graph'.

The form of this data structure is a hash table where the keys are
concepts and the values are list of concepts that are children of the
key:

 \\='((foo . (bar))
   (bar . (baz))
   (baz . ()))

This is the legacy version. It works, but skips computing relationship
network edge counts.
"
  (interactive)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This only works inside of a concept-mode buffer holding a valid concept map!"))
  (when (null relationship-regexp)
    (setq relationship-regexp ".+"))
  (save-excursion
    (let ((graph (make-hash-table :test #'equal)))
      (concept--goto-first-heading)
      (concept-goto-next-relationship)
      (while (not (eobp))
        (let ((relationship (concept-get-relationship)))
          (when (string-match-p relationship-regexp relationship)
            (let ((parent (concept-current-focus))
                  (children (concept-get-child-concepts)))
              (puthash parent (delete-dups (append (gethash parent graph) children)) graph))))
        (concept-goto-next-relationship))
      (setq-local concept-map-network-graph graph)
      (setq concept-map-network-is-stale nil)
      (concept-map--take-buffer-snapshot)
      (force-mode-line-update t)
      graph)))

(defun concept-map-make-full-network-update ()
  "Make a full network update via the relationship edge counting route."
  (interactive)
  (unless (concept-map-grammar-parses-p)
    (user-error "The concept map is currently in an invalid state. Please fix it first! (%s)"
                (key-description (car (where-is-internal #'concept-map-check-parse)))))
  (concept-map--take-buffer-snapshot) ;; needed for intrabuffer connection setup
  (concept-map-count-relationship-network-edges t)
  (concept-map-make-network-from-edge-counts)
  (setq concept-map-network-is-stale nil)
  (force-mode-line-update t))

(defvar concept-map-force-full-network-update
  nil
  "Control whether networks get updated fully every time regardly of
whether a partial update is possible when using
`concept-map-update-network'.")

(defun concept-map-update-network (&optional relationship-regexp force-full skip-grammar-check)
  "Perform an update of the concept map network graph."
  (interactive)
  (when (null force-full)
    (setq force-full concept-map-force-full-network-update))
  (let ((partial-possible (concept-map-can-do-partial-network-update-p skip-grammar-check))
        tried-partial)
    (if (and partial-possible (not force-full))
        (or (concept-map-make-partial-network-update relationship-regexp skip-grammar-check)
            (setq tried-partial 'failed))
      (concept-map-make-full-network-update))
    (when (called-interactively-p 'interactive)
      (cond ((and (null tried-partial) partial-possible)
             (message "Incremental concept map network data update successful!"))
            ((and partial-possible tried-partial)
             (message "Incremental concept map network data update failed!"))
            (t
             (message "Full concept map network data rebuild successful!"))))))

(defun concept-map-network-reachable-p (start goal)
  "Return non-nil if GOAL is reachable from START."
  (let ((graph (or concept-map-network-graph
                   (concept-map-make-full-network-update)))
        (visited (make-hash-table :test #'equal))
        (pending (list start)))
    (catch 'found
      (while pending
        (let ((node (pop pending)))
          (unless (gethash node visited)
            (puthash node t visited)
            (when (equal node goal)
              (throw 'found t))
            (dolist (child (gethash node graph))
              (unless (gethash child visited)
                (push child pending))))))
      nil)))

(defun concept-map--network-path (start goal)
  "Return a path from START to GOAL, or nil if GOAL is unreachable."
  (let ((graph (or concept-map-network-graph
                   (concept-map-make-full-network-update)))
        (visited (make-hash-table :test #'equal))
        (pending (list (cons start (list start)))))
    (catch 'path-found
      (while pending
        (let* ((entry (pop pending))
               (node (car entry))
               (path (cdr entry)))
          (unless (gethash node visited)
            (puthash node t visited)
            (if (equal node goal)
                (throw 'path-found (reverse path))
              (dolist (child (gethash node graph))
                (unless (gethash child visited)
                  (push (cons child (cons child path))
                        pending))))))
        nil))))

(defun concept-map-find-network-path (start goal)
  "Search for a path from a proposed ANCESTOR to a proposed DESCENDANT.
When a path is found, print it out in the minibuffer and return the list
representation."
  (interactive
   (let* ((concepts (concept-find-all-concepts))
          (start
           (completing-read
            "Starting concept: "
            concepts nil t))
          (remaining (delete start (copy-sequence concepts)))
          (goal
           (completing-read
            "Destination concept: "
            remaining
            nil t)))
     (list start goal)))
     (let ((path (concept-map--network-path start goal)))
       (when (called-interactively-p 'interactive)
         (if path
             (let ((path-string
                    (mapconcat
                     (lambda (node)
                       (format "%s" node))
                     path
                     " -> ")))
               (message "%s" path-string))
           (message "No path from %s to %s found!" start goal)))
       path))

(defun concept--find-cycle-from (node path graph state)
  "Find a cycle reachable from NODE.
PATH is the current DFS path. STATE records nodes as
:visiting or :done. Return a cycle, or nil."
  (let ((node-state (gethash node state)))
    (cond
     ((eq node-state :visiting)
      (member node path))
     ((eq node-state :done)
      nil)
     (t
      (puthash node :visiting state)
      (let ((cycle nil))
        (dolist (child (gethash node graph))
          (unless cycle
            (setq cycle
                  (concept--find-cycle-from
                   child
                   (append path (list child))
                   graph
                   state))))
        (puthash node :done state)
        cycle)))))

(defun concept-map-find-network-cycle ()
  "Return the first directed cycle in the network, or nil.
When called interactively, display the cycle as a string such as:
A -> B -> C -> A"
  (interactive)
  (let ((graph (or concept-map-network-graph
                   (concept-map-update-network)))
        (state (make-hash-table :test #'equal))
        cycle)
    (catch 'cycle-found
      (maphash
       (lambda (node _children)
         (unless (gethash node state)
           (setq cycle
                 (concept--find-cycle-from
                  node
                  (list node)
                  graph
                  state))
           (when cycle
             (throw 'cycle-found cycle))))
       graph))
    (if (called-interactively-p 'interactive)
        (if cycle
            (let ((cycle-string
                   (mapconcat
                    (lambda (node)
                      (format "%s" node))
                    cycle
                    " -> ")))
              (message "%s" cycle-string)
              cycle-string)
          (message "No concept dependency cycles found!")
          nil)
      cycle)))

(defun concept-map--find-root (node parents-of memo visiting)
  "Return (DISTANCE . ROOT) for string NODE."
  (let ((cached (gethash node memo)))
    (if cached
        cached
      (if (gethash node visiting)
          (error "Graph contains a cycle involving %S" node)
        (puthash node t visiting)
        (let ((parents (gethash node parents-of))
              best)
          (if (null parents)
              ;; NODE has no parents, so it is a root.
              (setq best (cons 0 node))
            ;; Find the deepest root among NODE's parents.
            (dolist (parent parents)
              (let* ((candidate
                      (concept-map--find-root parent
                                        parents-of
                                        memo
                                        visiting))
                     (distance (1+ (car candidate))))
                (when (or (null best)
                          (> distance (car best)))
                  (setq best
                        (cons distance (cdr candidate)))))))
          (remhash node visiting)
          (puthash node best memo)
          best)))))

(defun concept-map-find-network-hypernym (concept)
  "Return the deepest root concept for concept CONCEPT.
A root concept has no parent concepts. This procedure returns the root
concept along with how much deeper it is than the starting CONCEPT."
  (interactive
   (let* ((concepts (concept-find-all-concepts))
          (concept
           (completing-read
            "Concept: "
            concepts nil t
            (if (concept-on-data-concept-line)
                (concept-current-concept)
              (concept-current-focus)))))
     (list concept)))
  (if (not (hash-table-p concept-map-network-graph))
      (user-error "The network hash table has not be setup yet. Aborting!")
    (let ((parents-of (concept-map--parents-of concept-map-network-graph))
          (memo (make-hash-table :test 'equal))
          (visiting (make-hash-table :test 'equal)))
      ;; The helper returns (DISTANCE . ROOT).
      (let ((result
             (concept-map--find-root
              concept
              parents-of
              memo
              visiting)))
        (when (called-interactively-p 'interactive)
          (message "The root concept is `%s' which is %d levels deeper."
                   (cdr result) (car result)))
        (cdr result)))))

(defun concept-map--help-find-hyponym (node graph memo visiting)
  "Return (DISTANCE . DESCENDANT) for NODE.
GRAPH maps each node to a list of its children.
MEMO caches results, and VISITING detects dependency cycles."
  (let ((cached (gethash node memo)))
    (if cached
        cached
      (if (gethash node visiting)
          (error "Graph contains a cycle involving %S" node)
        (puthash node t visiting)
        (let ((children (gethash node graph))
              best)
          (if (null children)
              ;; NODE is a leaf.
              (setq best (cons 0 node))
            ;; Find the child with the greatest descendant distance.
            (dolist (child children)
              (let* ((candidate
                      (concept-map--help-find-hyponym
                       child graph memo visiting))
                     (distance (1+ (car candidate))))
                (when (or (null best)
                          (> distance (car best)))
                  (setq best
                        (cons distance (cdr candidate)))))))
          (remhash node visiting)
          (puthash node best memo)
          best)))))

(defun concept-map-find-network-hyponym (concept)
  "Return the farthest descendant of concept CONCEPT in the concept map."
  (interactive
   (let* ((concepts (concept-find-all-concepts))
          (concept
           (completing-read
            "Concept: "
            concepts nil t
            (if (concept-on-data-concept-line)
                (concept-current-concept)
              (concept-current-focus)))))
     (list concept)))
  (if (not (hash-table-p concept-map-network-graph))
      (user-error "The network hash table has not be setup yet. Aborting!")
    (let ((graph concept-map-network-graph)
          (memo (make-hash-table :test 'equal))
          (visiting (make-hash-table :test 'equal)))
      ;; The helper returns (DISTANCE . DESCENDANT).
      (let ((result
             (concept-map--help-find-hyponym
              concept graph memo visiting)))
        (when (called-interactively-p 'interactive)
          (if (equal 0 (car result))
              (message "The hyponym of `%s' is itself. It has no descendants." concept)
            (message "The hyponym of `%s' is `%s' which is %d levels shallower."
                     concept (cdr result) (car result))))
        (cdr result)))))

(defvar concept-map-lcs-list-buffer-name "*Concept LCS*"
  "Name of the buffer listing latest common subsumer candidates.")

(defun concept-map--ensure-network-graph ()
  "Return `concept-map-network-graph', building it if necessary."
  (unless concept-map-network-graph
    (concept-map-make-full-network-update))
  concept-map-network-graph)

(defun concept-map--reverse-graph (graph)
  "Return a hash table mapping each child to the list of its parents."
  (let ((reverse (make-hash-table :test #'equal)))
    (maphash (lambda (parent children)
               (dolist (child children)
                 (push parent (gethash child reverse))))
             graph)
    reverse))

(defun concept-map--ancestor-distances (node reverse-graph)
  "Return hash table ANCESTOR -> (DISTANCE . PATH).
Breadth-first search on REVERSE-GRAPH, so DISTANCE is a true shortest
path length.  PATH is the node list from ANCESTOR down to NODE."
  (let ((table (make-hash-table :test #'equal))
        (queue (list node)))
    (puthash node (cons 0 (list node)) table)
    (while queue
      (let* ((current (pop queue))
             (entry (gethash current table))
             (next (1+ (car entry)))
             (path (cdr entry)))
        (dolist (parent (gethash current reverse-graph))
          (unless (gethash parent table)
            (puthash parent (cons next (cons parent path)) table)
            (setq queue (nconc queue (list parent)))))))
    table))

(defun concept-map--most-specific-candidates (candidates reverse-graph)
  "Return the members of CANDIDATES that are not strict ancestors of another member."
  (let ((tables (make-hash-table :test #'equal)))
    (dolist (c candidates)
      (puthash c (concept-map--ancestor-distances c reverse-graph) tables))
    (let (result)
      (dolist (c candidates)
        (let ((is-ancestor nil))
          (dolist (other candidates)
            (when (and (not (equal c other))
                       (gethash c (gethash other tables)))
              (setq is-ancestor t)))
          (unless is-ancestor
            (push c result))))
      result)))

(defun concept-map--lcs-summary (candidate distances)
  "Describe CANDIDATE, given its DISTANCES to each queried concept."
  (format "%s (%s=%d)"
          candidate
          (mapconcat #'number-to-string distances "+")
          (apply #'+ distances)))

(defun concept-map-lcs--numeric-sort (a b)
  "Compare two numeric strings numerically."
  (< (string-to-number a) (string-to-number b)))

(define-derived-mode concept-map-lcs-list-mode tabulated-list-mode "Concept-LCS"
  "Major mode for listing latest common subsumer candidates.
Columns show each candidate, its shortest-path distance to each of the
queried concepts, the total, and the two paths themselves."
  (setq tabulated-list-format
        (vector (list "Candidate" 24 t)
                (list "To first" 9 #'concept-map-lcs--numeric-sort)
                (list "To second" 10 #'concept-map-lcs--numeric-sort)
                (list "Total" 6 #'concept-map-lcs--numeric-sort)
                (list "Path to first" 40 nil)
                (list "Path to second" 40 nil)))
  (setq tabulated-list-padding 2)
  (tabulated-list-init-header))

(defun concept-map--lcs-make-entries (records concepts tables)
  "Build `tabulated-list-entries' rows for RECORDS.
CONCEPTS and TABLES are the queried concepts and their ancestor tables."
  (mapcar
   (lambda (record)
     (let* ((candidate (car record))
            (distances (cdr record))
            (paths (mapcar
                    (lambda (table)
                      (mapconcat #'identity
                                 (cdr (gethash candidate table))
                                 " -> "))
                    tables)))
       (list candidate
             (vconcat (vector candidate)
                      (mapcar #'number-to-string distances)
                      (list (number-to-string (apply #'+ distances)))
                      paths))))
   records))

(defun concept-map--lcs-format (concepts)
  "Return `tabulated-list-format' (a vector) for the queried CONCEPTS."
  (let (parts)
    (push (list "Candidate" 24 t) parts)
    (dolist (c concepts)
      (push (list (format "To %s" c) 10 #'concept-map-lcs--numeric-sort) parts))
    (push (list "Total" 6 #'concept-map-lcs--numeric-sort) parts)
    (dolist (c concepts)
      (push (list (format "Path to %s" c) 40 nil) parts))
    (apply #'vector (nreverse parts))))

(defun concept-map--lcs-display (records concepts tables)
  "Show RECORDS in `concept-map-lcs-list-buffer-name' and return the buffer."
  (let ((buffer (get-buffer-create concept-map-lcs-list-buffer-name)))
    (with-current-buffer buffer
      (concept-map-lcs-list-mode)
      (setq mode-line-process
            (format " [%s]" (mapconcat #'identity concepts " & ")))
      (setq tabulated-list-format (concept-map--lcs-format concepts))
      (setq tabulated-list-sort-key nil)
      (tabulated-list-init-header)
      (setq tabulated-list-entries
            (concept-map--lcs-make-entries records concepts tables))
      (tabulated-list-print t))
    (display-buffer buffer)
    buffer))

(defun concept-map--lcs-report (records concepts tables force-list)
  "Report the latest common subsumers in RECORDS.
Echoes a summary of the preferred candidate and, when FORCE-LIST is
non-nil or RECORDS has more than one member, displays
`concept-map-lcs-list-buffer-name'.  Returns the preferred candidate,
or nil when there is no common subsumer."
  (if (null records)
      (progn
        (message "No common subsumer for %s"
                 (mapconcat #'identity concepts " and "))
        nil)
    (let ((winner (car records)))
      (if (or force-list (cdr records))
          (let ((buffer (concept-map--lcs-display records concepts tables)))
            (message "Latest common subsumer: %s [%s -- see %s]"
                     (concept-map--lcs-summary (car winner) (cdr winner))
                     (if (cdr records)
                         (format "%d tied" (length records))
                       "list forced")
                     (buffer-name buffer)))
        (message "Latest common subsumer: %s"
                 (concept-map--lcs-summary (car winner) (cdr winner))))
      (car winner))))

(defun concept-map--lcs-dedupe (concepts)
  "Return CONCEPTS with duplicates removed, preserving first occurrence."
  (let (seen result)
    (dolist (c concepts)
      (unless (member c seen)
        (push c seen)
        (push c result)))
    (nreverse result)))

(defun concept-map--lcs-common-ancestors (tables)
  "Return hash ANCESTOR -> list of distances, for ancestors common to all TABLES.
TABLES is a list of `concept-map--ancestor-distances' tables, one per
queried concept.  Distances are in the same order as TABLES."
  (let ((result (make-hash-table :test #'equal)))
    (when tables
      (maphash
       (lambda (ancestor entry)
         (let ((distances (list (car entry)))
               (common t))
           (dolist (table (cdr tables))
             (let ((other (gethash ancestor table)))
               (if other
                   (push (car other) distances)
                 (setq common nil))))
           (when common
             (puthash ancestor (nreverse distances) result))))
       (car tables)))
    result))

(defun concept-map--lcs-order (records reverse)
  "Order RECORDS preferred-first.
RECORDS is a list of (CANDIDATE . DISTANCES).  Preferred means most
specific (not a strict ancestor of another candidate), then
alphabetical."
  (let ((preferred
         (sort (copy-sequence
                (concept-map--most-specific-candidates
                 (mapcar #'car records) reverse))
               #'string<)))
    (sort (copy-sequence records)
          (lambda (x y)
            (let ((px (and (member (car x) preferred) t))
                  (py (and (member (car y) preferred) t)))
              (cond ((and px (not py)) t)
                    ((and py (not px)) nil)
                    (t (string< (car x) (car y)))))))))

(defun concept-map--lcs-records (concepts reverse common)
  "Return ordered candidate records for CONCEPTS.
COMMON is the hash from `concept-map--lcs-common-ancestors'.  Each
record is (CANDIDATE . DISTANCES)."
  (let ((entailed nil))
    (dolist (c concepts)
      (when (gethash c common)
        (setq entailed c)))
    (if entailed
        (list (cons entailed (gethash entailed common)))
      (let (best-sum tied)
        (maphash
         (lambda (ancestor distances)
           (let ((sum (apply #'+ distances)))
             (cond ((null best-sum)
                    (setq best-sum sum
                          tied (list (cons ancestor distances))))
                   ((< sum best-sum)
                    (setq best-sum sum
                          tied (list (cons ancestor distances))))
                   ((= sum best-sum)
                    (push (cons ancestor distances) tied)))))
         common)
        (and tied (concept-map--lcs-order tied reverse))))))

(defun concept-map-lcs (concepts &optional force-list)
  "Return the latest common subsumer of CONCEPTS, a list of concept names.

Echoes a summary of the answer.  When several candidates tie, or when
FORCE-LIST is non-nil, also shows all candidates in
`concept-map-lcs-list-buffer-name', with one row per candidate, a
distance and shortest-path column per queried concept, and the total.

If one of CONCEPTS is an ancestor of all the others, it is the answer.
Otherwise the common ancestor minimizing the sum of its shortest-path
distances to every concept is chosen, breaking ties in favour of the
most specific candidates (then alphabetically).  Returns nil when the
concepts have no common subsumer."
  (when (null concepts)
    (user-error "No concepts given"))
  (let* ((concepts (concept-map--lcs-dedupe concepts))
         (reverse (concept-map--reverse-graph
                   (concept-map--ensure-network-graph)))
         (tables (mapcar (lambda (c)
                           (concept-map--ancestor-distances c reverse))
                         concepts))
         (common (concept-map--lcs-common-ancestors tables))
         (records (concept-map--lcs-records concepts reverse common)))
    (concept-map--lcs-report records concepts tables force-list)))

(defun concept-map-latest-common-subsumer (concept-a concept-b &optional force-list)
  "Display the latest common subsumer of CONCEPT-A and CONCEPT-B.
With a prefix argument FORCE-LIST, always show the tabulated list
buffer, even when there is just one candidate."
  (interactive
   (let ((concepts (concept-find-all-concepts)))
     (list (completing-read "First concept: " concepts nil t)
           (completing-read "Second concept: " concepts nil t)
           current-prefix-arg)))
  (concept-map-lcs (list concept-a concept-b) force-list))

(defun concept-map--network-source-buffer ()
  "Return the live buffer that owns the concept map network, or nil.
Prefers the current buffer when it is a `concept-mode' buffer, then
`concept-map-concept-buffer'."
  (or (and (derived-mode-p 'concept-mode)
           (hash-table-p concept-map-network-graph)
           (current-buffer))
      (let ((buf (bound-and-true-p concept-map-concept-buffer)))
        (and (buffer-live-p buf) buf))))

(defun concept-map--parents-of (graph)
  "Return a hash table mapping each node in GRAPH to its parents.
Every node in GRAPH is a key, including leaves with no children."
  (let ((parents-of (make-hash-table :test 'equal)))
    (maphash
     (lambda (parent children)
       (unless (gethash parent parents-of)
         (puthash parent nil parents-of))
       (dolist (child children)
         (puthash child (cons parent (gethash child parents-of)) parents-of)))
     graph)
    parents-of))

(defun concept-map--focus-concepts ()
  "Return the focus concepts of this buffer, in buffer order."
  (let (foci)
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "^~ +" nil t)
        (let ((name (concept-current-concept)))
          (when (and name (not (string-empty-p name)))
            (push name foci)))))
    (nreverse foci)))

(defun concept-map--root-counts (foci graph)
  "Return a hash table of root -> count for FOCI resolved within GRAPH."
  (let ((parents-of (concept-map--parents-of graph))
        (memo (make-hash-table :test 'equal))
        (visiting (make-hash-table :test 'equal))
        (counts (make-hash-table :test 'equal)))
    (dolist (focus foci)
      (concept--increment-frequency
       (cdr (concept-map--find-root focus parents-of memo visiting))
       counts))
    counts))

(defun concept-map--node-in-graph-p (graph node)
  "Return non-nil if NODE is a key of GRAPH, including a nil-valued leaf."
  (not (eq (gethash node graph 'concept-map--absent) 'concept-map--absent)))

(defun concept-map--sorted-counts (counts)
  "Return (ROOT . COUNT) pairs from COUNTS, most common first.
Ties break alphabetically by root."
  (let (pairs)
    (maphash (lambda (root count) (push (cons root count) pairs)) counts)
    (sort pairs (lambda (a b)
                  (or (> (cdr a) (cdr b))
                      (and (= (cdr a) (cdr b))
                           (string< (car a) (car b))))))))

(defun concept-map--subgraph-below (graph scope)
  "Return the subgraph of GRAPH reachable from SCOPE, excluding SCOPE.
The same shape as GRAPH; its roots are the nodes immediately below SCOPE."
  (let ((nodes (make-hash-table :test 'equal))
        (stack (copy-sequence (gethash scope graph))))
    (while stack
      (let ((node (pop stack)))
        (unless (gethash node nodes)
          (puthash node t nodes)
          (dolist (child (gethash node graph))
            (push child stack)))))
    (let ((sub (make-hash-table :test 'equal)))
      (maphash (lambda (node _)
                 (puthash node
                          (seq-filter (lambda (c) (gethash c nodes))
                                      (gethash node graph))
                          sub))
               nodes)
      sub)))

(defun concept-map-root-concept-counts (&optional buffer scope)
  "Return (ROOT . COUNT) pairs, most common first, for BUFFER.
BUFFER defaults to the buffer owning `concept-map-network-graph'.
COUNT is the number of focus concepts resolving to ROOT.
With SCOPE, return the roots of the submap immediately below SCOPE
and the focus concepts in that submap that resolve to each of them."
  (let ((buf (or buffer (concept-map--network-source-buffer))))
    (unless buf
      (user-error "The network hash table has not been setup yet. Aborting!"))
    (with-current-buffer buf
      (unless (hash-table-p concept-map-network-graph)
        (user-error "The network hash table has not been setup yet. Aborting!"))
      (if (null scope)
          (concept-map--sorted-counts
           (concept-map--root-counts (concept-map--focus-concepts)
                                     concept-map-network-graph))
        (let* ((sub (concept-map--subgraph-below
                     concept-map-network-graph scope))
               (foci (seq-filter (lambda (focus)
                                   (concept-map--node-in-graph-p sub focus))
                                 (concept-map--focus-concepts))))
          (concept-map--sorted-counts (concept-map--root-counts foci sub)))))))

(defun concept-map-most-common-root (&optional buffer)
  "Return the root concept with the most focus concepts in BUFFER.
Costs a full walk of every focus concept: a single winner cannot in
general be found without tallying the rest."
  (caar (concept-map-root-concept-counts buffer)))

(defun concept-map--unique-children (graph root)
  "Return ROOT's distinct immediate children in GRAPH."
  (delete-dups (copy-sequence (gethash root graph))))

(defun concept-map--subgraph-stats (graph root)
  "Return (DESCENDANTS . EDGES) for the subgraph reachable from ROOT.
DESCENDANTS counts distinct nodes other than ROOT; EDGES counts
distinct parent-to-child relationship edges inside that subgraph."
  (let ((seen (make-hash-table :test 'equal))
        (edges (make-hash-table :test 'equal))
        (stack (list root)))
    (puthash root t seen)
    (while stack
      (let ((node (pop stack)))
        (dolist (child (gethash node graph))
          (puthash (cons node child) t edges)
          (unless (gethash child seen)
            (puthash child t seen)
            (push child stack)))))
    (cons (1- (hash-table-count seen))
          (hash-table-count edges))))

(defun concept-map--column-number-lessp (column a b)
  "Return non-nil if entry A sorts before B numerically in COLUMN."
  (< (string-to-number (aref (cadr a) column))
     (string-to-number (aref (cadr b) column))))

(defun concept-map--root-table-entries ()
  "Return `tabulated-list-entries' for the root table buffer."
  (let ((source (bound-and-true-p concept-map-concept-buffer))
        (scope (bound-and-true-p concept-map-root-table-scope)))
    (when (buffer-live-p source)
      (with-current-buffer source
        (let ((graph concept-map-network-graph))
          (when (hash-table-p graph)
            (mapcar
             (lambda (pair)
               (let* ((root (car pair))
                      (stats (concept-map--subgraph-stats graph root)))
                 (list root
                       (vector root
                               (number-to-string (cdr pair))
                               (number-to-string
                                (length (concept-map--unique-children graph root)))
                               (number-to-string (car stats))
                               (number-to-string (cdr stats))))))
             (concept-map-root-concept-counts source scope))))))))

(defun concept-map--root-table-revert (&optional _ignore-auto _noconfirm)
  "Recompute and print the rows of the root table buffer."
  (interactive)
  (tabulated-list-print t))

(defun concept-map-show-root-concepts (&optional source scope)
  "Display root concepts and their multiplicities in a table buffer.
With SOURCE, use that buffer's concept map.  With SCOPE, show the roots
of the submap immediately below SCOPE instead of the whole map."
  (interactive)
  (let ((source (or source (concept-map--network-source-buffer))))
    (unless source
      (user-error "The network hash table has not been setup yet. Aborting!"))
    (let ((buf (get-buffer-create
                (if scope
                    (format "*concept roots of %s*" scope)
                  "*concept roots*"))))
      (with-current-buffer buf
        (concept-map-root-table-mode)
        (setq-local concept-map-concept-buffer source)
        (setq-local concept-map-root-table-scope scope)
        ;; Do NOT touch `header-line-format': `tabulated-list-init-header'
        ;; owns it, and that is where the column headings live.
        (setq-local mode-line-process
                    (if scope
                        (format " below %s" (propertize scope 'face 'bold))
                      " whole map"))
        (setq tabulated-list-entries #'concept-map--root-table-entries)
        (tabulated-list-print))
      (pop-to-buffer buf))))

(defun concept-map-root-table-jump-to-root ()
  "Jump to the first focus line of the concept on this row."
  (interactive)
  (let ((root (tabulated-list-get-id))
        (source (bound-and-true-p concept-map-concept-buffer)))
    (unless (stringp root)
      (user-error "No concept on this row"))
    (unless (buffer-live-p source)
      (user-error "The source concept map buffer is gone"))
    (let ((pos (with-current-buffer source
                 (save-excursion
                   (goto-char (point-min))
                   (and (re-search-forward
                         (concat "^~ +" (regexp-quote root) "[[:blank:]]*$")
                         nil t)
                        (copy-marker (match-beginning 0)))))))
      (unless pos
        (user-error "No focus line for `%s' in %s" root source))
      (pop-to-buffer source)
      (goto-char pos)
      (beginning-of-line))))

(defvar-local concept-bar-overlays nil)

(defface concept-box-glyph
  '((t :inherit default
       :height 1.0))
  "Face used for structural box-drawing glyphs.")

(defface concept-data-glyph
  '((t :inherit shadow
       :height 1.0))
  "Face used for structural box-drawing glyphs.")

(defconst concept-box-glyphs
  '(("|" . ("│" . concept-box-glyph))
    ("~" . ("┼" . concept-box-glyph))
    ("@" . ("├" . concept-box-glyph))
    ("{" . ("⌜" . concept-data-glyph))
    ("}" . ("⌟" . concept-data-glyph))
    ("[" . ("⌜" . concept-data-glyph))
    ("]" . ("⌟" . concept-data-glyph))
    ("‘" . ("⌜" . concept-data-glyph))
    ("’" . ("⌟" . concept-data-glyph))))

(defun concept-bar-add-overlay (start end source)
  (let* ((entry (cdr (assoc source concept-box-glyphs)))
         (glyph (car entry))
         (face (cdr entry)))
    (when entry
      (let ((ov (make-overlay start end (current-buffer) t)))
        (if (and (string= source "~")
                 (eq (point) (1+ (point-min))))
            (overlay-put ov 'display "┬")
          (overlay-put ov 'display glyph))
        (overlay-put ov 'face face)
        (overlay-put ov 'evaporate t)
        (push ov concept-bar-overlays)))))

(defconst concept-bars--matcher
  "^|[ ]+\\([[{‘]\\)\\|^\\([|~@]\\)\\|\\([]}’]\\)[ ]*$")

(defvar-local concept-bar-overlays nil
  "Overlays installed by `concept-bars-refresh' in this buffer.")

(defun concept-bars-refresh (&optional beg end _length)
  "Refresh unicode overlays for the concept map.
With BEG and END, refresh only the lines spanning that region."
  (unless (derived-mode-p 'concept-mode)
    (user-error "Not in a concept buffer"))
  (let ((beg (or beg (point-min)))
        (end (or end (point-max))))
    (save-excursion
      (goto-char beg) (forward-line -1) (setq beg (point))
      (goto-char (min end (point-max))) (forward-line 1) (setq end (point))
      ;; drop only overlays inside the region about to be rescanned
      (let (kept)
        (dolist (ov concept-bar-overlays)
          (if (and (overlay-buffer ov)
                   (or (< (overlay-start ov) beg)
                       (>= (overlay-start ov) end)))
              (push ov kept)
            (delete-overlay ov)))
        (setq concept-bar-overlays kept))
      (goto-char beg)
      (while (re-search-forward concept-bars--matcher end t)
        (let ((opening    (match-string-no-properties 1))
              (data-block (match-string-no-properties 2))
              (expo-end   (match-string-no-properties 3)))
          (cond
           (opening
            (concept-bar-add-overlay (match-beginning 0) (1+ (match-beginning 0)) "|")
            (concept-bar-add-overlay (match-beginning 1) (match-end 1) opening))
           (t
            (let ((group (if data-block 2 3)))
              (unless (and (eq group 3)
                           (not (or (eobp)
                                    (concept-on-exposition-line)
                                    (save-excursion
                                      (backward-char)
                                      (concept-on-exposition-line)))))
                (concept-bar-add-overlay
                 (match-beginning group) (match-end group)
                 (or data-block expo-end)))))))))))

(define-minor-mode concept-bar-display-mode
  "Display ASCII diagram characters as Unicode box-drawing glyphs."
  :lighter " CBAR"
  (if concept-bar-display-mode
      (progn
        (add-hook 'after-change-functions #'concept-bars-refresh nil t)
        (concept-bars-refresh))
    (remove-hook 'after-change-functions #'concept-bars-refresh t)
    (mapc #'delete-overlay concept-bar-overlays)
    (setq concept-bar-overlays nil)))

(add-hook 'concept-mode-hook
          #'concept-bar-display-mode)

(defun concept-double-click-context-command (event)
  (interactive "e")
  (mouse-set-point event)
  (call-interactively #'concept-follow-dwim))

(defun concept-map-current-element ()
  "Return the current concept map element at point."
  (cond ((concept-on-focus-line)
         "Focus Concept")
        ((concept-on-data-concept-line)
         "Data Concept")
        ((concept-on-relationship-line)
         "Relationship")
        ((concept-on-resource-line)
         "Resource")
        ((concept-on-attribute-line)
         "Attribute")
        ((concept-on-exposition-line)
         "Exposition")))

(defun concept-map-is-empty ()
  (save-excursion
    (goto-char (point-min))
    (skip-syntax-forward " ")
    (= (point) (point-max))))

(defun concept-map-has-only-focus-lines ()
  (save-excursion
    (goto-char (point-min))
    (let ((valid t)
          (has-focus-line nil))
      (while (and valid (not (eobp)))
        (cond
         ;; Blank line, possibly containing spaces or tabs.
         ((looking-at-p "^[ \t]*$")
          nil)
         ((looking-at-p "^~")
          (setq has-focus-line t))
         ;; Anything else makes the buffer invalid.
         (t
          (setq valid nil)))
        (forward-line 1))
      (and valid has-focus-line))))

(defun concept-map-has-only-focus-and-relationship-lines ()
  (save-excursion
    (goto-char (point-min))
    (let ((valid t)
          (has-focus-line nil)
          (has-relationship-line nil))
      (while (and valid (not (eobp)))
        (cond
         ((looking-at-p "^[ \t]*$") nil)
         ((looking-at-p "^~") (setq has-focus-line t))
         ((and (looking-at-p "^| +:")
               (save-excursion
                 (forward-line -1)
                 (looking-at-p "^~")))
          (setq has-relationship-line t))
         (t
          (setq valid nil)))
        (forward-line 1))
      (and valid has-focus-line has-relationship-line))))

(defun concept-map-has-a-full-relationship-block-but-no-resources ()
  (save-excursion
    (goto-char (point-min))
    (let ((valid t)
          (has-focus-line nil)
          (has-relationship-line nil)
          (has-data-concept-line nil)
          (has-full-block nil)
          (has-resource-line nil))
      (while (and valid (not (eobp)))
        (cond
         ((looking-at-p "^[ \t]*$")
          nil)
         ((looking-at-p "^~")
          (setq has-focus-line t))
         ((and (looking-at-p "^| +:")
               (save-excursion
                 (forward-line -1)
                 (or (looking-at-p "^~")
                     (looking-at-p concept-object-line-regexp))))
          (setq has-relationship-line t))
         ((and (looking-at-p concept-object-line-regexp)
               (save-excursion
                 (forward-line -1)
                 (and (looking-at-p "^| +:")
                      (progn
                        (forward-line -1)
                        (looking-at-p "^~")))))
          (setq has-full-block t
                has-data-concept-line t))
         ((and (looking-at-p concept-object-line-regexp)
               (save-excursion
                 (forward-line -1)
                 (or (looking-at-p "^| +:")
                     (looking-at-p concept-object-line-regexp))))
          (setq has-data-concept-line t))
         (t
          (setq valid nil)))
        (forward-line 1))
      (and valid has-focus-line has-relationship-line
           has-data-concept-line has-full-block
           (not has-resource-line)))))

(defun concept-map-has-a-full-relationship-block-and-a-resource-line-but-no-attributes ()
  (save-excursion
    (goto-char (point-min))
    (let ((valid t)
          (has-focus-line nil)
          (has-relationship-line nil)
          (has-data-concept-line nil)
          (has-full-block nil)
          (has-resource-line nil)
          (has-attribute-line nil))
      (while (and valid (not (eobp)))
        (cond
         ((looking-at-p "^[ \t]*$")
          nil)
         ((looking-at-p "^~")
          (setq has-focus-line t))
         ((and (looking-at-p "^| +:")
               (save-excursion
                 (forward-line -1)
                 (or (looking-at-p "^~")
                     (looking-at-p concept-object-line-regexp))))
          (setq has-relationship-line t))
         ((and (looking-at-p concept-object-line-regexp)
               (save-excursion
                 (forward-line -1)
                 (and (looking-at-p "^| +:")
                      (progn
                        (forward-line -1)
                        (looking-at-p "^~")))))
          (setq has-full-block t
                has-data-concept-line t))
         ((and (looking-at-p concept-object-line-regexp)
               (save-excursion
                 (forward-line -1)
                 (or (looking-at-p "^| +:")
                     (looking-at-p concept-object-line-regexp))))
          (setq has-data-concept-line t))
         ((and (looking-at-p "^@")
               (save-excursion
                 (forward-line -1)
                 (looking-at-p concept-object-line-regexp)))
          (setq has-resource-line t))
         ((looking-at-p concept-attribute-group-keyword-regexp)
          (setq has-attribute-line t))
         (t
          (setq valid nil)))
        (forward-line 1))
      (and valid has-focus-line has-relationship-line
           has-data-concept-line has-full-block has-resource-line
           (not has-attribute-line)))))

(defun concept-map-complexity-status ()
  "Return structural information about the current concept map.

The result is a property list containing flags used to determine
completion candidates."
  (save-excursion
    (goto-char (point-min))
    (let ((valid t)
          (nonblank nil)
          (has-focus nil)
          (has-relationship nil)
          (has-data-concept nil)
          (has-relationship-block nil)
          (has-resource-block nil)
          (has-resource nil)
          (has-attribute nil)
          (has-exposition nil)
          (previous nil)
          (previous-previous nil))
      (while (and valid (not (eobp)))
        (let ((current
               (cond
                ((looking-at-p "^[ \t]*$")                     'blank)
                ((looking-at-p "^~")                           'focus)
                ((looking-at-p "^| +:")                        'relationship)
                ((looking-at-p "^| +[^[{‘: ][^ ]+[^]}‘: ] *$") 'data-concept)
                ;; TODO: Are concept names beginning with ( or . or ; valid?
                ;;       Are concept names ending with ) or ; or . valid?
                ((looking-at-p "^@")                           'resource)
                ((looking-at-p "^| +[[{‘]")                    'exposition)
                ((looking-at-p "^| +[^[{‘: ]+: *$")            'attribute)
                (t 'unknown))))
          (unless (eq current 'blank)
            (setq nonblank t))
          (pcase current
            ('blank nil)
            ('focus (setq has-focus t))
            ('relationship
             (if (memq previous '(focus data-concept))
                 (setq has-relationship t)
               (setq valid nil)))
            ('data-concept
             (if (memq previous '(relationship data-concept))
                 (progn
                   (setq has-data-concept t)
                   (when (and (eq previous-previous 'focus)
                              (eq previous 'relationship))
                     (setq has-relationship-block t)))
               (setq valid nil)))
            ('resource
             (if (memq previous '(data-concept exposition))
                 (setq has-resource t)
               (setq valid nil)))
            ('attribute
             (if (memq previous '(resource exposition))
                 (setq has-attribute t)
               (setq valid nil)))
            ('exposition
             (if (memq previous '(exposition attribute))
                 (progn
                   (setq has-exposition t)
                   (when (and (eq previous-previous 'resource)
                              (eq previous 'attribute))
                     (setq has-resource-block t)))
               (setq valid nil)))
            ('unknown
             (debug)
             (setq valid nil)))
          (setq previous-previous previous
                previous current)
          (forward-line 1)))
      (list :empty (not nonblank)
            :valid valid
            :focus has-focus
            :relationship has-relationship
            :data-concept has-data-concept
            :relationship-block has-relationship-block
            :resource-block has-resource-block
            :resource has-resource
            :attribute has-attribute
            :exposition has-exposition))))

(defun concept-insert-new-focus-concept ()
  "Insert a new focus concept."
  (interactive)
  (if (concept-map-is-empty)
      (progn (beginning-of-line)
             (insert "~ "))
    (concept-goto-current-focus)
    (concept-repeat-focus-concept)
    (end-of-line)
    (concept-kill-data-dwim)))

(defun concept-insert-new-data-concept ()
  "Insert a new data concept in the relationship block."
  (interactive)
  (cond ((and (concept-on-focus-line)
              (< 1 (concept-relationship-count)))
         (concept-goto-next-concept)
         (concept-add-dwim 1))
        ((concept-on-focus-line)
         (end-of-line)
         (concept-insert-dwim))
        ((or (concept-on-relationship-line)
             (concept-on-data-concept-line))
         (concept-insert-dwim))
        ((concept-in-resource-block)
         (concept-goto-last-concept)
         (concept-insert-dwim))))

(defun concept-insert-new-resource-block ()
  "Insert new resource block."
  (interactive)
  (cond ((concept-in-relationship-block)
            (if (< 0 (concept-resource-block-count))
                (progn (concept-goto-next-resource)
                       (concept-repeat-dwim 1)
                       (end-of-line)
                       (concept-kill-data-dwim))
              (outline-end-of-subtree)
              (when (not (concept-current-line-empty-p))
                (newline))
              (insert "@ ")))
           (t (concept-goto-current-resource)
              (concept-repeat-dwim 1)
              (end-of-line)
              (concept-kill-data-dwim))))

(defun concept-insert-new-relationship-group (name)
  "Insert a new relationship group."
  (interactive "P")
  (cond ((or (concept-on-focus-line)
             (concept-on-data-concept-line))
         (when (concept-on-last-line-p)
           (progn
             (end-of-line)
             (newline)
             (forward-line -1)))
         (concept-add-new-data nil)
         (insert (if name (format ":%s" name) ":")))
        ((and (concept-on-relationship-line)
              (save-excursion
                (forward-line)
                (concept-on-data-concept-line)))
         (concept-goto-next-relationship-boundary)
         (insert "| :" (if name (format "%s\n" name) "\n"))
         (forward-line -1)
         (end-of-line))))

(defun concept-goto-next-boundary-dwim ()
  "Move to the next boundary, but do it how I mean to."
  (interactive)
  (cond ((or (concept-on-focus-line) (concept-on-resource-line))
         (forward-line)
         (end-of-line))
        ((concept-in-relationship-block)
         (if (save-excursion (forward-char) (or (concept-on-focus-line) (concept-on-resource-line)))
             (progn (forward-line) (end-of-line))
           (concept-goto-next-relationship-boundary)
           (forward-char -1)))
        ((concept-in-resource-block)
         (if (save-excursion (forward-char 2) (or (concept-on-focus-line) (concept-on-resource-line)))
             (progn (forward-line) (end-of-line))
           (concept-goto-next-attribute-boundary)
           (forward-char -2)))
        ((concept-in-resource-block)
         (concept-goto-next-attribute-boundary)
         (forward-char -2))
        (t
         (concept-goto-next-focus))))

(defun concept-goto-previous-boundary-dwim ()
  "Move to the previous boundary, but do it how I mean to."
  (interactive)
  (cond
   ((or (concept-on-focus-line) (concept-on-resource-line))
    (forward-line -1)
    (end-of-line))
   ((concept-in-relationship-block)
    (if (save-excursion (forward-char -1)
                        (or (concept-on-focus-line) (concept-on-resource-line)))
        (progn (forward-line -1) (end-of-line))
      (concept-goto-previous-relationship-boundary)
      (end-of-line)))
   ((concept-in-resource-block)
    (if (save-excursion (forward-char -2)
                        (or (concept-on-focus-line) (concept-on-resource-line)))
        (progn (forward-line -1) (end-of-line))
      (concept-goto-previous-attribute-boundary)
      (end-of-line)))
   (t
    (concept-goto-previous-focus))))

(defun concept-insert-new-attribute-group ()
  "Insert a new attribute group in the buffer."
  (interactive)
  (cond ((concept-on-resource-line)
         (when (concept-on-last-line-p)
           (progn
             (end-of-line)
             (newline)
             (forward-line -1)))
         (concept-add-new-data nil)
         (insert ":")
         (backward-char))
        ((and (concept-on-attribute-line)
              (save-excursion
                (forward-line)
                (concept-on-exposition-line)))
         (forward-line)
         (concept-goto-next-attribute-boundary)
         (insert "| :\n")
         (forward-line -1)
         (end-of-line)
         (backward-char))
        ((concept-on-exposition-line)
         (concept-add-new-data nil)
         (insert ":")
         (backward-char))))

(defun concept-insert-new-expository-data ()
  "Insert a new piece of expository data into the buffer."
  (interactive)
  (when (or (concept-on-exposition-line)
               (concept-on-attribute-line))
       (concept-insert-dwim)))

(defun concept-insert-map-element (choice)
  "Insert a new concept map element before or after the current line.
This can help new users create concept maps from scratch. All they have
to do is type the keystrokes over and over."
  (interactive
   (let* ((candidates (cond ((concept-map-is-empty)
                             (list "Focus Concept"))
                            ((concept-map-has-only-focus-lines)
                             (list "Focus Concept" "Relationship"))
                            ((concept-map-has-only-focus-and-relationship-lines)
                             (list "Focus Concept" "Relationship" "Data Concept"))
                            ((concept-map-has-a-full-relationship-block-but-no-resources)
                             (list "Focus Concept" "Relationship" "Data Concept" "Resource"))
                            ((concept-map-has-a-full-relationship-block-and-a-resource-line-but-no-attributes)
                             (list "Focus Concept" "Data Concept" "Relationship" "Resource" "Attribute"))
                            (t
                             (list "Focus Concept" "Data Concept" "Relationship" "Resource" "Attribute" "Exposition" "Template"))))
          (choice
           (completing-read
            "Insert Concept Map Element: "
            candidates nil t
            (pcase (concept-map-current-element)
              ("Focus Concept" "Relationship")
              ("Relationship"  "Data Concept")
              ("Data Concept"  "Resource")
              ("Resource"      "Attribute")
              ("Attribute"     "Exposition")))))
     (list choice)))
  (pcase choice
    ("Focus Concept"
     (concept-insert-new-focus-concept))
    ("Data Concept"
     (concept-insert-new-data-concept))
    ("Relationship"
     (concept-insert-new-relationship-group))
    ("Resource"
     (concept-insert-new-resource-block))
    ("Attribute"
     (concept-insert-new-attribute-group))
    ("Exposition"
     (concept-insert-new-expository-data))
    ("Template"
     (concept-enter-new-tempel-template nil))))

(defun concept-enter-new-tempel-template (arg)
  "Enter a new template at the end of the current idea.
Alternatively, move to the existing temporary template configuration
data if it already exists."
  (interactive "P")
  (concept-goto-current-focus)
  (if arg
      (let ((on-first (concept-on-first-line-p)))
        (unless (concept-on-focus-line)
          (user-error "The first line should be a focus line. Aborting!"))
        (if on-first
            (progn
              (beginning-of-line)
              (open-line 1))
          (forward-line -1)
          (beginning-of-line)
          (unless (concept-in-temporary-block)
            (outline-end-of-subtree)
            (when (not (concept-current-line-empty-p))
              (newline)))
          (end-of-line)))
    (outline-end-of-subtree)
    (when (and (not (concept-current-line-empty-p))
               (not (concept-in-temporary-block)))
      (newline))))

(defun concept--end-of-subtree ()
  (outline-end-of-subtree)
  (while (concept-current-line-empty-p)
    (delete-backward-char 1))
  (when (concept-in-temporary-block)
    (concept-goto-previous-block-boundary)
    (when (concept-on-exposition-line)
      (backward-char))))

(defun concept-end-of-subtree ()
  "Move to the end of the current outline subtree.
Unlike `outline-end-of-subtree', this recognizes temporary blocks and acts accordingly."
  (interactive)
  (let ((pt (point)))
    (concept--end-of-subtree)
    (when (eq pt (point))
      (forward-line)
      (when (not (eobp))
        (concept--end-of-subtree)))))

(defun concept-end-of-previous-subtree ()
  (interactive)
  (concept-goto-current-focus)
  (forward-line -1)
  (outline-end-of-subtree))

(defun concept-forward (arg)
  "Move forward intelligently to an editable place in the concept map."
  (interactive "P")
  (if arg
      (progn
        (concept-goto-next-block-boundary)
        (end-of-line))
    (if (and (concept-in-temporary-block)
             (not (looking-at " *$")))
        (forward-sexp)
      (let* ((on-expo-line (concept-on-exposition-line))
             (thing (or (thing-at-point 'symbol t)
                        (and (eq (point) (point-min))
                             (looking-at "~")
                             "~")))
             (n (length thing))
             (on-sigil (member thing '("|" "@" "~"))))
        (cond
         ((and (looking-at " *$")
               (concept-on-last-line-in-block-p)
               (or (concept-in-temporary-block)
                   (save-excursion
                     (forward-line)
                     (concept-in-temporary-block))))
          (if (save-excursion
                (forward-line)
                (concept-in-temporary-block))
              (progn
                (forward-line)
                (beginning-of-line))
            (forward-line)
            (skip-chars-forward "|@~ ")))
         (on-expo-line
          (let ((delim (concept-current-delimiter)))
            (if (save-excursion (search-forward delim (line-end-position) t))
                (search-forward delim)
              (forward-line)
              (beginning-of-line)
              (if (concept-on-exposition-line)
                  (progn
                    (re-search-forward " +")
                    (forward-char))
                (re-search-forward " +")))))
         ((or (eolp)
              (looking-at " ")
              (looking-at ": *$"))
          (when (looking-at " +$")
            (end-of-line))
          (re-search-forward "[ ]+")
          (when (or (looking-at ":")
                    (looking-at "[[{‘]"))
            (forward-char)))
         ((< 1 n)
          (if (save-excursion (search-forward "--" (line-end-position) t))
              (progn (search-forward "--")
                     (backward-char))
            (end-of-line)
            (skip-syntax-backward " ")
            (when (save-excursion
                    (backward-char)
                    (looking-at ":"))
              (backward-char))))
         ((and on-sigil (bolp))
          (re-search-forward " +")
          (when (looking-at ":")
            (forward-char)))
         ((save-excursion (search-forward "--" (line-end-position) t))
          (search-forward "--")
          (backward-char))
         (t
          (end-of-line)
          (skip-syntax-backward " ")
          (when (save-excursion
                  (backward-char)
                  (looking-at ":"))
            (backward-char))))))))

(defun concept-beginning-of-idea ()
  (when (or (concept-in-relationship-block)
            (concept-in-resource-block))
    (save-excursion
      (concept-goto-current-focus)
      (goto-char (line-beginning-position))
      (point))))

(defun concept-backward (arg)
  "Move backward intelligently to an editable place in the concept map."
  (interactive "P")
  (if arg
      (progn
        (concept-goto-previous-block-boundary)
        (end-of-line))
    (if (and (concept-in-temporary-block)
             (not (looking-at "^ *")))
        (backward-sexp)
      (let* ((on-expo-line (concept-on-exposition-line))
             (thing (thing-at-point 'symbol t))
             (n (length thing))
             (on-sigil (member thing '("|" "@" "~"))))
        (cond ((and (concept-in-temporary-block)
                    (save-excursion
                      (forward-line -1)
                      (beginning-of-line)
                      (or (concept-in-relationship-block)
                          (concept-in-resource-block)))
                    (bolp))
               (forward-line -1)
               (end-of-line)
               (skip-chars-backward " ")
               (when (concept-on-exposition-line)
                 (backward-char)))
              (on-expo-line
               (let ((delim (concept-current-delimiter)))
                 (if (not (save-excursion (search-forward delim (line-end-position) t)))
                     (if (not (save-excursion (backward-char) (looking-at delim)))
                         (progn (search-backward delim) (forward-char))
                       (forward-line -1)
                       (if (concept-on-exposition-line)
                           (progn
                             (beginning-of-line)
                             (search-forward delim))
                         (end-of-line)
                         (skip-syntax-backward " ")
                         (backward-char))))))
              ((member (char-before) (mapcar #'string-to-char (list "|" "@" "~")))
               (forward-line -1)
               (end-of-line)
               (skip-chars-backward " ")
               (when (concept-on-exposition-line)
                 (search-backward (concept-current-delimiter))
                 (forward-char)))
              ((or (bolp)
                   (eq (char-before) ?\s)
                   (and (looking-at " +[^ ]")
                        (not (looking-at " +$"))))
               (forward-line -1)
               (end-of-line)
               (if (concept-on-exposition-line)
                   (progn
                     (search-backward (concept-current-delimiter))
                     (forward-char))
                 (end-of-line)
                 (unless (concept-on-blank-line)
                   (skip-syntax-backward " "))
                 (when (looking-at ":")
                   (backward-char))))
              ((looking-at " +$")
               (if (concept-on-exposition-line)
                   (progn
                     (search-backward (concept-current-delimiter))
                     (forward-char))
                 (skip-syntax-backward " ")))
              ((save-excursion (search-backward "--" (line-beginning-position) t))
               (search-backward "--")
               (forward-char))
              ((concept-on-relationship-line)
               (if (not (eq (char-before) (string-to-char ":")))
                   (progn
                     (re-search-backward ":" (line-beginning-position) t)
                     (forward-char))
                 (forward-line -1)
                 (end-of-line)
                 (skip-chars-backward " ")))
              (t
               (search-backward " ")
               (forward-char)))))))

;;; --- BEGIN

(defconst concept--funcall-bracket-pairs
  '((?\( . ?\)) (?\[ . ?\]) (?\{ . ?\}) (?\u2018 . ?\u2019))
  "Opening brackets paired with their closers.
Add (?< . ?>) here if you want angle brackets to quote values too.")

(defun concept--funcall-closer-for (char)
  "Return the closing bracket matching CHAR, or nil if CHAR is not one."
  (cdr (assq char concept--funcall-bracket-pairs)))

(defun concept--funcall-convert-value (s)
  "Interpret string S as a Lisp value."
  (cond ((member s '("NIL" "FALSE" "NO")) nil)
        ((member s '("T"   "TRUE" "YES")) t)
        ((string-match-p "\\`-?[0-9]+\\'" s)
         (string-to-number s))
        ((string-match-p "\\`-?[0-9]*\\.[0-9]+\\'" s)
         (string-to-number s))
        (t s)))

(defun concept--funcall-normalize-arglist (arglist)
  "Split ARGLIST into (REQUIRED OPTIONAL REST)."
  (let ((req '()) (opt '()) (rest nil) (state 'req))
    (dolist (a arglist)
      (cond
       ((eq a '&optional) (setq state 'opt))
       ((eq a '&rest)     (setq state 'rest))
       ((memq a '(&key &allow-other-keys)) (setq state 'opt))
       ((eq a '&aux)      (setq state 'aux))
       ((eq state 'aux)   nil)
       (t (let ((name (if (consp a) (car a) a)))
            (when (symbolp name)
              (cond ((eq state 'req)  (push name req))
                    ((eq state 'opt)  (push name opt))
                    ((eq state 'rest) (setq rest name))))))))
    (list (nreverse req) (nreverse opt) rest)))

(defun concept--funcall-match-param (name params)
  "Return the parameter in PARAMS matching NAME, or nil.
Matching is exact first, then by unambiguous prefix."
  (let ((name (downcase name)))
    (or (seq-find (lambda (p)
                    (string= name (downcase (symbol-name p))))
                  params)
        (let ((hits (seq-filter
                     (lambda (p)
                       (string-prefix-p name (downcase (symbol-name p))))
                     params)))
          (when (= 1 (length hits)) (car hits))))))

(defconst concept--funcall-closers
  (mapcar #'cdr concept--funcall-bracket-pairs)
  "The closing brackets, derived from `concept--funcall-bracket-pairs'.")

(defun concept--funcall-tokenize (string)
  "Split STRING into tokens.
A token is (t . CONTENT) for a bracketed value whose outermost bracket
pair has been stripped, or (nil . TEXT) for a bare word.

Bracket characters are special only at the start of a token.  A token
that begins with one of the delimiters in
`concept--funcall-bracket-pairs' is a bracketed value, closed by the
matching bracket; a second opening bracket of the same kind inside it
is an error, as is running off the end of STRING.  Brackets of any
other kind inside a group are ordinary content, so `[{a]' yields the
literal string `{a' and `{b]}' yields `b]'.

A bare word may not contain a bracket character at all, so `b}b' and
`b[b' are errors.  The one exception is an opening bracket that
directly follows a colon, which ends the word and begins a group, so
`foo:[a b]' attaches the group `[a b]' to the keyword `foo'.

Nothing may immediately follow a closing bracket: after a group the
next character must be whitespace or the end of STRING."
  (let ((i 0) (len (length string)) (tokens '()))
    (while (< i len)
      (let ((c (aref string i)))
        (cond
         ((memq c '(?\s ?\t ?\n ?\r ?\f))
          (setq i (1+ i)))
         ((concept--funcall-closer-for c)
          (let ((closer (concept--funcall-closer-for c))
                (start (1+ i)))
            (setq i (1+ i))
            (while (and (< i len) (not (eq (aref string i) closer)))
              (when (eq (aref string i) c)
                (error "More than one `%c' in the same argument group" c))
              (setq i (1+ i)))
            (when (>= i len)
              (error "Unterminated `%c' in argument string" c))
            (push (cons t (substring string start i)) tokens)
            (setq i (1+ i))
            (when (and (< i len)
                       (not (memq (aref string i) '(?\s ?\t ?\n ?\r ?\f))))
              (error "Unexpected `%c' immediately after `%c'"
                     (aref string i) closer))))
         (t
          (let ((start i) (done nil))
            (while (and (< i len) (not done))
              (let ((ch (aref string i)))
                (cond
                 ((memq ch '(?\s ?\t ?\n ?\r ?\f))
                  (setq done t))
                 ((and (> i start)
                       (eq (aref string (1- i)) ?:)
                       (concept--funcall-closer-for ch))
                  (setq done t))
                 ((or (concept--funcall-closer-for ch)
                      (memq ch concept--funcall-closers))
                  (error "Stray `%c' in argument string" ch))
                 (t
                  (setq i (1+ i))))))
            (push (cons nil (substring string start i)) tokens))))))
    (nreverse tokens)))

(defun concept--funcall-events (tokens)
  "Flatten TOKENS into a list of events.
An event is (:keyword . NAME) or (:value . STRING).  A bare token of
the form `name:value' yields two events; `name:' yields only the first."
  (let (events)
    (dolist (tok tokens)
      (let ((braced (car tok))
            (text   (cdr tok)))
        (if (and (not braced)
                 (string-match "\\`\\([[:alnum:]_-]+\\):\\(.*\\)\\'" text))
            (progn
              (push (cons :keyword (match-string 1 text)) events)
              (let ((v (match-string 2 text)))
                (unless (string= v "")
                  (push (cons :value v) events))))
          (push (cons :value text) events))))
    (nreverse events)))

(defun concept-funcall-parse-string-args (string &optional function ignore-unknown)
  "Parse STRING into (POSITIONAL . KEYWORDS).
…
When IGNORE-UNKNOWN is non-nil and FUNCTION is supplied, a keyword that
matches no parameter is kept, with its value, instead of signalling;
`concept--funcall-resolve' drops it."
  (let* ((arglist (and function
                       (ignore-errors (help-function-arglist function t))))
         (norm    (concept--funcall-normalize-arglist arglist))
         (req     (nth 0 norm))
         (opt     (nth 1 norm))
         (rest    (nth 2 norm))
         (all     (append req opt (and rest (list rest))))
         (events  (concept--funcall-events
                   (concept--funcall-tokenize string)))
         (positional '())
         (keywords   '())
         (current    nil))
    (dolist (ev events)
      (if (eq (car ev) :keyword)
          (let* ((name    (cdr ev))
                 (param   (and all (concept--funcall-match-param name all)))
                 (unknown (and function all (null param))))
            (when (and unknown (not ignore-unknown))
              (error "Unknown keyword `%s' for `%S'" name function))
            (when (and current
                       (null (cdr (assoc (car current) keywords)))
                       (not (and ignore-unknown (null (cdr current)))))
              (error "Missing value for keyword `%s'" (car current)))
            (setq current (cons name param))
            (push (cons name nil) keywords))
        (let ((val (cdr ev)))
          (cond
           ((null current)
            (push val positional))
           ((and rest (eq (cdr current) rest))
            (setcdr (assoc (car current) keywords)
                    (append (cdr (assoc (car current) keywords)) (list val))))
           (t
            (setcdr (assoc (car current) keywords) (list val))
            (setq current nil))))))
    (when (and current
               (null (cdr (assoc (car current) keywords)))
               (not (and ignore-unknown (null (cdr current)))))
      (error "Missing value for keyword `%s'" (car current)))
    (cons (nreverse positional) (nreverse keywords))))

(defun concept--funcall-resolve (positional keywords function &optional ignore-unknown)
  "Assemble the final argument list for FUNCTION.
POSITIONAL is a list of value strings and KEYWORDS an alist mapping
keyword names to lists of value strings, as returned by
`concept-funcall-parse-string-args'.  Return a list of Lisp values
ready for FUNCTION, filling gaps between supplied optional arguments
with nil and appending the `&rest' parameter last.  Signal an error
naming any required argument that was not supplied.

When IGNORE-UNKNOWN is non-nil, keywords that match no parameter of
FUNCTION are silently dropped rather than signalled."
  (let* ((arglist (ignore-errors (help-function-arglist function t)))
         (norm    (concept--funcall-normalize-arglist arglist))
         (req     (nth 0 norm))
         (opt     (nth 1 norm))
         (rest    (nth 2 norm))
         (params  (append req opt))
         (all     (if rest (append params (list rest)) params)))
    (if (null all)
        ;; Unknown arglist: pass every value through, in order.
        (append (mapcar #'concept--funcall-convert-value positional)
                (seq-mapcat (lambda (kw)
                              (mapcar #'concept--funcall-convert-value
                                      (cdr kw)))
                            keywords))
      (let ((slots  (make-vector (length params) nil))
            (filled (make-vector (length params) nil))
            (rest-vals nil))
        ;; Keywords claim their slots.
        (dolist (kw keywords)
          (let* ((name  (car kw))
                 (raw   (cdr kw))
                 (param (concept--funcall-match-param name all)))
            (cond
             ((null param)
              (unless ignore-unknown
                (error "Unknown keyword `%s' for `%S'" name function)))
             ((and rest (eq param rest))
              (setq rest-vals
                    (append rest-vals
                            (mapcar #'concept--funcall-convert-value raw))))
             (t
              (let ((idx (seq-position params param #'eq)))
                (aset slots idx (concept--funcall-convert-value (car raw)))
                (aset filled idx t))))))
        ;; Positional values fill the remaining slots, in order.
        (let ((pos positional) (idx 0))
          (while (< idx (length params))
            (unless (aref filled idx)
              (when pos
                (aset slots idx (concept--funcall-convert-value (car pos)))
                (aset filled idx t)
                (setq pos (cdr pos))))
            (setq idx (1+ idx)))
          (when pos
            (if rest
                (setq rest-vals
                      (append rest-vals
                              (mapcar #'concept--funcall-convert-value pos)))
              (error "Too many positional arguments for `%S'" function))))
        ;; Every required parameter must be present.
        (let ((missing '()) (idx 0))
          (while (< idx (length req))
            (unless (aref filled idx) (push (nth idx req) missing))
            (setq idx (1+ idx)))
          (when missing
            (setq missing (nreverse missing))
            (error "Missing required argument%s %s for `%S'%s"
                   (if (cdr missing) "s" "")
                   (mapconcat (lambda (p) (format "`%s'" p)) missing ", ")
                   function
                   (if (cdr missing) ""
                     (format "; supply it positionally or as `%s: VALUE'"
                             (car missing))))))
        ;; Drop trailing unsupplied optionals; pad interior gaps with nil.
        (let ((last -1) (i 0))
          (while (< i (length params))
            (when (aref filled i) (setq last i))
            (setq i (1+ i)))
          (let ((args '()) (i 0))
            (while (<= i last)
              (push (aref slots i) args)
              (setq i (1+ i)))
            (setq args (nreverse args))
            (when rest (setq args (append args rest-vals)))
            args))))))

(defun concept-funcall-with-string-args (function string &optional ignore-unknown)
  "Invoke FUNCTION with arguments parsed from STRING.
When IGNORE-UNKNOWN is non-nil, keywords that name no parameter of
FUNCTION are ignored rather than signalling an error."
  (let ((parsed (concept-funcall-parse-string-args
                 string function ignore-unknown)))
    (apply function
           (concept--funcall-resolve (car parsed) (cdr parsed)
                                     function ignore-unknown))))

;;; --- END

(defun concept-serialize-temporary-block-at-point ()
  "Serialize a temporary block by turning it into a metadata resource."
  (interactive)
  (when-let* ((reg (concept-get-temporary-block-region)))
    (let ((text (concept-get-temporary-block-string)))
      (goto-char (car reg))
      (open-line 1)
      (insert "@ metadata")
      (newline)
      (insert "| temporary-block:")
      (dolist (line (string-split text "\n"))
        (insert (format "\n| %s" (concept-pick-needed-data-delimiters line)))
        (backward-char)
        (insert line)
        (end-of-line))
      (forward-line)
      (concept-kill-temporary-block-region)
      (forward-line -1)
      (end-of-line)
      (backward-char))))

(defun concept-deserialize-temporary-block-resource-at-point ()
  "Deserialize a metadata resource into a temporary block."
  (interactive)
  (when (concept-in-resource-block)
    (when-let* ((resource (concept-current-resource-name))
                (keys (concept-resource-block-keys))
                (has-temp-block (member "temporary-block" keys)))
      (concept-goto-key-in-resource-block "temporary-block")
      (let ((data (concept-get-attribute-data)))
        (concept-goto-current-resource)
        (let ((beg (line-beginning-position)))
          (let ((end (save-excursion
                       (outline-end-of-subtree)
                       (when (concept-in-temporary-block)
                         (re-search-backward "^|" beg t))
                       (point))))
            (kill-region beg end)))
        (dolist (line data)
          (insert (format "%s\n" line)))
        (kill-line)
        (forward-line -1)
        (end-of-line)))))

(defun concept-serialize-all-temporary-blocks-below ()
  "Serialize all remaining temporary blocks in the buffer."
  (when (concept-in-temporary-block)
    (concept-serialize-temporary-block-at-point))
  (when (concept-map-has-more-temporary-blocks)
    (concept-goto-next-temporary-block)
    (concept-serialize-all-temporary-blocks-below)))

(defun concept-serialize-all-temporary-blocks ()
  "Serialize all temporary blocks in the buffer."
  (goto-char (point-min))
  (concept-serialize-all-temporary-blocks-below))

(defun concept-in-temporary-block ()
  "Test if the cursor is in a temporary block context.
Temporary blocks, ends of buffers, and blank lines are different. A
completely blank line is not part of a temporary block if it is at the
end of the file or if it is not at the boundary of a resource block or a
relationship block."
  (not (or (and (eq (point) (line-beginning-position)) (eobp))
           (concept-in-relationship-block)
           (concept-in-resource-block)
           (when (not (concept-on-first-line-p))
             (save-excursion
               (forward-line -1)
               (or (concept-on-focus-line)
                   (concept-on-resource-line)
                   (concept-on-relationship-line)
                   (concept-on-attribute-line))))
           (when (not (concept-on-last-line-p))
             (save-excursion
               (forward-line)
               (or (concept-on-exposition-line)
                   (concept-on-data-concept-line)))))))

(defun concept-get-temporary-block-region ()
  "Get the region boundaries of the current temporary block."
  (when (and (derived-mode-p 'concept-mode)
             (concept-in-temporary-block))
    (let ((start (point))
          beg end)
      (save-excursion
        (beginning-of-line)
        (while (and (not (bobp)) (concept-in-temporary-block))
          (forward-line -1))
        (unless (concept-in-temporary-block)
          (forward-line))
        (setq beg (point))
        (goto-char start)
        (while (or (eobp) (concept-in-temporary-block))
          (forward-line))
        (unless (concept-in-temporary-block)
          (forward-line -1))
        (end-of-line)
        (setq end (point)))
      (cons beg end))))

(defun concept-get-temporary-block-region-before-current-line ()
  "Push back by a line the current temporary block region."
  (when-let* ((reg (concept-get-temporary-block-region)))
    (let ((beg (car reg))
          (end (cdr reg)))
    (save-excursion
      (goto-char end)
      (forward-line -1)
      (when (concept-in-temporary-block)
        (end-of-line)
        (cons beg (point)))))))

(defun concept-activate-temporary-block-region ()
  "Activate the whole temporary block region at point."
  (when-let* ((reg (concept-get-temporary-block-region)))
    (let ((beg (car reg))
          (end (cdr reg)))
      (goto-char beg)
      (set-mark end)
      (activate-mark))))

(defun concept-activate-temporary-block-region-before-current-line ()
  "Activate the whole temporary block region at point."
  (when-let* ((reg (concept-get-temporary-block-region-before-current-line)))
    (let ((beg (car reg))
          (end (cdr reg)))
      (goto-char beg)
      (set-mark end)
      (activate-mark))))

(defun concept-mark-idea (arg)
  "Mark the whole current idea.
If ARG is an integer greater than 1, then also mark the next ARG-1 ideas
along with it."
  (interactive "p")
  (when (< arg 1)
    (setq arg 1))
  (concept-goto-current-focus)
  (beginning-of-line)
  (let ((beg (point)))
    (dotimes (i (1- arg))
      (concept-goto-next-concept-block))
    (concept--end-of-subtree)
    (let ((end (point)))
      (goto-char beg)
      (set-mark end)
      (activate-mark))))

(defun concept-mark-group ()
  "Mark the current group of data.

This works inside both relationship groups and attribute groups."
  (interactive)
  (cond ((and (concept-in-relationship-block)
              (concept-on-data-concept-line))
         (concept-goto-first-data-concept-in-relationship-group)
         (beginning-of-line)
         (let ((beg (point)))
           (concept-goto-last-data-concept-in-relationship-group)
           (let ((end (point)))
             (goto-char beg)
             (set-mark end)
             (activate-mark))))
        ((and (concept-in-resource-block)
              (concept-on-exposition-line))
         (concept-goto-first-exposition-line-in-attribute-group)
         (beginning-of-line)
         (let ((beg (point)))
           (concept-goto-final-exposition-line-in-attribute-group)
           (forward-char 1)
           (let ((end (point)))
             (goto-char beg)
             (set-mark end)
             (activate-mark))))))

(defun concept-mark-block (arg)
  "Marks the whole block so you can act on it.

When ARG is supplied it marks the whole idea instead. The number
supplied should be positive, in which case that number of ideas in total
will be marked."
  (interactive "P")
  (if arg
      (if (concept-in-temporary-block)
          (concept-activate-temporary-block-region)
        (concept-mark-idea
         (cond ((listp arg) 1)
               ((natnump arg) arg)
               (t 1))))
    (cond ((concept-in-relationship-block)
           (when-let* ((reg (concept-find-relationship-block-extent t)))
             (goto-char (car reg))
             (set-mark (cdr reg))
             (activate-mark)))
          ((concept-in-resource-block)
           (when-let* ((reg (concept-find-resource-block-extent t)))
             (goto-char (car reg))
             (set-mark (cdr reg))
             (activate-mark)))
          (t (concept-activate-temporary-block-region)))))

(defun concept-mark-data-dwim ()
  "Mark the data associated with a concept map element at point.
Unlike `concept-copy-data-dwim', this doesn't put any data on the `kill-ring'."
  (interactive)
  (let (beg end)
    (cond ((and (concept-on-exposition-line)
                (concept-inside-delimiters-p))
           (let* ((opening (concept-current-delimiter))
                  (closing (concept-closing-delimiter opening)))
             (setq beg (1+ (search-backward opening (line-beginning-position) t)))
             (setq end (1- (search-forward closing (line-end-position) t)))))
          ((concept-on-relationship-line)
           (end-of-line)
           (backward-sexp)
           (setq beg (point)
                 end (line-end-position)))
          ((concept-on-attribute-line)
           (beginning-of-line)
           (re-search-forward "[ ]+")
           (setq beg (point))
           (let ((colon (save-excursion
                          (search-forward ":" (line-end-position) t))))
             (setq end (if colon (1- colon) (point-max)))))
          ((or (concept-on-concept-line)
               (concept-on-resource-line))
           (end-of-line)
           (backward-sexp)
           (setq beg (point)
                 end (line-end-position))))
    (when (and beg end)
      (goto-char beg)
      (set-mark end)
      (activate-mark)
      (message "Marked: %s"
               (replace-regexp-in-string
                "\n+" " "
                (truncate-string-to-width
                 (string-trim (buffer-substring-no-properties beg end))
                 60 nil nil " ... (truncated)"))))))

(defgroup concept-noncontiguous nil
  "Additive, noncontiguous region marking."
  :group 'concept)

(defcustom concept-noncontiguous--ignored-commands '(exchange-point-and-mark)
  "Commands whose regions are never absorbed automatically."
  :type '(repeat symbol))

(defface concept-noncontiguous--face
  '((t :inherit secondary-selection))
  "Face for accumulated ranges.")

(defvar-local concept-noncontiguous--marks nil
  "Unmerged (BEG . END) spans, in the order they were absorbed.")

(defvar-local concept-noncontiguous--ranges nil
  "Sorted list of (BEG . END) intervals currently accumulated.")

(defvar-local concept-noncontiguous--overlays nil
  "Overlays displaying `concept-noncontiguous--ranges'.")

(defvar-local concept-noncontiguous--pending nil
  "Non-nil if the current command activated the mark.")

(defvar-local concept-noncontiguous--prior-region nil
  "Region active before the current command, if any.")

(defvar-local concept-noncontiguous--xor-default nil
  "If non-nil, absorption uses symmetric difference for this session.")

(defun concept-noncontiguous--subtract (beg end ranges)
  "Return RANGES with [BEG,END) removed."
  (let (out)
    (dolist (r ranges)
      (let ((a (car r)) (b (cdr r)))
        (cond
         ((or (<= b beg) (>= a end))
          (push r out))
         (t
          (when (< a beg) (push (cons a beg) out))
          (when (> b end) (push (cons end b) out))))))
    (nreverse out)))

(defun concept-noncontiguous--uncovered (beg end ranges)
  "Return the pieces of [BEG,END) that RANGES do not cover."
  (let ((pieces (list (cons beg end))))
    (dolist (r ranges)
      (let (next)
        (dolist (p pieces)
          (let ((a (max (car p) (car r)))
                (b (min (cdr p) (cdr r))))
            (if (>= a b)
                (push p next)
              (when (< (car p) (car r))
                (push (cons (car p) (car r)) next))
              (when (> (cdr p) (cdr r))
                (push (cons (cdr r) (cdr p)) next)))))
        (setq pieces (nreverse next))))
    pieces))

(defun concept-noncontiguous--normalize (ranges)
  "Sort RANGES and merge overlapping or adjacent intervals."
  (let ((sorted (sort (copy-sequence ranges)
                      (lambda (a b) (< (car a) (car b)))))
        acc)
    (dolist (r sorted)
      (when (< (car r) (cdr r))
        (if (and acc (<= (car r) (cdr (car acc))))
            (setcar acc (cons (car (car acc)) (max (cdr (car acc)) (cdr r))))
          (push r acc))))
    (nreverse acc)))

(defun concept-noncontiguous--absorb (beg end &optional toggle)
  "Add [BEG,END) to the accumulation.
If TOGGLE is non-nil, symmetrically difference it instead.
Every distinct span is also logged in `concept-noncontiguous--marks'."
  (when (< beg end)
    (let* ((old concept-noncontiguous--ranges)
           (span (cons beg end))
           (new (if toggle
                    (append (concept-noncontiguous--subtract beg end old)
                            (concept-noncontiguous--uncovered beg end old))
                  (cons span old))))
      (unless (member span concept-noncontiguous--marks)
        (push span concept-noncontiguous--marks))
      (setq concept-noncontiguous--ranges (concept-noncontiguous--normalize new))
      (concept-noncontiguous--redisplay))))

(defun concept-noncontiguous--redisplay ()
  "Redraw overlays for the accumulated ranges."
  (mapc #'delete-overlay concept-noncontiguous--overlays)
  (setq concept-noncontiguous--overlays nil)
  (dolist (r concept-noncontiguous--ranges)
    (let ((ov (make-overlay (car r) (cdr r) nil t nil)))
      (overlay-put ov 'face 'concept-noncontiguous--face)
      (overlay-put ov 'priority 100)
      (push ov concept-noncontiguous--overlays))))

(defun concept-noncontiguous--cancel ()
  "Remove all accumulated ranges and forget the marked-span log."
  (mapc #'delete-overlay concept-noncontiguous--overlays)
  (setq concept-noncontiguous--overlays nil
        concept-noncontiguous--ranges nil
        concept-noncontiguous--pending nil
        concept-noncontiguous--prior-region nil
        concept-noncontiguous--marks nil))

(defun concept-noncontiguous--update-lighter ()
  "Show the session variant in the mode line for this buffer."
  (setq-local minor-mode-alist
              (cons (list 'concept-noncontiguous-mark-mode
                          (if concept-noncontiguous--xor-default " NCM-xor" " NCM"))
                    (assq-delete-all 'concept-noncontiguous-mark-mode
                                     (copy-sequence (default-value 'minor-mode-alist))))))

(defun concept-noncontiguous--current-region ()
  "Return (BEG . END) of the active region, or nil."
  (when (and mark-active (mark t))
    (cons (region-beginning) (region-end))))

(defun concept-noncontiguous--accept-region (&optional toggle)
  "Commit the active region into the accumulation.
With TOGGLE non-nil, symmetrically difference it instead of adding."
  (let ((r (concept-noncontiguous--current-region)))
    (unless r (user-error "No active region"))
    (concept-noncontiguous--absorb (car r) (cdr r) toggle)
    (deactivate-mark t)))

(defun concept-noncontiguous--pre-command ()
  "Remember the active region before the command runs."
  (setq concept-noncontiguous--prior-region
        (and mark-active (mark t)
             (cons (region-beginning) (region-end)))))

(defun concept-noncontiguous--on-activate ()
  "Note that the current command activated the mark."
  (when (and concept-noncontiguous-mark-mode
             (not (memq this-command concept-noncontiguous--ignored-commands)))
    (setq concept-noncontiguous--pending t)))

(defun concept-noncontiguous--post-command ()
  "Absorb regions produced by mark commands.
A zero-length activation (what `C-SPC' makes before any motion) is left
alone: the mark stays active so the region can be extended by hand and
committed with `concept-noncontiguous-accept'."
  (when concept-noncontiguous--pending
    (setq concept-noncontiguous--pending nil)
    (let ((new (concept-noncontiguous--current-region))
          (old concept-noncontiguous--prior-region)
          (xor concept-noncontiguous--xor-default))
      (when (and new (< (car new) (cdr new)))
        (when (and old (< (car old) (cdr old)))
          (concept-noncontiguous--absorb (car old) (cdr old) xor))
        (concept-noncontiguous--absorb (car new) (cdr new) xor)
        (deactivate-mark t))))
  (setq concept-noncontiguous--prior-region nil))

(defun concept-noncontiguous-accept (arg)
  "Commit the active region into the accumulated region.
It is normally added.  It is removed instead when ARG is non-nil or when
this session was started in symmetric-difference mode."
  (interactive "P")
  (let ((toggle (or arg concept-noncontiguous--xor-default)))
    (concept-noncontiguous--accept-region toggle)
    (message "Noncontiguous mark: %s (%d interval%s, %s)"
             (if toggle "removed" "added")
             (length concept-noncontiguous--ranges)
             (if (= 1 (length concept-noncontiguous--ranges)) "" "s")
             (if toggle "symmetric difference" "additive"))))

(defun concept-noncontiguous-accept-toggle ()
  "Symmetrically difference the active region into the accumulation."
  (interactive)
  (concept-noncontiguous--accept-region t))

(defun concept-noncontiguous-set-mark (arg)
  "Run `set-mark-command', or with ARG toggle the active region."
  (interactive "P")
  (if (and arg (concept-noncontiguous--current-region))
      (concept-noncontiguous-accept-toggle)
    (call-interactively #'set-mark-command)))

;;;###autoload
(defun concept-noncontiguous-clear-region ()
  "Remove everything accumulated inside the active region.
Also trims the marked-span log the same way, so a later
`concept-noncontiguous-overlaps' does not resurrect cleared spans.
With no active region, clear everything."
  (interactive)
  (let ((r (concept-noncontiguous--current-region)))
    (if (null r)
        (progn
          (concept-noncontiguous--cancel)
          (message "Noncontiguous mark: cleared all"))
      (setq concept-noncontiguous--ranges
            (concept-noncontiguous--normalize
             (concept-noncontiguous--subtract (car r) (cdr r)
                                              concept-noncontiguous--ranges)))
      (let (trimmed)
        (dolist (m concept-noncontiguous--marks)
          (dolist (piece (concept-noncontiguous--subtract (car r) (cdr r)
                                                         (list m)))
            (push piece trimmed)))
        (setq concept-noncontiguous--marks (nreverse trimmed)))
      (concept-noncontiguous--redisplay)
      (deactivate-mark t)
      (message "Noncontiguous mark: cleared inside region (%d interval%s left)"
               (length concept-noncontiguous--ranges)
               (if (= 1 (length concept-noncontiguous--ranges)) "" "s")))))

(defun concept-noncontiguous-xor-toggle ()
  "Flip symmetric-difference vs additive behaviour for this session."
  (interactive)
  (setq concept-noncontiguous--xor-default
        (not concept-noncontiguous--xor-default))
  (concept-noncontiguous--update-lighter)
  (message "Noncontiguous mark: %s"
           (if concept-noncontiguous--xor-default
               "symmetric difference" "additive")))

(defun concept-noncontiguous-keyboard-quit ()
  "Cancel the accumulation and quit."
  (interactive)
  (concept-noncontiguous--cancel)
  (deactivate-mark t)
  (keyboard-quit))

;;;###autoload
(defun concept-noncontiguous-kill ()
  "Copy the accumulated ranges to the kill ring, one sub-region per line."
  (interactive)
  (unless concept-noncontiguous--ranges
    (user-error "Nothing accumulated"))
  (kill-new
   (mapconcat (lambda (r) (buffer-substring (car r) (cdr r)))
              concept-noncontiguous--ranges
              "\n"))
  (message "Copied %d range(s)" (length concept-noncontiguous--ranges)))

;;;###autoload
(defun concept-noncontiguous-mark-xor-mode (&optional arg)
  "Turn on a symmetric-difference session, or turn it off.
If `concept-noncontiguous-mark-mode' is off, or is on in additive mode,
enable it and make symmetric difference the default absorption
behaviour, keeping any ranges already accumulated.  If it is already
on in symmetric-difference mode, turn the mode off."
  (interactive "P")
  (if (and concept-noncontiguous-mark-mode
           concept-noncontiguous--xor-default
           (null arg))
      (progn
        (concept-noncontiguous-mark-mode -1)
        (message "Noncontiguous mark: off"))
    (unless concept-noncontiguous-mark-mode
      (concept-noncontiguous-mark-mode 1))
    (setq concept-noncontiguous--xor-default t)
    (concept-noncontiguous--update-lighter)
    (message "Noncontiguous mark: symmetric difference")))

(define-obsolete-function-alias 'concept-noncontiguous-mark-mode-variant
  #'concept-noncontiguous-mark-xor-mode "2026-12")

;;;###autoload
(define-minor-mode concept-noncontiguous-mark-mode
  "Accumulate an additive, noncontiguous region.
Any command that activates the mark has its region added to the
accumulation.  A region you build yourself (e.g. \\[set-mark-command]
then motion) is not absorbed until you commit it with `C-c RET'.
With a prefix argument, `C-SPC' symmetrically differences the active
region into the accumulation instead of adding it.
\\<concept-noncontiguous-mark-mode-map>\
`C-g' cancels the accumulation; `C-c m x' copies it to the kill ring;
`C-c m c' clears everything inside the active region."
  :lighter " NCM"
  :keymap (let ((map (make-sparse-keymap)))
            (define-key map (kbd "C-g")     #'concept-noncontiguous-keyboard-quit)
            (define-key map (kbd "C-SPC")   #'concept-noncontiguous-set-mark)
            (define-key map (kbd "C-c RET") #'concept-noncontiguous-accept)
            (define-key map (kbd "C-c m w") #'concept-noncontiguous-kill)
            (define-key map (kbd "C-c m c") #'concept-noncontiguous-clear-region)
            (define-key map (kbd "C-c m v") #'concept-noncontiguous-xor-toggle)
            map)
  (setq concept-noncontiguous--xor-default nil)
  (concept-noncontiguous--update-lighter)
  (if concept-noncontiguous-mark-mode
      (progn
        (concept-noncontiguous--cancel)
        (add-hook 'pre-command-hook   #'concept-noncontiguous--pre-command nil t)
        (add-hook 'post-command-hook  #'concept-noncontiguous--post-command nil t)
        (add-hook 'activate-mark-hook #'concept-noncontiguous--on-activate nil t))
    (remove-hook 'pre-command-hook   #'concept-noncontiguous--pre-command t)
    (remove-hook 'post-command-hook  #'concept-noncontiguous--post-command t)
    (remove-hook 'activate-mark-hook #'concept-noncontiguous--on-activate t)
    (concept-noncontiguous--cancel)))

(defun concept-noncontiguous-overlap-chain (ranges)
  "Return the union of consecutive pairwise overlaps in RANGES.
RANGES is a list of (BEG . END) cons cells, treated in ascending
buffer order.  Each neighbouring pair contributes its intersection;
those intersections are then merged.  A range with no overlap with
either neighbour contributes nothing."
  (let ((sorted (sort (copy-sequence ranges)
                      (lambda (a b) (< (car a) (car b)))))
        (balls nil))
    (while (cdr sorted)
      (let* ((a (car sorted))
             (b (cadr sorted))
             (lo (max (car a) (car b)))
             (hi (min (cdr a) (cdr b))))
        (when (< lo hi)
          (push (cons lo hi) balls)))
      (setq sorted (cdr sorted)))
    (concept-noncontiguous--normalize balls)))

;;;###autoload
(defun concept-noncontiguous-overlaps ()
  "Replace the accumulation with the union of consecutive overlaps.
The overlaps are computed from the log of marked spans; the log is then
replaced by the result too, so marks made afterwards chain off the
collapsed region.  If no neighbours overlap, nothing is changed."
  (interactive)
  (let ((marks (or concept-noncontiguous--marks
                   (user-error "Nothing marked"))))
    (let ((balls (concept-noncontiguous-overlap-chain marks)))
      (if (null balls)
          (message "Noncontiguous mark: no consecutive overlaps")
        (setq concept-noncontiguous--ranges
              (concept-noncontiguous--normalize balls))
        (setq concept-noncontiguous--marks (copy-sequence balls))
        (concept-noncontiguous--redisplay)
        (message "Overlapping segments: %d interval%s"
                 (length balls)
                 (if (= 1 (length balls)) "" "s"))))))

(defun concept-invert-block-relationships ()
  "Invert a single-source `:include' relationship block at point."
  (interactive)
  (unless (concept-in-relationship-block-with-only-include)
    (user-error "Not inside an :include-only relationship block"))
  (let* ((source  (concept-current-focus))
         (extent  (concept-find-relationship-block-extent t))
         (start   (car extent))
         (end     (cdr extent))
         (targets (save-excursion
                    (concept-goto-current-focus)
                    (concept-goto-next-relationship)
                    (concept-get-child-concepts))))
    (unless targets
      (user-error "No include targets found in relationship group!"))
    (atomic-change-group
      (delete-region start end)
      (goto-char start)
      (insert (mapconcat
               (lambda (target)
                 (format "~ %s\n| :include\n| %s" target source))
               targets
               "\n")))))

(defun concept-kill-last-temporary-block-region ()
  "Kill the whole temporary block region at or before point."
  (when (derived-mode-p 'concept-mode)
    (unless (concept-in-temporary-block)
      (concept-goto-current-focus)
      (forward-line -1))
    (when-let* ((reg (concept-get-temporary-block-region)))
      (let ((beg (car reg))
            (end (cdr reg)))
        (kill-region beg (1+ end)))
      (end-of-line))))

(defun concept-kill-temporary-block-region ()
  "Kill the whole temporary block region at or before point."
  (when (derived-mode-p 'concept-mode)
    (when-let* ((reg (concept-get-temporary-block-region)))
      (let ((beg (car reg))
            (end (cdr reg)))
        (kill-region beg (1+ end)))
      (end-of-line))))

(defun concept-kill-temporary-block-region-before-current-line ()
  "Kill the part of temporary block region above the current point."
  (when (derived-mode-p 'concept-mode)
    (when-let* ((reg (concept-get-temporary-block-region-before-current-line)))
      (let ((beg (car reg))
            (end (cdr reg)))
        (kill-region beg (1+ end)))
      (end-of-line))))

(defun concept-goto-last-line-in-resource-block ()
  "Move point to the last line in a resource block.
This only works if called within a resource block."
  (when (concept-in-resource-block)
    (outline-end-of-subtree)
    (when (concept-in-temporary-block)
      (re-search-backward "^|" nil t)
      (end-of-line))))

(defun concept-goto-last-line-in-temporary-block ()
  "Move point to the last line of a temporary block.
This only works if inside a temporary configuration block already."
  (when-let* ((reg (concept-get-temporary-block-region)))
    (goto-char (cdr reg))))

(defun concept-goto-first-line-in-temporary-block ()
  "Move point to the first line of a temporary block.
This only works if inside a temporary configuration block already."
  (when-let* ((reg (concept-get-temporary-block-region)))
    (goto-char (car reg))))

(defun concept-goto-last-line-in-block ()
  "Navigate to the last line in the block."
  (cond ((concept-in-relationship-block)
         (concept-goto-last-line-in-relationship-block))
        ((concept-in-resource-block)
         (concept-goto-last-line-in-resource-block))
        (t
         (concept-goto-last-line-in-temporary-block))))

(defun concept-goto-next-block-boundary ()
  "Navigate to the next boundary between relationship, resource, or
temporary blocks."
  ;; TODO: this might now be obsolete.
  (if (concept-in-temporary-block)
      (when-let* ((reg (concept-get-temporary-block-region)))
        (goto-char (1+ (cdr reg))))
    (if (concept-on-last-line-in-block-p)
        (if (looking-at " *$")
            (forward-char)
          (end-of-line)
          (forward-char))
      (concept-goto-last-line-in-block)
      (end-of-line)
      (forward-char))))

(defun concept-goto-previous-block-boundary ()
  "Navigate to the previous boundary between relationship, resource, or
temporary blocks."
  (if (concept-in-temporary-block)
      (when-let* ((reg (concept-get-temporary-block-region)))
        (goto-char (1- (car reg))))
    (beginning-of-line)
    (outline-previous-heading)
    (end-of-line)
    (skip-chars-backward " ")))

(defun concept-kill-next-temporary-block-region ()
  "Kill the whole temporary block region at or before point."
  (when (derived-mode-p 'concept-mode)
    (unless (concept-in-temporary-block)
      (concept-goto-current-focus)
      (outline-end-of-subtree))
    (when-let* ((reg (concept-get-temporary-block-region)))
      (let ((beg (car reg))
            (end (cdr reg)))
        (kill-region beg (1+ end)))
      (forward-line -1)
      (end-of-line))))

(defun concept-map-has-more-temporary-blocks (&optional direction)
  "Test whether there are more temporary blocks in the buffer."
  (when (null direction)
    (setq direction 1))
  (unless (and (integerp direction) (not (eq direction 0)))
    (user-error "Expand either positive or negative integers."))
  (save-excursion
    (let ((re "^[^@|~]"))
      (if (< 0 direction)
          (re-search-forward re nil t)
        (re-search-backward re nil t)))))

(defun concept-map-has-temporary-blocks ()
  "Test whether there are more temporary blocks in the buffer."
  (save-excursion
    (goto-char (point-min))
    (re-search-forward "^[^@|~]" nil t)))

(defun concept-goto-next-temporary-block ()
  "Move cursor to the next temporary block in the buffer."
  (when (derived-mode-p 'concept-mode)
    (if (concept-in-temporary-block)
        (progn
          (concept-goto-last-line-in-temporary-block)
          (forward-line))
      (when (concept-map-has-more-temporary-blocks)
        (if (concept-in-relationship-block)
            (concept-goto-current-focus)
          (concept-goto-current-resource))
        (outline-end-of-subtree)
        (unless (concept-in-temporary-block)
          (forward-line)
          (concept-goto-next-temporary-block))))))

(defun concept-goto-previous-temporary-block ()
  "Move cursor to the previous temporary block in the buffer."
  (when (derived-mode-p 'concept-mode)
    (if (concept-in-temporary-block)
        (progn
          (concept-goto-first-line-in-temporary-block)
          (forward-line -1))
      (when (concept-map-has-more-temporary-blocks -1)
        (concept-goto-current-focus)
        (forward-line -1)
        (unless (concept-in-temporary-block)
          (forward-line)
          (concept-goto-next-temporary-block))))))

(defun concept-get-temporary-block-string ()
  "Get the text for the whole temporary block at point.
This is useful in conjunction with `concept-funcall-with-string-args'."
  (when-let* ((reg (concept-get-temporary-block-region)))
    (let ((beg (car reg))
          (end (cdr reg)))
      (buffer-substring-no-properties beg end))))

(defun concept-get-temporary-block-string-before-current-line ()
  "Get the text for the whole temporary block at point minus the current line.
This is useful in conjunction with `concept-funcall-with-string-args'."
  (when-let* ((reg (concept-get-temporary-block-region-before-current-line)))
    (let ((beg (car reg))
          (end (cdr reg)))
      (buffer-substring-no-properties beg end))))

(defun concept--library-definitions (library)
  "Definitions recorded for LIBRARY (a base name string) in this session."
  (cdr (seq-find (lambda (e)
                   (string= library (file-name-base (car e))))
                 load-history)))

(defun concept--library-entries (library)
  "Return an alist (TYPE . SYMBOL) of definitions recorded for LIBRARY.
Entries such as (require . FEATURE), (provide . FEATURE) and
\(compiler-macro ...) are dropped."
  (seq-keep (lambda (entry)
              (cond
               ((and (consp entry)
                     (not (memq (car entry) '(require provide)))
                     (symbolp (cdr entry)))
                entry)
               ((and entry (symbolp entry)) (cons 'defvar entry))))
            (concept--library-definitions library)))

(defun concept--symbol-short-doc (sym)
  "Return the first line of SYM's documentation, or nil."
  (let ((doc (ignore-errors
               (cond ((fboundp sym) (documentation sym))
                     ((facep sym) (documentation-property sym 'face-documentation))
                     (t (documentation-property sym 'variable-documentation))))))
    (when (stringp doc)
      (car (split-string doc "\n" t)))))

(defconst concept--class-titles
  '((call . "Calls") (command . "Commands") (variable . "Variables")
    (face . "Faces") (property . "Properties") (symbol . "Symbols"))
  "Completion group titles, by concept class.")

(defun concept--cand-class (cand info)
  "Return the concept class recorded for CAND in the hash table INFO."
  (car (gethash (string-trim-right cand) info)))

(defconst concept--library-class-suffixes
  '((call . "calls") (command . "commands") (variable . "variables")
    (face . "faces") (property . "properties") (symbol . "symbols"))
  "Suffix appended to a symbol's name, by class.")

(defconst concept--library-type-classes
  '((defun . call) (defmacro . call) (defsubst . call) (defalias . call)
    (defvar . variable) (defconst . variable) (defcustom . variable)
    (defvar-local . variable) (defface . face))
  "Mapping of `load-history' definition types to concept classes.")

(defun concept--classify (type sym)
  "Return the concept class of SYM, defined by TYPE."
  (let ((cls (alist-get type concept--library-type-classes)))
    (cond ((eq cls 'call) (if (commandp sym) 'command 'call))
          (cls cls)
          (t 'symbol))))

(defun concept--library-completion-table (entries &optional default-group)
  "Return a cons (COLLECTION . INFO) for ENTRIES, an alist (TYPE . SYMBOL).
COLLECTION is a completion table whose candidates are symbol names
padded to a common width and grouped by concept class.  INFO maps
each unpadded name to a list (CLASS TYPE SYMBOL)."
  (let* ((name-width (apply #'max 0 (mapcar (lambda (e)
                                              (length (symbol-name (cdr e))))
                                            entries)))
         (type-width (apply #'max 0 (mapcar (lambda (e)
                                              (length (symbol-name (car e))))
                                            entries)))
         (name-pad (format "%%-%ds" name-width))
         (type-pad (format "%%-%ds" type-width))
         (info (make-hash-table :test #'equal)))
    (dolist (e entries)
      (puthash (symbol-name (cdr e))
               (list (concept--classify (car e) (cdr e)) (car e) (cdr e))
               info))
    (cons
     (lambda (string pred action)
       (if (eq action 'metadata)
           `(metadata
             (category . concept-library-symbol)
             (group-function
              . ,(lambda (cand transform)
                   (if transform
                       cand
                     (or default-group
                         (alist-get (car (gethash (string-trim-right cand) info))
                                    concept--class-titles)
                         "Symbols"))))
             (annotation-function
              . ,(lambda (cand)
                   (when-let* ((rec (gethash (string-trim-right cand) info)))
                     (format "  %s  %s"
                             (format type-pad (symbol-name (nth 1 rec)))
                             (or (concept--symbol-short-doc (nth 2 rec)) ""))))))
         (complete-with-action
          action
          (mapcar (lambda (e) (format name-pad (symbol-name (cdr e)))) entries)
          string pred)))
     info)))

(defun concept-insert-emacs-symbol-from-library-at-point (symbol)
  "Insert SYMBOL, a definition provided by an Emacs library.
SYMBOL is inserted with a suffix naming its class, e.g. \"foo-calls\"."
  (interactive
   (list
    (let* ((library
            (completing-read
             "Library: "
             (delete-dups
              (delq nil
                    (mapcar
                     (lambda (e)
                       (let ((file (file-name-base (car e))))
                         (when (not (string-match-p "\\(autoload\||loaddefs\\)" file))
                           file)))
                     load-history)))
             nil t))
           (table (concept--library-completion-table
                   (concept--library-entries library)))
           (name (completing-read "Symbol: " (car table) nil t))
           (trimmed (string-trim-right name))
           (class (or (car (gethash trimmed (cdr table))) 'symbol)))
      (setq concept-insert-at-point-command-menu-last-emacs-library library)
      (concat trimmed "-" (alist-get class concept--library-class-suffixes)))))
  (insert symbol))

(defun concept--buffer-entries (&optional buffer)
  "Return an alist (TYPE . SYMBOL) of definitions in BUFFER.
BUFFER defaults to `concept--most-recent-elisp-buffer'.  The result
has the same shape as `concept--library-entries', so it can be fed
straight to `concept--library-completion-table'."
  (with-current-buffer (or buffer (concept--most-recent-elisp-buffer))
    (save-excursion
      (save-restriction
        (widen)
        (goto-char (point-min))
        (let (entries)
          (while (progn (forward-comment (point-max)) (not (eobp)))
            (condition-case nil
                (let* ((form (read (current-buffer)))
                       (head (car-safe form))
                       (sym  (car-safe (cdr-safe form))))
                  (when (and (consp sym) (eq (car sym) 'quote))
                    (setq sym (cadr sym)))
                  (when (and head (symbolp head)
                             (string-match-p "\\`\\(cl-\\)?def" (symbol-name head))
                             sym (symbolp sym))
                    (push (cons head sym) entries)))
              (error (forward-line 1))))
          (nreverse entries))))))

(defun concept--buffer-completion-table (&optional buffer)
  "Completion table for definitions in BUFFER (see `concept--buffer-entries')."
  (concept--library-completion-table (concept--buffer-entries buffer)))

(defun concept-insert-emacs-symbol-from-last-file (symbol)
  "Insert SYMBOL, from a definition given in the last visited elisp file.
SYMBOL is inserted with a suffix naming its class, e.g. \"foo-calls\"."
  ;; TODO: this always places -symbols as the suffix when C-c C-a is pressed in
  ;;       the minibuffer.
  (interactive
   (list
    (let* ((mapbuf (current-buffer))
           (lispbuf (concept--most-recent-elisp-buffer mapbuf))
           (table   (concept--buffer-completion-table lispbuf))
           (name (completing-read "Symbol: " (car table) nil t))
           (trimmed (string-trim-right name))
           (class (or (car (gethash trimmed (cdr table))) 'symbol)))
      (concat trimmed "-" (alist-get class concept--library-class-suffixes)))))
  (insert symbol))

(defun concept--most-recent-backtrace-buffer (&optional _buffer)
  "Return the most recent *Backtrace* buffer."
  (or (seq-find (lambda (buf)
                  (with-current-buffer buf (derived-mode-p 'debugger-mode)))
                (buffer-list))
      (user-error "No *Backtrace* buffer found")))

(defun concept--backtrace-entries (&optional buffer)
  "Return an alist (calls . SYMBOL) of function calls in BUFFER.
BUFFER defaults to the most recent *Backtrace* buffer.  The result
has the same shape as `concept--library-entries', so it can be fed
straight to `concept--library-completion-table'."
  (with-current-buffer (or buffer (concept--most-recent-backtrace-buffer))
    (save-excursion
      (save-restriction
        (widen)
        (goto-char (point-min))
        (let (entries)
          (while (not (eobp))
            ;; A frame line is two spaces, a symbol, then "(".
            (when (looking-at "^  \\([^() \n]+\\)(")
              (push (cons 'calls (intern (match-string 1))) entries))
            (forward-line 1))
          (nreverse entries))))))

(defun concept--backtrace-completion-table (&optional buffer)
  "Completion table for frames in BUFFER (see `concept--backtrace-entries')."
  (concept--library-completion-table (concept--backtrace-entries buffer) "Calls"))

(defun concept-insert-emacs-symbol-from-backtrace (symbol)
  "Insert SYMBOL, taken from a frame in the last *Backtrace* buffer.
Every frame in a backtrace is a call, so SYMBOL always gets the
`calls' suffix."
  (interactive
   (list
    (let* ((btbuf (concept--most-recent-backtrace-buffer (current-buffer)))
           (table (concept--backtrace-completion-table btbuf))
           (name  (completing-read "Call: " (car table) nil t)))
      (concat (string-trim-right name)
              "-"
              (or (alist-get 'calls concept--library-class-suffixes)
                  "calls")))))
  (insert symbol))

(defconst concept--guts-type-classes
  '((functions . defun) (macros . defmacro) (variables . defvar))
  "Mapping of guts categories to `concept--library-type-classes' keys.
Custom variables are deliberately omitted: guts already includes every
custom variable in its `variables' list, and `defvar' classifies to the
same `variable' class, so mapping them again would just duplicate them.")

(defun concept--guts-entries (&optional buffer beg end)
  "Return an alist (TYPE . SYMBOL) for the expression in BUFFER.
BEG and END, if given, delimit the expression; otherwise the active
region or the enclosing expression at point is used."
  (with-current-buffer (or buffer (concept--most-recent-elisp-buffer))
    (let (entries)
      (pcase-dolist (`(,category . ,syms)
                     (guts-analyze-expression-symbols beg end))
        (let ((type (alist-get category concept--guts-type-classes)))
          (when type
            (dolist (sym syms) (push (cons type sym) entries)))))
      (nreverse entries))))

(defun concept--guts-completion-table (&optional buffer)
  "Completion table for the expression at point in BUFFER."
  (concept--library-completion-table (concept--guts-entries buffer)))

(defun concept-insert-emacs-symbol-from-expression ()
  "Insert a symbol used by the expression at point in the last elisp file.
The expression (or active region) is taken from
`concept--most-recent-elisp-buffer'.  The symbol is inserted with a
suffix naming its class, e.g. \"foo-calls\"."
  (interactive)
  (unless (require 'guts nil t)
    (user-error "Please first install the guts.el package!"))
  (let* ((lispbuf (concept--most-recent-elisp-buffer))
         (table   (concept--guts-completion-table lispbuf))
         (name    (completing-read "Symbol: " (car table) nil t))
         (trimmed (string-trim-right name))
         (class   (or (car (gethash trimmed (cdr table))) 'symbol)))
    (insert (concat trimmed "-" (alist-get class concept--library-class-suffixes)))))

(defun concept-insert-emacs-library-at-point (library)
  "Insert the package name PACKAGE as text at point."
  (interactive
   (list
    (let* ((libs (delq nil (mapcar #'car load-history)))
           (libs
            (nconc (delq nil
                         (mapcar
                          (lambda (l)
                            (setq l (file-name-nondirectory l))
                            (while
                                (not (equal (setq l (file-name-sans-extension l)) l)))
                            l)
                          libs))
                   libs)))
      (let* ((pick (completing-read
                    "Library: " libs
                    (lambda (lib)
                      (and
                       (null (file-name-extension lib))
                       (not (or (string-match-p "/" lib)
                                (string-match-p "loaddefs$" lib)
                                (string-match-p "autoloads$" lib)))))
                    t))
             (trimmed (string-trim-right pick)))
        (concat trimmed "-" "libraries")))))
  (insert library))

(defvar concept--primitive-sources nil
  "Cache mapping primitive names to \"src/FILE.c\".")

(defun concept--primitive-source-file (name)
  "Return the C source file of primitive NAME, or nil.
Requires the Emacs C sources (see `find-function-C-source-directory')."
  (unless concept--primitive-sources
    (setq concept--primitive-sources (make-hash-table :test #'equal))
    (when-let* ((dir find-function-C-source-directory))
      (dolist (file (directory-files dir t "\\`[^.]+\\.c\\'"))
        (with-temp-buffer
          (insert-file-contents file)
          (goto-char (point-min))
          (while (re-search-forward "DEFUN[A-Z_]* (\"\\([^\"]+\\)\"" nil t)
            (puthash (match-string 1)
                     (concat "src/" (file-name-nondirectory file))
                     concept--primitive-sources))))))
  (gethash name concept--primitive-sources))

(defun concept--primitive-entries ()
  "Return a sorted list of symbols naming primitives and special forms."
  (let (acc)
    (mapatoms
     (lambda (s)
       (when (and (fboundp s)
                  (not (string-prefix-p "(" (symbol-name s)))
                  (or (subr-primitive-p (symbol-function s))
                      (special-form-p s)))
         (push s acc))))
    (sort acc #'string<)))

(defun concept--primitive-alias (s)
  "Return the canonical name S is an alias of, or nil if S is canonical.
A subr object remembers the name given in its DEFUN; an alias shares
that object but lives under a different symbol, so the names disagree."
  (let ((fn (symbol-function s)))
    (cond
     ((symbolp fn) (unless (eq fn s) (symbol-name fn)))
     ((subr-primitive-p fn)
      (let ((canonical (format "%s" (subr-name fn))))  ; string or symbol
        (unless (equal canonical (symbol-name s))
          canonical))))))

(defun concept--primitive-info (symbols)
  "Return a hash mapping each primitive name to a list (TYPE FILE ALIAS).
TYPE is \"primitive-function\" or \"special-form\", FILE is the
\"src/...\" C source (falling back to the alias target's file), and
ALIAS is the canonical name when the symbol is an alias, else nil."
  (let ((info (make-hash-table :test #'equal)))
    (dolist (s symbols)
      (let* ((name  (symbol-name s))
             (alias (concept--primitive-alias s)))
        (puthash name
                 (list (if (special-form-p s) "special-form" "primitive-function")
                       (or (concept--primitive-source-file name)
                           (and alias (concept--primitive-source-file alias))
                           "")
                       alias)
                 info)))
    info))

(defun concept--primitive-completion-table (symbols)
  "Return a cons (COLLECTION . INFO) for primitive SYMBOLS.
INFO maps each name to a list (TYPE FILE ALIAS)."
  (let* ((name-width (apply #'max 0 (mapcar (lambda (s)
                                              (length (symbol-name s)))
                                            symbols)))
         (type-width (length "primitive-function"))
         (name-pad (format "%%-%ds" name-width))
         (type-pad (format "%%-%ds" type-width))
         (info (concept--primitive-info symbols)))
    (cons
     (lambda (string pred action)
       (if (eq action 'metadata)
           `(metadata
             (category . concept-primitive)
             (group-function
              . ,(lambda (cand transform)
                   (if transform
                       cand
                     (if (equal (car (gethash (string-trim-right cand) info))
                                "special-form")
                         "Special forms"
                       "Functions"))))
             (annotation-function
              . ,(lambda (cand)
                   (when-let* ((rec (gethash (string-trim-right cand) info)))
                     (format "  %s  %s%s"
                             (format type-pad (nth 0 rec))
                             (nth 1 rec)
                             (if (nth 2 rec)
                                 (format "  (alias of %s)" (nth 2 rec))
                               ""))))))
         (complete-with-action
          action
          (mapcar (lambda (s) (format name-pad (symbol-name s))) symbols)
          string pred)))
     info)))

(defun concept-insert-emacs-primitive-at-point (call)
  (interactive
   (list
    (let* ((table (concept--primitive-completion-table
                   (concept--primitive-entries)))
           (name (completing-read "Call: " (car table) nil t)))
      (concat (string-trim-right name) "-calls"))))
  (insert call))

(defun concept-insert-emacs-library-from-package-at-point (symbol)
  (interactive
   (list
    (let* ((library
            (completing-read
             "Library: "
             (delete-dups (mapcar (lambda (e) (file-name-base (car e)))
                                  load-history))
             nil t))
           (table (concept--library-completion-table
                   (concept--library-entries library)))
           (name (completing-read "Symbol: " (car table) nil t))
           (trimmed (string-trim-right name))
           (class (or (car (gethash trimmed (cdr table))) 'symbol)))
      (concat trimmed "-" (alist-get class concept--library-class-suffixes)))))
  (insert symbol))

(defun concept-insert-emacs-package-at-point (package)
  "Insert the package name PACKAGE as text at point."
  (interactive
   (list
    (progn
      (require 'finder-inf nil t)
      ;; Load the package list if necessary (but don't activate them).
      (unless package--initialized
        (package-initialize t))
      (let ((packages (append (mapcar #'car package-alist)
                              (mapcar #'car package-archive-contents)
                              (mapcar #'car package--builtins))))
        (setq packages (mapcar #'symbol-name packages))
        (let* ((pick (completing-read "Package: " packages nil t))
               (trimmed (string-trim-right pick)))
          (concat trimmed "-" "packages"))))))
  (insert package))

(defcustom concept-insert-at-point-command-menu
  '(("Emacs Lisp"
     "Call"
     concept-insert-elisp-call-name-at-point)
    ("Emacs Lisp"
     "Primitive"
     concept-insert-emacs-primitive-at-point)
    ("Emacs Lisp"
     "Variable"
     concept-insert-emacs-variable-name-at-point)
    ("Emacs Lisp"
     "Command"
     concept-insert-emacs-command-name-at-point)
    ("Emacs Lisp"
     "Face"
     concept-insert-emacs-face-name-at-point)
    ("Emacs Lisp"
     "Load Path"
     concept-insert-emacs-symbol-from-library-at-point)
    ("Emacs Lisp"
     "Library"
     concept-insert-emacs-library-at-point)
    ("Emacs Lisp"
     "Package"
     concept-insert-emacs-package-at-point)
    ("Emacs Lisp"
     "Last File"
     concept-insert-emacs-symbol-from-last-file)
    ("Emacs Lisp"
     "Last Expression"
     concept-insert-emacs-symbol-from-expression)
    ("Emacs Lisp"
     "Last Backtrace"
     concept-insert-emacs-symbol-from-backtrace)
    ("UNIX Shell"
     "Environment Variable"
     concept-insert-environment-variable-name-at-point)
    ("UNIX Shell"
     "Executable Command"
     concept-insert-shell-command-name-at-point)
    ("Concept Map"
     "Concept"
     concept-insert-concept-at-point))
  "Menu paths and commands for `concept-insert-at-point-dwim'.
Each entry is a list of menu-label strings followed by an
interactive command."
  :type '(repeat sexp)
  :group 'convenience)

(defvar-local concept-insert-at-point-command-menu-last-command
  #'concept-insert-concept-at-point
  "Last command selected from `concept-insert-at-point-command-menu'.")

(defvar-local concept-insert-at-point-command-menu-last-emacs-library
  nil
  "Last Emacs library selected from `concept-insert-emacs-symbol-from-library-at-point'.")

(defun concept-insert-at-point-dwim (dont-repeat-last-command)
  "Choose and run a command from `concept-insert-at-point-command-menu'.
Without a prefix argument, run the last command selected from the menu."
  (interactive "P")
  (if (not dont-repeat-last-command)
      (if (commandp concept-insert-at-point-command-menu-last-command)
          (call-interactively
           concept-insert-at-point-command-menu-last-command)
        (user-error "No command has been selected from the menu yet"))
    (let ((path nil))
      (catch 'done
        (while t
          (let* ((matching
                  (seq-filter
                   (lambda (item)
                     (equal path (seq-take item (length path))))
                   concept-insert-at-point-command-menu))
                 (choices
                  (delete-dups
                   (mapcar
                    (lambda (item) (nth (length path) item))
                    (seq-filter
                     (lambda (item)
                       (> (length item) (length path)))
                     matching)))))
            (unless choices
              (user-error "No menu entries below %s" path))
            (let* ((choice (completing-read "Choose: " choices nil t))
                   (new-path (append path (list choice)))
                   (command
                    (seq-some
                     (lambda (item)
                       (and (equal new-path (butlast item))
                            (car (last item))))
                     concept-insert-at-point-command-menu)))
              (if command
                  (progn
                    (unless (commandp command)
                      (user-error "%S is not an interactive command" command))
                    (setq concept-insert-at-point-command-menu-last-command
                          command)
                    (when (or (and (concept-in-relationship-block)
                                   (not (concept-on-relationship-line)))
                              (and (concept-on-exposition-line)
                                   (concept-inside-delimiters-p)))
                      (call-interactively command))
                    (throw 'done t))
                (setq path new-path)))))))))

(defun concept--append-missing-words (words text)
  "Append WORDS to TEXT, avoiding whole-word overlap at the join.

We expect WORDS to be a list of strings."
  (let* ((text-words (split-string text "-" t))
         (n          (min (length words) (length text-words)))
         (overlap    0))
    (while (> n 0)
      (if (equal (last text-words n) (seq-take words n))
          (setq overlap n
                n 0)
        (setq n (1- n))))
    (let ((remaining (nthcdr overlap words)))
      (if (null remaining)
          text
        (concat (string-remove-suffix "-" text)
                "-"
                (string-join remaining "-"))))))

(defcustom concept-preferred-suffix-alist
  '(("emacs-variables" . "variables")
    ("elisp-calls" . "calls")
    ("emacs-commands" . "commands"))
  "Fallback suffixes for focus phrases when there is no overlap with their
data concepts.

Each entry is (FOCUS . SUFFIX). If a FOCUS is not listed, the
whole focus phrase is inserted.

By default we illustrate with the case of emacs-variables. We have been
dropping emacs from the suffix and sticking just to variables."
  :type '(alist :key-type string :value-type string))

(defun concept--longest-contiguous-word-overlap (words-a words-b)
  "Return the longest contiguous overlap between WORDS-A and WORDS-B.

The result is (LENGTH A-END B-END), where A-END and B-END are
exclusive indexes of the matching sequence in each list.
Return (0 nil nil) when there is no overlap."
  (let ((best-length 0)
        (best-a-end nil)
        (best-b-end nil)
        (i 0))
    (while (< i (length words-a))
      (let ((j 0))
        (while (< j (length words-b))
          (let ((length 0))
            (while (and (< (+ i length) (length words-a))
                        (< (+ j length) (length words-b))
                        (equal (nth (+ i length) words-a)
                               (nth (+ j length) words-b)))
              (setq length (1+ length)))
            (when (> length best-length)
              (setq best-length length
                    best-a-end (+ i length)
                    best-b-end (+ j length))))
          (setq j (1+ j))))
      (setq i (1+ i)))
    (list best-length best-a-end best-b-end)))

(defun concept--complete-string-suffix (focus text)
  "Complete TEXT with words after its longest overlap with FOCUS.

If there is no overlap, use the configured suffix for FOCUS, or
the whole FOCUS if it has no entry in
`concept-preferred-suffix-alist'."
  (let* ((focus-words (split-string focus "-" t))
         (text-words  (split-string text "-" t))
         (overlap (concept--longest-contiguous-word-overlap
                   focus-words text-words))
         (length    (nth 0 overlap))
         (focus-end (nth 1 overlap))
         (remaining
          (if (> length 0)
              (nthcdr focus-end focus-words)
            (split-string
             (or (cdr (assoc focus concept-preferred-suffix-alist))
                 focus)
             "-" t))))
    (if (null remaining)
        text
      (concept--append-missing-words remaining text))))

(defun concept-make-shared-suffix-with-focus (arg)
  "Try to make the current data concept look more like the suffix at the end.

It won't do anything if the data concept ends with an s. If there is no
overlap in words between the two, then the focus will be appended to the
data concept, unless there is a match in the customizable variable
`concept-preferred-suffix-alist'. In that case, whatever the associate
text is gets inserted as the suffix."
  (interactive "P")
  (when (and (concept-in-relationship-block)
             (concept-on-data-concept-line))
    (if arg
        (progn
          (concept-goto-first-data-concept-in-relationship-group)
          (while (concept-on-data-concept-line)
            (concept-make-shared-suffix-with-focus nil)
            (forward-line))
          (forward-line -1)
          (end-of-line))
      (let ((data  (concept-current-concept))
            (focus (concept-current-focus)))
        (when (and (not (string-blank-p data))
                   (not (string-suffix-p "s" data)))
          (concept-kill-concept-or-resource-data)
          (insert (concept--complete-string-suffix focus data)))))))

(defun concept--entry-hyphen-suffixes (entry)
  "Return suffixes beginning at each hyphen-separated word boundary."
  (let ((words (split-string entry "-" t)))
    (seq-map
     (lambda (n)
       (string-join (seq-drop words n) "-"))
     (number-sequence 1 (1- (length words))))))

(defun concept--hyphen-suffix-statistics (entries)
  "Return (SUFFIX . COUNT) for the most frequent suffix in ENTRIES."
  (let* ((candidates
          (seq-mapcat #'concept--entry-hyphen-suffixes entries))
         (groups (seq-group-by #'identity candidates)))
    (mapcar (lambda (group)
              (cons (car group) (1- (length group))))
            groups)))

(defun concept--goto-end-of-concept ()
  (when (concept-on-concept-line)
    (end-of-line)
    (skip-chars-backward " ")))

(defun concept--goto-beginning-of-concept ()
  (when (concept-on-concept-line)
    (beginning-of-line)
    (skip-chars-forward "| ")))

(defun concept--suffix-to-insert (entry suffix)
  "Return the part of SUFFIX not already at the end of ENTRY.
SUFFIX has no leading hyphen."
  (let* ((entry-parts (split-string entry "-" t))
         (suffix-parts (split-string suffix "-" t))
         (overlap (min (length entry-parts) (length suffix-parts))))
    ;; Reduce OVERLAP until ENTRY's ending parts match SUFFIX's starting parts.
    (while (and (> overlap 0)
                (not (equal (last entry-parts overlap)
                            (seq-take suffix-parts overlap))))
      (setq overlap (1- overlap)))
    (string-join (nthcdr overlap suffix-parts) "-")))

(defun concept-make-shared-suffix-by-vote ()
  "Use majority vote to find and append a suffix to a data concept."
  (interactive)
  (when (and (concept-in-relationship-block)
             (concept-on-data-concept-line))
    (concept-goto-previous-relationship-boundary)
    (end-of-line)
    (when-let* ((data       (concept-get-child-concepts))
                (statistics (concept--hyphen-suffix-statistics data)))
      (let ((suffix (car (seq-first (seq-sort-by #'cdr #'> statistics)))))
        (concept-goto-first-data-concept-in-relationship-group)
        (while (concept-on-data-concept-line)
          (end-of-line)
          (let ((data-concept (concept-current-concept)))
            (unless (string-suffix-p suffix data-concept)
              (concept--goto-end-of-concept)
              (insert "-" (concept--suffix-to-insert data-concept suffix)))
            (forward-line))))
      (forward-line -1)
      (concept--goto-end-of-concept))))

(defun concept--complete-string-prefix (focus text)
  "Prepend FOCUS's words before its shared ending with TEXT.

Also allow overlap where the end of FOCUS meets the start of TEXT.
Leave TEXT unchanged when neither kind of overlap exists."
  (let* ((focus-words (split-string focus "-" t))
         (text-words  (split-string text  "-" t))
         (n           (min (length focus-words) (length text-words)))
         (shared      0))
    ;; Find the longest shared ending of FOCUS and TEXT.
    (while (> n 0)
      (if (equal (last focus-words n)
                 (last text-words n))
          (setq shared n
                n 0)
        (setq n (1- n))))
    (let* ((leading (seq-take focus-words
                              (- (length focus-words) shared)))
           (m (min (length leading) (length text-words)))
           (duplicate 0))
      ;; Find overlap where LEADING meets the start of TEXT.
      (while (> m 0)
        (if (equal (last leading m)
                   (seq-take text-words m))
            (setq duplicate m
                  m 0)
          (setq m (1- m))))
      (if (and (= shared 0)
               (= duplicate 0))
          text
        (setq leading (seq-take leading
                                (- (length leading) duplicate)))
        (if (null leading)
            text
          (concat (string-remove-suffix "-" (string-join leading "-"))
                  "-"
                  (string-remove-prefix "-" text)))))))

(defun concept-make-shared-prefix-with-focus (arg)
  "Prepend a shared prefix if there is some overlap between data and focus concepts."
  (interactive "P")
  (when (and (concept-in-relationship-block)
             (concept-on-data-concept-line))
    (let ((focus (concept-current-focus)))
      (if arg
          (progn
            (concept-goto-first-data-concept-in-relationship-group)
            (while (concept-on-data-concept-line)
              (concept-make-shared-prefix-with-focus nil)
              (forward-line))
            (forward-line -1)
            (end-of-line))
        (let ((data (concept-current-concept)))
          (when (not (string-blank-p data))
            (concept-kill-concept-or-resource-data)
            (insert (concept--complete-string-prefix focus data))))))))

(defun concept--entry-hyphen-prefixes (entry)
  "Return prefixes ending at each hyphen-separated word boundary."
  (let ((words (split-string entry "-" t)))
    (seq-map
     (lambda (n)
       (string-join (seq-take words n) "-"))
     (number-sequence 1 (1- (length words))))))

(defun concept--hyphen-prefix-statistics (entries)
  "Return (PREFIX . COUNT) for the most frequent prefix in ENTRIES."
  (let* ((candidates
          (seq-mapcat #'concept--entry-hyphen-prefixes entries))
         (groups (seq-group-by #'identity candidates)))
    (mapcar (lambda (group)
              (cons (car group) (1- (length group))))
            groups)))

(defun concept--prefix-to-insert (entry prefix)
  "Return the part of PREFIX not already at the beginning of ENTRY.
PREFIX has no trailing hyphen."
  (let* ((entry-parts (split-string entry "-" t))
         (prefix-parts (split-string prefix "-" t))
         (overlap (min (length entry-parts) (length prefix-parts))))
    ;; Reduce OVERLAP until PREFIX's ending parts match ENTRY's starting parts.
    (while (and (> overlap 0)
                (not (equal (last prefix-parts overlap)
                            (seq-take entry-parts overlap))))
      (setq overlap (1- overlap)))
    (string-join (seq-take prefix-parts
                           (- (length prefix-parts) overlap))
                 "-")))

(defun concept-make-shared-prefix-by-vote ()
  "Use majority vote to find and append a suffix to a data concept."
  (interactive)
  (when (and (concept-in-relationship-block)
             (concept-on-data-concept-line))
    (concept-goto-previous-relationship-boundary)
    (end-of-line)
    (when-let* ((data       (concept-get-child-concepts))
                (statistics (concept--hyphen-prefix-statistics data)))
      (let ((prefix (car (seq-first (seq-sort-by #'cdr #'> statistics)))))
        (concept-goto-first-data-concept-in-relationship-group)
        (while (concept-on-data-concept-line)
          (end-of-line)
          (let ((data-concept (concept-current-concept)))
            (unless (string-prefix-p prefix data-concept)
              (concept--goto-beginning-of-concept)
              (insert (concept--prefix-to-insert data-concept prefix) "-"))
            (forward-line))))
      (forward-line -1)
      (concept--goto-beginning-of-concept))))

(defun concept-make-shared-with-focus-dwim (arg)
  "Make data concepts look more like the current focus concept.

When on the left side of concept symbol, it makes sure the prefixes are
aligned with the focus concept, and when on the right side of the
concept symbol, it makes sure the suffixes are aligned with the focus
concept. However, when a natural integer prefix argument is given, it
uses majority vote to decide on the prefix/suffix."
  (interactive "P")
  (when (and (concept-on-data-concept-line)
             (looking-at "[^| \t]"))
    (let ((beg (if (eq (char-before) ?\s)
                   (point)
                 (save-excursion
                   (concept-backward nil)
                   (point))))
          (end (if (eq (char-after) ?\s)
                   (point)
                 (save-excursion
                   (concept-forward nil)
                   (point)))))
      (let ((should-vote (and arg (natnump arg))))
        (if (< (- (point) beg)
               (- end     (point)))
            (if should-vote
                (concept-make-shared-prefix-by-vote)
              (concept-make-shared-prefix-with-focus arg)
              (concept-backward nil))
          (if should-vote
              (concept-make-shared-suffix-by-vote)
            (concept-make-shared-suffix-with-focus arg)))))))

(defface concept-suffix-preview-face
  '((t :inherit highlight))
  "Face for the pending affix replacement shown while retitling.")

(defun concept--include-entries ()
  "Return (NAME START END) for each concept in every `:include' group of the block.
Works from anywhere inside the block, including relationship lines."
  (let ((bound (cdr (concept-find-relationship-block-extent t)))
        entries)
    (save-excursion
      (concept-goto-current-focus)
      (while (and (< (point) bound)
                  (re-search-forward "^[ ]*| +:include" bound t))
        (forward-line 1)
        (while (and (< (point) bound)
                    (not (eobp))
                    (looking-at-p "^[ \t]*|")
                    (not (concept-on-relationship-line)))
          (let* ((name (concept-current-concept))
                 (end  (save-excursion (concept--goto-end-of-concept) (point))))
            (push (list name (- end (length name)) end) entries))
          (forward-line 1))))
    (nreverse entries)))

(defun concept--include-shared-suffix (entries)
  "Majority-vote shared suffix (no leading hyphen) for ENTRIES.
The focus concept votes with its hyphen tails, or with its whole name when
it has no hyphen.  Ties break toward the longer suffix."
  (let* ((focus (save-excursion (concept-goto-current-focus)
                                (concept-current-concept)))
         (votes (append (or (concept--entry-hyphen-suffixes focus)
                            (list focus))
                        (seq-mapcat #'concept--entry-hyphen-suffixes
                                    (mapcar #'car entries)))))
    (when votes
      (let ((stats (mapcar (lambda (g) (cons (car g) (length g)))
                           (seq-group-by #'identity votes))))
        (caar (seq-sort (lambda (a b)
                          (or (> (cdr a) (cdr b))
                              (and (= (cdr a) (cdr b))
                                   (> (length (car a)) (length (car b))))))
                        stats))))))

(defun concept--include-sites (entries suffix)
  "Return (START END HYPHEN-P) spans to replace with SUFFIX across the block.
The focus line contributes a bare match when its name ends in SUFFIX; every
`:include' data line contributes only when it ends in `-SUFFIX'."
  (let ((tail (concat "-" suffix))
        sites)
    (save-excursion
      (concept-goto-current-focus)
      (let ((name (concept-current-concept))
            (end  (point)))
        (when (string-suffix-p suffix name)
          (push (list (- end (length suffix)) end nil) sites))))
    (dolist (entry entries)
      (when (string-suffix-p tail (nth 0 entry))
        (push (list (- (nth 2 entry) (length tail)) (nth 2 entry) t) sites)))
    sites))

(defun concept--suffix-preview-string (hyphen-p text)
  "Return the previewed replacement of HYPHEN-P with TEXT."
  (propertize (if hyphen-p (concat "-" text) text)
              'face 'concept-suffix-preview-face))

(defun concept--suffix-preview-overlay (site text)
  "Create a replacing preview overlay at SITE (START END HYPHEN-P) for TEXT."
  (let ((ov (make-overlay (nth 0 site) (nth 1 site))))
    (overlay-put ov 'concept-hyphen (nth 2 site))
    (overlay-put ov 'display (concept--suffix-preview-string (nth 2 site) text))
    ov))

(defun concept--suffix-preview-update (overlays text)
  "Redisplay OVERLAYS to show TEXT in place of the original suffix."
  (dolist (ov overlays)
    (overlay-put ov 'display
                 (concept--suffix-preview-string
                  (overlay-get ov 'concept-hyphen) text))))

(defun concept--include-suffix-commit (sites new)
  "Replace the suffix spans in SITES with NEW, from the end of the block back."
  (let ((repls (mapcar (lambda (site)
                         (list (copy-marker (nth 0 site))
                               (copy-marker (nth 1 site))
                               (if (nth 2 site) (concat "-" new) new)))
                       sites)))
    (unwind-protect
        (dolist (r (sort repls (lambda (a b)
                                 (> (marker-position (nth 0 a))
                                    (marker-position (nth 0 b))))))
          (let ((start (nth 0 r))
                (end   (nth 1 r))
                (text  (nth 2 r)))
            (goto-char start)
            (delete-region start end)
            (goto-char start)          ; re-anchor: do not trust point after delete
            (insert text)))
      (dolist (r repls)
        (set-marker (nth 0 r) nil)
        (set-marker (nth 1 r) nil)))))

(defun concept--describe-affix (orientation)
  "Echo the coverage values at which the ORIENTATION affix winner changes."
  (let* ((entries (concept--include-entries))
         (kind    (if (eq orientation 'prefix) "Prefix" "Suffix")))
    (unless entries
      (user-error "No `:include' relationship group in this block"))
    (let ((transitions (concept--affix-transitions
                        (concept--affix-candidates entries orientation))))
      (unless transitions
        (user-error "No shared %s candidates found" (downcase kind)))
      (message "%s transitions at %s."
               kind
               (concept--join-english
                (mapcar (lambda (tr)
                          (format "%s (%s)"
                                  (concept--format-coverage (car tr))
                                  (cdr tr)))
                        transitions))))))

(defun concept-describe-shared-prefix ()
  "Echo the coverage values at which the shared prefix winner changes.
Bind `concept-preferred-affix-coverage' to a listed value to select that
particular prefix."
  (interactive)
  (unless (concept-in-relationship-block)
    (user-error "Not in a relationship block"))
  (concept--describe-affix 'prefix))

(defun concept-describe-shared-suffix ()
  "Echo the coverage values at which the shared suffix winner changes.
Bind `concept-preferred-affix-coverage' to a listed value to select that
particular suffix."
  (interactive)
  (unless (concept-in-relationship-block)
    (user-error "Not in a relationship block"))
  (concept--describe-affix 'suffix))

(defun concept-replace-shared-suffix ()
  "Replace the shared hyphen suffix throughout the current relationship block.
The suffix is the longest candidate supported by at least
`concept-preferred-affix-coverage' of the top candidate's names; lines not
ending in it are skipped.  Type a new suffix to preview the replacement in
place, then RET to accept or C-g to abort."
  (interactive)
  (unless (concept-in-relationship-block)
    (user-error "Not in a relationship block"))
  (concept--retitle 'suffix))

(defun concept--vote-on (votes)
  "Return the winning string among VOTES, or nil when VOTES is empty.
Ties break toward the longer candidate."
  (when votes
    (let ((stats (mapcar (lambda (g) (cons (car g) (length g)))
                         (seq-group-by #'identity votes))))
      (caar (seq-sort (lambda (a b)
                        (or (> (cdr a) (cdr b))
                            (and (= (cdr a) (cdr b))
                                 (> (length (car a)) (length (car b))))))
                      stats)))))

(defun concept--include-shared-prefix (entries)
  "Majority-vote shared prefix (no trailing hyphen) for ENTRIES.
The focus concept votes with its hyphen prefixes, or with its whole name when
it is unhyphenated."
  (let ((focus (concept--focus-name)))
    (concept--vote-on
     (append (or (concept--entry-hyphen-prefixes focus)
                 (list focus))
             (seq-mapcat #'concept--entry-hyphen-prefixes
                         (mapcar #'car entries))))))

(defun concept--include-prefix-sites (entries prefix)
  "Return (START END HYPHEN-P) prefix spans for PREFIX across the block.
The focus line contributes a bare match when its name starts with PREFIX; every
`:include' data line contributes only when it starts with `PREFIX-'."
  (let ((head (concat prefix "-"))
        sites)
    (save-excursion
      (concept-goto-current-focus)
      (let* ((name  (concept-current-concept))
             (end   (point))
             (start (- end (length name))))
        (when (string-prefix-p prefix name)
          (push (list start (+ start (length prefix)) nil) sites))))
    (dolist (entry entries)
      (when (string-prefix-p head (nth 0 entry))
        (push (list (nth 1 entry) (+ (nth 1 entry) (length head)) t) sites)))
    sites))

(defun concept--prefix-preview-string (hyphen-p text)
  "Return TEXT previewed as a replacement for HYPHEN-P.
Data lines keep their trailing hyphen, mirroring the suffix's leading hyphen."
  (propertize (if hyphen-p (concat text "-") text)
              'face 'concept-suffix-preview-face))

(defun concept--prefix-preview-overlay (site text)
  "Create a replacing preview overlay at SITE (START END HYPHEN-P) for TEXT."
  (let ((ov (make-overlay (nth 0 site) (nth 1 site))))
    (overlay-put ov 'concept-hyphen (nth 2 site))
    (overlay-put ov 'display (concept--prefix-preview-string (nth 2 site) text))
    ov))

(defun concept--prefix-preview-update (overlays text)
  "Redisplay OVERLAYS to show TEXT in place of the original prefix."
  (dolist (ov overlays)
    (overlay-put ov 'display
                 (concept--prefix-preview-string
                  (overlay-get ov 'concept-hyphen) text))))

(defun concept--include-prefix-commit (sites new)
  "Replace the prefix spans in SITES with NEW, from the end of the block back."
  (let ((repls (mapcar (lambda (site)
                         (list (copy-marker (nth 0 site))
                               (copy-marker (nth 1 site))
                               (if (nth 2 site) (concat new "-") new)))
                       sites)))
    (unwind-protect
        (dolist (r (sort repls (lambda (a b)
                                 (> (marker-position (nth 0 a))
                                    (marker-position (nth 0 b))))))
          (let ((start (nth 0 r))
                (end   (nth 1 r))
                (text  (nth 2 r)))
            (goto-char start)
            (delete-region start end)
            (goto-char start)
            (insert text)))
      (dolist (r repls)
        (set-marker (nth 0 r) nil)
        (set-marker (nth 1 r) nil)))))

(defcustom concept-preferred-affix-coverage 1.0
  "Fraction of the top affix count a candidate must reach to be eligible.

Applies to both `concept-replace-shared-prefix' and
`concept-replace-shared-suffix'.  Count how many concept names in the
`:include' groups carry each candidate affix, take the maximum count M,
and keep only candidates whose count is at least
ceiling(COVERAGE * M).  Among the survivors the longest affix wins, with
ties broken by higher count.

1.0 demands that every supporting name agree (longest common affix);
smaller values admit progressively rarer, longer affixes.  Use
`concept-describe-shared-affix' to list the coverage values at which the
winner changes."
  :type 'number
  :group 'concept)

(defun concept--include-shared-affix (entries orientation)
  "Coverage-filtered shared affix for ENTRIES in ORIENTATION."
  (concept--pick-by-coverage (concept--affix-candidates entries orientation)
                             concept-preferred-affix-coverage))

(defun concept--include-suffix-sites (entries suffix)
  "Return (START END HYPHEN-P) suffix spans for SUFFIX across the block.
The focus line contributes a bare match when its name ends in SUFFIX; every
`:include' data line contributes only when it ends in `-SUFFIX'."
  (let ((tail (concat "-" suffix))
        sites)
    (save-excursion
      (concept-goto-current-focus)
      (let ((name (concept-current-concept))
            (end  (point)))
        (when (string-suffix-p suffix name)
          (push (list (- end (length suffix)) end nil) sites))))
    (dolist (entry entries)
      (when (string-suffix-p tail (nth 0 entry))
        (push (list (- (nth 2 entry) (length tail)) (nth 2 entry) t) sites)))
    sites))

(defun concept--affix-sites (entries affix orientation)
  "Return (START END HYPHEN-P) spans for AFFIX in ORIENTATION across the block."
  (if (eq orientation 'prefix)
      (concept--include-prefix-sites entries affix)
    (concept--include-suffix-sites entries affix)))

(defun concept--preview-string (hyphen-p text orientation)
  "Return TEXT previewed as a replacement for HYPHEN-P in ORIENTATION.
A HYPHEN-P site keeps its joining hyphen: leading for suffixes, trailing
for prefixes."
  (propertize (if (eq orientation 'prefix)
                  (if hyphen-p (concat text "-") text)
                (if hyphen-p (concat "-" text) text))
              'face 'concept-suffix-preview-face))

(defun concept--make-preview-overlay (site text orientation)
  "Create a replacing preview overlay at SITE (START END HYPHEN-P).
Show TEXT in ORIENTATION."
  (let ((ov (make-overlay (nth 0 site) (nth 1 site))))
    (overlay-put ov 'concept-hyphen (nth 2 site))
    (overlay-put ov 'display (concept--preview-string (nth 2 site) text orientation))
    ov))

(defun concept--update-preview-overlays (overlays text orientation)
  "Redisplay OVERLAYS to show TEXT in ORIENTATION."
  (dolist (ov overlays)
    (overlay-put ov 'display
                 (concept--preview-string (overlay-get ov 'concept-hyphen)
                                          text orientation))))

(defun concept--affix-wrap (new orientation)
  "Return NEW with its joining hyphen for ORIENTATION."
  (if (eq orientation 'prefix) (concat new "-") (concat "-" new)))

(defun concept--commit-sites (sites new orientation)
  "Replace the spans in SITES with NEW in ORIENTATION, from the end back.
Sites whose HYPHEN-P flag is set receive NEW with its joining hyphen."
  (let ((repls (mapcar (lambda (site)
                         (list (copy-marker (nth 0 site))
                               (copy-marker (nth 1 site))
                               (if (nth 2 site)
                                   (concept--affix-wrap new orientation)
                                 new)))
                       sites)))
    (unwind-protect
        (dolist (r (sort repls (lambda (a b)
                                 (> (marker-position (nth 0 a))
                                    (marker-position (nth 1 a))))))
          (let ((start (nth 0 r))
                (end   (nth 1 r))
                (text  (nth 2 r)))
            (goto-char start)
            (delete-region start end)
            (goto-char start)
            (insert text)))
      (dolist (r repls)
        (set-marker (nth 0 r) nil)
        (set-marker (nth 1 r) nil)))))

(defun concept--retitle (orientation)
  "Read a new ORIENTATION affix, preview it, then commit it."
  (let* ((entries (concept--include-entries))
         (old     (and entries (concept--include-shared-affix entries orientation)))
         (sites   (and old (concept--affix-sites entries old orientation)))
         (new     nil))
    (unless entries
      (user-error "No `:include' relationship group in this block"))
    (unless old
      (user-error "No shared %s found across the `:include' groups" orientation))
    (when (< (length sites) 2)
      (user-error "No shared %s spans more than one concept" orientation))
    (unless sites
      (user-error "No line carries the shared %s" orientation))
    (let ((overlays (mapcar (lambda (s)
                              (concept--make-preview-overlay s old orientation))
                            sites)))
      (unwind-protect
          (setq new (minibuffer-with-setup-hook
                        (lambda ()
                          (add-hook 'post-command-hook
                                    (lambda ()
                                      (concept--update-preview-overlays
                                       overlays (minibuffer-contents) orientation))
                                    nil t))
                      (read-from-minibuffer (format "New %s: " orientation) old)))
        ;; Also runs on `C-g': the buffer is untouched during preview, so
        ;; dropping the overlays restores the original text exactly.
        (mapc #'delete-overlay overlays)))
    (when (and new (not (string-empty-p new)) (not (string= new old)))
      (concept--commit-sites sites new orientation))))

(defun concept--focus-name ()
  "Return the focus concept's name."
  (save-excursion
    (concept-goto-current-focus)
    (concept-current-concept)))

(defun concept-replace-shared-prefix ()
  "Replace the shared hyphen prefix throughout the current relationship block.
The prefix is the longest candidate supported by at least
`concept-preferred-affix-coverage' of the top candidate's names; lines not
starting with it are skipped.  Type a new prefix to preview the replacement in
place, then RET to accept or C-g to abort."
  (interactive)
  (unless (concept-in-relationship-block)
    (user-error "Not in a relationship block"))
  (concept--retitle 'prefix))

(defun concept--pattern-sites (pattern buffer)
  "Return (START END) spans of literal PATTERN in BUFFER's relationship block.
An empty PATTERN yields no sites."
  (unless (string-empty-p pattern)
    (with-current-buffer buffer
      (let ((block (concept-find-relationship-block-extent t)))
        (save-excursion
          (goto-char (car block))
          (let (sites)
            (while (search-forward pattern (cdr block) t)
              (push (list (match-beginning 0) (match-end 0)) sites))
            (nreverse sites)))))))

(defun concept--preview-face-text (text)
  "Return TEXT propertized with the shared preview face."
  (propertize text 'face 'concept-suffix-preview-face))

(defun concept--make-span-overlay (site text buffer)
  "Overlay SITE (START END) in BUFFER, displaying TEXT in the preview face."
  (let ((ov (make-overlay (nth 0 site) (nth 1 site) buffer)))
    (overlay-put ov 'display (concept--preview-face-text text))
    ov))

(defun concept--clear-overlays (overlays)
  "Delete every overlay in OVERLAYS."
  (mapc #'delete-overlay overlays))

(defun concept-replace-shared-substring ()
  "Replace a substring throughout the current relationship block.
Prompts for a pattern, highlighting every match in the block as you
type, then prompts for a replacement previewed live over those matches.
RET commits the replacement at every match; C-g aborts with the buffer
left unchanged."
  (interactive)
  (unless (derived-mode-p 'concept-mode)
    (user-error "This only works inside of concept map buffers!"))
  (unless (concept-in-relationship-block)
    (user-error "Not in a relationship block"))
  (let* ((buffer   (current-buffer))
         (sites    nil)
         (overlays nil)
         (pattern nil)
         (replacement nil))
    (unwind-protect
        (progn
          ;; Phase 1: pattern, all matches highlighted live.
          (setq pattern
                (minibuffer-with-setup-hook
                    (lambda ()
                      (add-hook 'post-command-hook
                                (lambda ()
                                  (let ((text (minibuffer-contents)))
                                    (concept--clear-overlays overlays)
                                    (setq sites    (concept--pattern-sites text buffer)
                                          overlays (mapcar (lambda (s)
                                                             (concept--make-span-overlay
                                                              s text buffer))
                                                           sites))))
                                nil t))
                  (read-from-minibuffer "Replace substring: ")))
          (setq sites (concept--pattern-sites pattern buffer))
          (unless sites
            (user-error "No matches for %S in this block" pattern))
          (concept--clear-overlays overlays)
          (setq overlays (mapcar (lambda (s)
                                   (concept--make-span-overlay s pattern buffer))
                                 sites))
          ;; Phase 2: replacement, previewed over the same matches.
          (setq replacement
                (minibuffer-with-setup-hook
                    (lambda ()
                      (add-hook 'post-command-hook
                                (lambda ()
                                  (let ((text (minibuffer-contents)))
                                    (dolist (ov overlays)
                                      (overlay-put ov 'display
                                                   (concept--preview-face-text text)))))
                                nil t))
                  (read-from-minibuffer "Replacement: ")))
          (when (and replacement (not (string= replacement pattern)))
            (concept--commit-sites sites replacement 'suffix)))
      (concept--clear-overlays overlays))))

(defvar concept-minibuffer-history-picker-history nil)

(defvar concept-minibuffer-history-sources
  '(("Default minibuffer" . minibuffer-history)
    ("Regexp search"      . regexp-search-ring)
    ("Query replace"      . query-replace-history)
    ("Idea search"        . search-concept-blocks-history)
    ("Resource search"    . search-resource-blocks-history)
    ("Focus edit"         . concept-focus-editing-history)
    ("Concept edit"       . concept-concept-editing-history)
    ("Relationship edit"  . concept-relationship-editing-history)
    ("Resource edit"      . concept-resource-editing-history)
    ("Attribute edit"     . concept-attribute-editing-history)
    ("Exposition edit"    . concept-editing-exposition-history))
  "Minibuffer history sources for easy yanking into concept buffers.")

(defun concept-minibuffer-history-table ()
  (let* ((groups
          (mapcar
           (lambda (source)
             (cons (car source)
                   (when (and (boundp (cdr source))
                              (listp (symbol-value (cdr source))))
                     (seq-filter #'stringp (symbol-value (cdr source))))))
           concept-minibuffer-history-sources))
         (owners (make-hash-table :test #'equal))
         candidates)
    ;; Remember the first group containing each candidate.
    (dolist (group groups)
      (dolist (candidate (cdr group))
        (unless (gethash candidate owners)
          (puthash candidate (car group) owners)
          (push candidate candidates))))
    (setq candidates (nreverse candidates))
    (lambda (string predicate action)
      (if (eq action 'metadata)
          `(metadata
            (group-function
             . ,(lambda (candidate transform)
                  (if transform
                      candidate
                    (gethash candidate owners)))))
        (complete-with-action action candidates string predicate)))))

(defun concept-copy-minibuffer-history-entry ()
  (interactive)
  (let ((entry
         (completing-read
          "Copy history entry: "
          (concept-minibuffer-history-table)
          nil t nil 'concept-minibuffer-history-picker-history)))
    (kill-new entry)
    (insert entry)))

(defun concept-do-nothing ()
  (interactive)
  (message "Nothing was done because the common behavior of this keybinding is a bad idea in concept maps.")
  nil)

(define-key concept-mode-map (kbd "C-x #")         #'concept-do-nothing)
(define-key concept-mode-map (kbd "C-x C-u")       #'concept-do-nothing)
(define-key concept-mode-map (kbd "C-M-o")         #'concept-fork-dwim)
(define-key concept-mode-map (kbd "M-j")           #'concept-add-new-data)
(define-key concept-mode-map (kbd "M-k")           #'concept-add-data)
(define-key concept-mode-map (kbd "C-o")           #'concept-add-dwim)
(define-key concept-mode-map (kbd "M-o")           #'concept-repeat-dwim)
(define-key concept-mode-map (kbd "C-M-e")         #'concept-insert-map-element)
(define-key concept-mode-map (kbd "C-c M-i e")     #'concept-insert-map-element)
(define-key concept-mode-map (kbd "C-c M-i d")     #'concept-insert-new-data-concept)
(define-key concept-mode-map (kbd "C-c M-i c")     #'concept-insert-new-data-concept)
(define-key concept-mode-map (kbd "C-c M-i f")     #'concept-insert-new-focus-concept)
(define-key concept-mode-map (kbd "C-c M-i a")     #'concept-insert-new-attribute-group)
(define-key concept-mode-map (kbd "C-c M-i g")     #'concept-insert-new-relationship-group)
(define-key concept-mode-map (kbd "C-c M-i r")     #'concept-insert-new-resource-block)
(define-key concept-mode-map (kbd "C-c M-i t")     #'concept-enter-new-tempel-template)
(define-key concept-mode-map (kbd "C-c M-i i")     #'concept-invert-block-relationships)
(define-key concept-mode-map (kbd "C-c M-i s")     #'concept-replace-shared-suffix)
(define-key concept-mode-map (kbd "C-c M-i M-s")   #'concept-replace-shared-affix)
(define-key concept-mode-map (kbd "C-c M-i p")     #'concept-replace-shared-prefix)
(define-key concept-mode-map (kbd "C-c M-i %")     #'concept-replace-shared-substring)
(define-key concept-mode-map (kbd "M-RET")         #'concept-add-new-data)
(define-key concept-mode-map (kbd "<tab>")         #'concept-change-dwim)
(define-key concept-mode-map (kbd "C-M-i")         #'concept-change-dwim)
(define-key concept-mode-map (kbd "C-<tab>")       #'concept-add-concept-as-new)
(define-key concept-mode-map (kbd "M-<tab>")       #'concept-change-dwim)
(define-key concept-mode-map (kbd "C-M-<tab>")     #'concept-change-concept-at-point-dwim)
(define-key concept-mode-map (kbd "M-r")           #'concept-cycle-context)
(define-key concept-mode-map (kbd "C-M-:")         #'concept-repeat-current-block)
(define-key concept-mode-map (kbd "C-M-y")         #'concept-copy-minibuffer-history-entry)
(define-key concept-mode-map (kbd "M-.")           #'concept-insert-focus-as-new)
(define-key concept-mode-map (kbd "C-M-.")         #'concept-insert-concept-dwim)
(define-key concept-mode-map (kbd "C-.")           #'concept-insert-last-concept-as-new)
(define-key concept-mode-map (kbd "M-i")           #'concept-insert-dwim)
(define-key concept-mode-map (kbd "C-i")           #'concept-insert-after-dwim)
(define-key concept-mode-map (kbd "M-h")           #'concept-insert-have-dwim)
(define-key concept-mode-map (kbd "M-]")           #'concept-slurp-next-dwim)
(define-key concept-mode-map (kbd "M-[")           #'concept-barf-next-dwim)
(define-key concept-mode-map (kbd "C-M-<down>")    #'concept-goto-next-thing)
(define-key concept-mode-map (kbd "C-M-<up>")      #'concept-goto-last-thing)
(define-key concept-mode-map (kbd "C-M-f")         #'concept-forward)
(define-key concept-mode-map (kbd "C-M-b")         #'concept-backward)
(define-key concept-mode-map (kbd "C-<down>")      #'concept-go-one-group-down)
(define-key concept-mode-map (kbd "C-<up>")        #'concept-go-one-group-up)
(define-key concept-mode-map (kbd "M-<down>")      #'concept-exchange-down-dwim)
(define-key concept-mode-map (kbd "M-<up>")        #'concept-exchange-up-dwim)
(define-key concept-mode-map (kbd "C-c k")         #'concept-kill-dwim)
(define-key concept-mode-map (kbd "C-c C-k")       #'concept-kill-data-dwim)
(define-key concept-mode-map (kbd "C-c M-w")       #'concept-copy-data-dwim)
(define-key concept-mode-map (kbd "C-c f")         #'concept-follow-dwim)
(define-key concept-mode-map [double-mouse-1]      #'concept-double-click-context-command)
(define-key concept-mode-map (kbd "C-c g ~")       #'concept-next-double-heading)
(define-key concept-mode-map (kbd "C-c y r")       #'concept-consult-yank-from-resources)
(define-key concept-mode-map (kbd "C-c y c")       #'concept-consult-yank-from-categories)
(define-key concept-mode-map (kbd "C-c y i")       #'concept-consult-yank-from-ideas)
(define-key concept-mode-map (kbd "C-c y b")       #'concept-consult-yank-from-ideas)
(define-key concept-mode-map (kbd "C-c y g")       #'concept-consult-yank-from-categories)
(define-key concept-mode-map (kbd "C-c y p")       #'concept-paste-matches-dwim)
(define-key concept-mode-map (kbd "C-c C-t")       #'concept-transpose-temporary-data)
(define-key concept-mode-map (kbd "C-c C-f")       #'concept-goto-next-focus)
(define-key concept-mode-map (kbd "C-c M-f")       #'concept-goto-previous-focus)
(define-key concept-mode-map (kbd "C-c y m")       #'concept-copy-minibuffer-history-entry)
(define-key concept-mode-map (kbd "C-c s c")       #'concept-consult-search-concept-blocks)
(define-key concept-mode-map (kbd "C-c s r")       #'concept-consult-search-resource-blocks)
(define-key concept-mode-map (kbd "C-c s x")       #'concept-consult-search-resource-blocks)
(define-key concept-mode-map (kbd "C-c [")         #'concept-insert-unicode-quote-brackets)
(define-key concept-mode-map (kbd "C-c M-i '")     #'concept-insert-unicode-quote-brackets)
(define-key concept-mode-map (kbd "C-c M-p o")     #'consult-outline)
(define-key concept-mode-map (kbd "C-c M-p i")     #'imenu)
(define-key concept-mode-map (kbd "C-c M-p C-i")   #'consult-imenu)
(define-key concept-mode-map (kbd "C-c C-n")       #'concept-goto-next-dwim)
(define-key concept-mode-map (kbd "C-c C-M-n")     #'concept-goto-next-boundary-dwim)
(define-key concept-mode-map (kbd "C-c C-M-p")     #'concept-goto-previous-boundary-dwim)
(define-key concept-mode-map (kbd "C-c C-p")       #'concept-goto-previous-dwim)
(define-key concept-mode-map (kbd "C-c C-e")       #'concept-inflate-combinatorial-relationship-block)
(define-key concept-mode-map (kbd "C-c g v")       #'concept-view-combinatorial-groups)
(define-key concept-mode-map (kbd "C-c g e")       #'concept-edit-combinatorial-groups)
(define-key concept-mode-map (kbd "C-c M-l")       #'concept-set-last-behaviors)
(define-key concept-mode-map (kbd "C-c C-= g")     #'concept-set-last-relationship-size-behavior)
(define-key concept-mode-map (kbd "C-c C-= a")     #'concept-set-last-attribute-count-behavior)
(define-key concept-mode-map (kbd "C-c C-= r")     #'concept-set-last-resource-count-behavior)
(define-key concept-mode-map (kbd "C-c C-= c")     #'concept-set-last-size-comparison-behavior)
(define-key concept-mode-map (kbd "C-c M-p f")     #'concept-cleanup-map)
(define-key concept-mode-map (kbd "C-c M-p p")     #'concept-map-check-parse)
(define-key concept-mode-map (kbd "C-c M-p /")     #'concept-map-show-root-concepts)
(define-key concept-mode-map (kbd "C-c M-p r")     #'concept-map-show-root-concepts)
(define-key concept-mode-map (kbd "C-c M-p x")     #'concept-map-export-to-table)
(define-key concept-mode-map (kbd "C-c M-p d")     #'concept-map-diff-snapshot-and-source)
(define-key concept-mode-map (kbd "C-c M-p e")     #'concept-recent-edits)
(define-key concept-mode-map (kbd "C-c M-p b")     #'concept-goto-block-from-largest-to-smallest)
(define-key concept-mode-map (kbd "C-c e")         #'concept-edit-dwim)
(define-key concept-mode-map (kbd "M-;")           #'concept-split-dwim)
(define-key concept-mode-map (kbd "C-c M-;")       #'concept-swap-data-with-focus)
(define-key concept-mode-map (kbd "C-;")           #'concept-data-split-dwim)
(define-key concept-mode-map (kbd "C-M-;")         #'concept-isolate-dwim)
(define-key concept-mode-map (kbd "C-c s a")       #'concept-alphabetic-sort-dwim)
(define-key concept-mode-map (kbd "C-c s z")       #'concept-reverse-order-dwim)
(define-key concept-mode-map (kbd "C-c s M-r")     #'concept-randomize-dwim)
(define-key concept-mode-map (kbd "C-c s C-o")     #'concept-canonical-sort-dwim)
(define-key concept-mode-map (kbd "C-c M-n d")     #'concept-map-find-network-cycle)
(define-key concept-mode-map (kbd "C-c M-n p")     #'concept-map-find-network-path)
(define-key concept-mode-map (kbd "C-c M-n M-h")   #'concept-map-find-network-hypernym)
(define-key concept-mode-map (kbd "C-c M-n C-h")   #'concept-map-find-network-hyponym)
(define-key concept-mode-map (kbd "C-c M-n u")     #'concept-map-make-full-network-update)
(define-key concept-mode-map (kbd "C-c M-n C-u")   #'concept-map-make-partial-network-update)
(define-key concept-mode-map (kbd "C-c M-n M-u")   #'concept-map-toggle-automatic-network-updates)
(define-key concept-mode-map (kbd "C-c M-n C-M-u") #'concept-map-network-update-mode)
(define-key concept-mode-map (kbd "C-c C-M-u")     #'concept-map-network-update-mode)
(define-key concept-mode-map (kbd "C-c M-a")       #'concept-end-of-previous-subtree)
(define-key concept-mode-map (kbd "C-c M-b")       #'concept-end-of-subtree)
(define-key concept-mode-map (kbd "C-c M-\\")      #'concept-bar-display-mode)
(define-key concept-mode-map (kbd "C-c C-M-f")     #'concept-show-followable-mode)
(define-key concept-mode-map (kbd "C-c M-t")       #'concept-enter-new-tempel-template)
(define-key concept-mode-map (kbd "C-M-h")         #'concept-insert-have-after-dwim)
(define-key concept-mode-map (kbd "C-c m b")       #'concept-mark-block)
(define-key concept-mode-map (kbd "C-c m n")       #'concept-noncontiguous-mark-mode)
(define-key concept-mode-map (kbd "C-c m x")       #'concept-noncontiguous-mark-xor-mode)
(define-key concept-mode-map (kbd "C-c m i")       #'concept-mark-idea)
(define-key concept-mode-map (kbd "C-c m g")       #'concept-mark-group)
(define-key concept-mode-map (kbd "C-c m d")       #'concept-mark-data-dwim)
(define-key concept-mode-map (kbd "C-c M-b")       #'concept-mark-block)
(define-key concept-mode-map (kbd "C-c C-M-b")     #'concept-mark-idea)
(define-key concept-mode-map (kbd "C-c M-g")       #'concept-mark-group)
(define-key concept-mode-map (kbd "C-c .")         #'concept-insert-at-point-dwim)
(define-key concept-mode-map (kbd "C-,")           #'concept-make-shared-with-focus-dwim)
(define-key concept-mode-map (kbd "C-c SPC")       #'concept-noncontiguous-mark-mode)
(define-key concept-mode-map (kbd "C-c M-SPC")     #'concept-noncontiguous-mark-xor-mode)
(define-key concept-mode-map (kbd "M-SPC")         #'concept-cycle-spacing-intelligently)

(provide 'concept)
;;; concept.el ends here
