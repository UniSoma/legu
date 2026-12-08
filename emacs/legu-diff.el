;;; legu-diff.el --- What changed since you read it  -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Jonas Rodrigues
;; SPDX-License-Identifier: GPL-3.0-or-later

;;; Commentary:

;; When legu says a region you read has changed, the next thing you want is
;; the diff.  The sidecar records the commit the region was read at, so
;; `git diff <commit> -- <path>' is exactly the right question.
;;
;; Stock `diff-mode' in a bottom side window, with the window configuration
;; restored on `q' so you never lose your place.  This package owns two keys
;; and a header line, and no renderer of its own: a diff UI is a non-goal.

;;; Code:

(require 'diff-mode)
(require 'legu)

(defvar-local legu-diff--saved-configuration nil)
(defvar-local legu-diff--source nil
  "Plist naming the source buffer, path and region this diff came from.
`:stale' holds the file's stale ranges as they were painted when it opened.")
(defvar-local legu-diff--heading nil
  "The header line's description of the record, before the hunk count.")

(defvar-keymap legu-diff-mode-map
  :parent diff-mode-map
  "r" #'legu-diff-remark
  "R" #'legu-diff-remark-all
  "e" #'legu-diff-ediff
  "q" #'legu-diff-quit
  ;; evil-collection binds `q' to `quit-window' in a minor mode map, which
  ;; outranks any major mode's -- and quitting without restoring the window
  ;; configuration is exactly what this buffer must not do.  A remap catches
  ;; it whoever bound it.
  "<remap> <quit-window>" #'legu-diff-quit)

(define-derived-mode legu-diff-mode diff-mode "legu-diff"
  "What changed in a region since it was read.

\\{legu-diff-mode-map}"
  (setq buffer-read-only t))

(defun legu-diff--record-at-point ()
  "The stale record covering point, with its stored provenance."
  (let* ((line (legu--line-number))
         ;; A stale region is shown where it is now, which is rarely where it
         ;; was recorded; the nearest record is the one being asked about.
         (record (legu-region-record-nearest legu--root legu--relpath line)))
    (unless record
      (user-error "legu: %s has no reviewed region" (or legu--relpath "this file")))
    record))

;;;###autoload
(defun legu-diff-stale (&optional ediff)
  "Show what changed in the region at point since it was read.
With a prefix argument EDIFF, run `ediff' against that commit instead."
  (interactive "P")
  (unless legu--root (user-error "legu: not in a legu repository"))
  (let* ((line (legu--line-number))
         (record (legu-diff--record-at-point))
         (commit (alist-get 'commit record))
         ;; Where the region is NOW, not where it was recorded: re-marking the
         ;; stored coordinates of a region that has since moved would record
         ;; lines nobody has read.
         (here (or (legu--ranges-member (plist-get legu--painted :stale) line)
                   (legu--ranges-member (plist-get legu--painted :reviewed) line)))
         (start (if here (car here) (alist-get 'start record)))
         (end (if here (cdr here) (alist-get 'end record)))
         (path legu--relpath)
         (root legu--root)
         (source (current-buffer))
         ;; Kept from now, not read back later: a mark's optimistic patch
         ;; retires the stale lines it answered, and the hunks still on
         ;; screen are the ones it has not answered yet.
         (stale (plist-get legu--painted :stale))
         ;; Only the CLI may say "stale"; without a trusted snapshot the
         ;; honest label is that we do not currently know.
         (state (cond
                 ((legu--ranges-member (plist-get legu--painted :stale) line) "stale")
                 ((legu--ranges-member (plist-get legu--painted :reviewed) line) "reviewed")
                 (t "unverified"))))
    (when (or (null commit) (equal commit "-"))
      (user-error "legu: that region was recorded outside git; there is no diff"))
    (if ediff
        (legu-diff--ediff root path commit)
      (let* ((configuration (current-window-configuration))
             (buffer (get-buffer-create (format "*legu-diff: %s*" path)))
             (default-directory root)
             (output (with-output-to-string
                       (with-current-buffer standard-output
                         (call-process "git" nil t nil
                                       "--no-pager" "diff" commit "--" path)))))
        (with-current-buffer buffer
          (let ((inhibit-read-only t))
            (erase-buffer)
            (insert (if (string-empty-p output)
                        "no textual diff — the file may have been renamed or rewritten\n"
                      output)))
          (legu-diff-mode)
          (setq legu-diff--saved-configuration configuration
                legu-diff--source (list :buffer source :path path
                                        :start start :end end :commit commit
                                        :stale stale))
          (legu-diff--drop-hunks-without-stale)
          (setq legu-diff--heading
                (format " %s  %s   reviewed %s by %s at %s"
                        (propertize state 'face
                                    (pcase state
                                      ("stale" 'legu-stale)
                                      ("reviewed" 'legu-reviewed)
                                      (_ 'legu-unverified)))
                        path
                        (substring (or (alist-get 'timestamp record) "?") 0
                                   (min 10 (length (or (alist-get 'timestamp record) "?"))))
                        (or (alist-get 'reviewer record) "?")
                        (substring commit 0 (min 8 (length commit)))))
          (legu-diff--update-header)
          (goto-char (point-min))
          (legu-diff--goto-region start end))
        (display-buffer buffer '(display-buffer-in-side-window
                                 (side . bottom) (window-height . 0.4)))
        (select-window (get-buffer-window buffer))))))

(defun legu-diff--goto-region (start end)
  "Move point to the first hunk touching lines START..END."
  (goto-char (point-min))
  (let ((found nil))
    (while (and (not found)
                (re-search-forward "^@@ -[0-9]+\\(?:,[0-9]+\\)? \\+\\([0-9]+\\)\\(?:,\\([0-9]+\\)\\)? @@"
                                   nil t))
      (let* ((from (string-to-number (match-string 1)))
             (len (if (match-string 2) (string-to-number (match-string 2)) 1))
             (to (+ from len)))
        (when (and (<= from end) (>= to start))
          (setq found t)
          (goto-char (line-beginning-position)))))
    (unless found (goto-char (point-min)))))

(defun legu-diff--ediff (root path commit)
  "Ediff PATH under ROOT against COMMIT."
  (require 'ediff)
  (let ((default-directory root))
    (ediff-revision (expand-file-name path root) nil)
    (message "legu: compare against %s" (substring commit 0 (min 8 (length commit))))))

;;;; One hunk at a time

(defconst legu-diff--hunk-header
  "^@@ -[0-9]+\\(?:,[0-9]+\\)? \\+\\([0-9]+\\)\\(?:,\\([0-9]+\\)\\)? @@"
  "A hunk header; group 1 and 2 are the new side's start and length.")

(defun legu-diff--hunks ()
  "Every hunk in this buffer, as (BEG END FROM TO), in buffer order.
BEG and END bound its text; FROM..TO are the lines it shows of the file
as it is now.  A hunk that shows none, a deletion with no context, is
given the line on each side of it, where a deletion's seam lands."
  (save-excursion
    (goto-char (point-min))
    (let ((hunks nil))
      (while (re-search-forward legu-diff--hunk-header nil t)
        (let* ((beg (line-beginning-position))
               (from (string-to-number (match-string 1)))
               (len (if (match-string 2) (string-to-number (match-string 2)) 1))
               (end (progn (forward-line 1)
                           (if (re-search-forward "^\\(?:@@ \\|diff \\)" nil t)
                               (goto-char (line-beginning-position))
                             (point-max)))))
          (push (if (= len 0)
                    (list beg end (max 1 from) (1+ from))
                  (list beg end from (+ from len -1)))
                hunks)))
      (nreverse hunks))))

(defun legu-diff--targets (hunk)
  "The stale lines HUNK shows, as (START . END) ranges, or nil.
Only lines legu itself called stale: a mark names what the CLI said
changed, never a guess from the diff (ADR-0011)."
  (pcase-let ((`(,_ ,_ ,from ,to) hunk))
    (delq nil (mapcar (lambda (r)
                        (when (and (<= (car r) to) (>= (cdr r) from))
                          (cons (max from (car r)) (min to (cdr r)))))
                      (plist-get legu-diff--source :stale)))))

(defun legu-diff--per-hunk-p ()
  "Whether any hunk here shows a stale line, so marks go hunk by hunk.
When none does -- the region is reviewed, or not yet verified -- `r'
re-marks the region the diff was opened on, as it always has."
  (seq-some #'legu-diff--targets (legu-diff--hunks)))

(defun legu-diff--drop-hunks-without-stale ()
  "Delete the hunks that show no stale line, when some hunk does.
The diff is of the whole file against one commit, so it also shows
changes to lines nobody had read, which there is nothing to re-mark."
  (when (legu-diff--per-hunk-p)
    (let ((inhibit-read-only t))
      (dolist (hunk (reverse (legu-diff--hunks)))
        (unless (legu-diff--targets hunk)
          (delete-region (nth 0 hunk) (nth 1 hunk)))))))

(defun legu-diff--update-header ()
  "Redraw the header line: the record, the hunks left and the keys."
  (let ((left (seq-count #'legu-diff--targets (legu-diff--hunks))))
    (setq header-line-format
          (list legu-diff--heading
                (if (> left 0)
                    (format "   %d stale hunk%s" left (if (= left 1) "" "s"))
                  "")
                (propertize (concat "   "
                                    (legu--key-hints '(legu-diff-remark "re-mark")
                                                     '(legu-diff-remark-all "all")
                                                     '(legu-diff-ediff "ediff")
                                                     '(legu-diff-quit "quit")))
                            'face 'legu-list-count)))))

(defun legu-diff--hunk-at-point ()
  "The hunk point is in, or the first one when point is above them all."
  (let ((hunks (legu-diff--hunks)))
    (or (seq-find (lambda (h) (and (<= (nth 0 h) (point)) (< (point) (nth 1 h))))
                  hunks)
        (and hunks (< (point) (nth 0 (car hunks))) (car hunks)))))

(defun legu-diff--mark (ranges)
  "Mark each of RANGES reviewed in the source buffer."
  (let ((buffer (plist-get legu-diff--source :buffer)))
    (unless (buffer-live-p buffer) (user-error "legu: the source buffer is gone"))
    (with-current-buffer buffer
      (dolist (r ranges)
        (goto-char (legu--line-position (car r)))
        (legu-mark (cons (car r) (min (cdr r) (legu--buffer-lines))))))))

(defun legu-diff--mark-region ()
  "Re-mark the region the diff was opened on, and close it."
  (legu-diff--mark (list (cons (plist-get legu-diff--source :start)
                               (plist-get legu-diff--source :end))))
  (legu-diff-quit))

(defun legu-diff-remark ()
  "Re-mark the stale lines of the hunk at point, and drop the hunk.
The diff closes, putting the windows back, once no stale hunk is left.
When no hunk shows a stale line, re-mark the region the diff was opened
on and close."
  (interactive)
  (if (not (legu-diff--per-hunk-p))
      (legu-diff--mark-region)
    (let* ((hunk (legu-diff--hunk-at-point))
           (targets (and hunk (legu-diff--targets hunk))))
      (unless targets (user-error "legu: no stale line in this hunk"))
      (legu-diff--mark targets)
      (let ((inhibit-read-only t))
        (delete-region (nth 0 hunk) (nth 1 hunk)))
      (if (not (legu-diff--per-hunk-p))
          (legu-diff-quit)
        (legu-diff--update-header)
        ;; Onto the hunk that took this one's place, or the last one.
        (let ((next (or (legu-diff--hunk-at-point)
                        (car (last (legu-diff--hunks))))))
          (goto-char (nth 0 next)))))))

(defun legu-diff-remark-all ()
  "Re-mark the stale lines of every hunk here, and close the diff.
When no hunk shows a stale line, re-mark the region the diff was opened
on, as \\[legu-diff-remark] does."
  (interactive)
  (if (not (legu-diff--per-hunk-p))
      (legu-diff--mark-region)
    (legu-diff--mark (mapcan #'legu-diff--targets (legu-diff--hunks)))
    (legu-diff-quit)))

(defun legu-diff-ediff ()
  "Ediff this file against the commit it was read at."
  (interactive)
  (let ((source legu-diff--source))
    (legu-diff--ediff (with-current-buffer (plist-get source :buffer) legu--root)
                      (plist-get source :path)
                      (plist-get source :commit))))

(defun legu-diff-quit ()
  "Close the diff and put the windows back."
  (interactive)
  (let ((configuration legu-diff--saved-configuration))
    (quit-window t)
    (when configuration (set-window-configuration configuration))))

(provide 'legu-diff)
;;; legu-diff.el ends here
