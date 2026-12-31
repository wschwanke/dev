;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!
(setq doom-font (font-spec :family "SauceCodePro Nerd Font Mono" :size 18))

(setq doom-gruvbox-dark-variant "hard"
      catppuccin-flavor 'mocha)

(defun +load-shared-doom-theme ()
  (let ((file (expand-file-name "~/.config/theme/current.json")))
    (or (when (file-readable-p file)
          (condition-case nil
              (let* ((json (json-parse-string
                            (with-temp-buffer
                              (insert-file-contents file)
                              (buffer-string))
                            :object-type 'alist))
                     (name (alist-get 'doomTheme json)))
                (when (and (stringp name) (not (string-empty-p name)))
                  (intern name)))
            (error nil)))
        'everforest-dark-medium)))

(setq doom-theme (+load-shared-doom-theme))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'visual)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/.org/")

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; Doom renamed `doom-docs-org-mode' to `doom-docs-mode' (core 2.2.2,
;; 2026-08-02) but its .dir-locals.el files still request the old name.
;; Remove this once upstream fixes it.
(defalias 'doom-docs-org-mode #'doom-docs-mode)

;; Enable Supermaven
;; (use-package! supermaven
;;   :hook (prog-mode . supermaven-mode))

;; Disable the exit confirmation message
(setq confirm-kill-emacs nil)

;; Center the cursor line after half-page scrolls and search jumps
(after! evil
  (defadvice! +evil-recenter-after-scroll-a (&rest _)
    "Center the cursor line after C-d/C-u and n/N, like Neovim."
    :after '(evil-scroll-down evil-scroll-up evil-search-next evil-search-previous)
    (evil-scroll-line-to-center nil)))

;; Gleam
(use-package! gleam-ts-mode
  :mode (rx ".gleam" eos))

(after! gleam-ts-mode
  (unless (treesit-language-available-p 'gleam)
    (gleam-ts-install-grammar)))

(after! eglot
  (set-eglot-client! 'gleam-ts-mode '("gleam" "lsp")))

(add-hook 'gleam-ts-mode-local-vars-hook #'lsp! 'append)

(after! treesit
  (setf (alist-get 'qmljs treesit-language-source-alist)
        '("https://github.com/yuja/tree-sitter-qmljs")))

(defun +qmlls-shim-dir ()
  (let ((shim (expand-file-name "~/.local/state/qmlls-shim"))
        (target (expand-file-name "~/.config/quickshell")))
    (when (file-directory-p target)
      (make-directory shim t)
      (make-symbolic-link target (expand-file-name "qs" shim) t))
    shim))

(use-package! qml-ts-mode
  :mode "\\.qml\\'"
  :config
  ;; -E: respect QML2_IMPORT_PATH / QML_IMPORT_PATH from the environment
  ;; -I: extra import paths
  (set-eglot-client! 'qml-ts-mode
                     `("/usr/lib/qt6/bin/qmlls" "-E"
                       "-I" "/usr/lib/qt6/qml"
                       "-I" ,(+qmlls-shim-dir)))
  (add-hook 'qml-ts-mode-hook #'eglot-ensure))

;; Clipboard
;; Kill ring and system clipboard are fully separate, nvim-style.
(setq select-enable-clipboard nil
      select-enable-primary   nil)

;; `select-enable-clipboard' is not enough: xclip.el gates on its own
;; variable and setq's these globally, and they are not terminal-local.
(setq interprogram-cut-function   nil
      interprogram-paste-function nil)
(remove-hook 'tty-setup-hook #'doom-init-clipboard-in-tty-emacs-h)

;; Vim's v_p clobbers the unnamed register. Set to nil if you'd rather it didn't.
(setq evil-kill-on-visual-paste t)

;;; Clipboard I/O that works in both GUI and TTY frames.
(defun +clipboard-set (text)
  (if (display-graphic-p)
      (gui-set-selection 'CLIPBOARD text)
    (when (executable-find "wl-copy")
      (let ((proc (start-process "wl-copy" nil "wl-copy" "--type" "text/plain")))
        (process-send-string proc text)
        (process-send-eof proc)))))

(defun +clipboard-get ()
  (if (display-graphic-p)
      (gui-get-selection 'CLIPBOARD)
    (when (executable-find "wl-paste")
      (with-output-to-string
        (with-current-buffer standard-output
          (call-process "wl-paste" nil t nil "--no-newline"))))))

(defun +clipboard--block-text (beg end)
  (let (lines)
    (evil-apply-on-block
     (lambda (b e) (push (filter-buffer-substring b e) lines))
     beg end nil)
    (string-join (nreverse lines) "\n")))

(evil-define-operator +yank-to-clipboard (beg end type)
  "Yank the motion's text to the system clipboard."
  :move-point nil
  :repeat nil
  (interactive "<R>")
  (let ((text (if (eq type 'block)
                  (+clipboard--block-text beg end)
                (filter-buffer-substring beg end))))
    (when (and (eq type 'line)
               (not (string-suffix-p "\n" text)))
      (setq text (concat text "\n")))
    (+clipboard-set text)))

(evil-define-command +paste-from-clipboard (count)
  "Paste from the system clipboard; replaces the selection in visual state."
  (interactive "<c>")
  (let ((text (+clipboard-get)))
    (unless (or (null text) (string-empty-p text))
      (cond
       ((or (minibufferp)
            (and (bound-and-true-p evil-local-mode)
                 (memq evil-state '(insert emacs replace))))
        (dotimes (_ (or count 1))
          (insert-for-yank text)))
       (t
        (let ((register-alist (cons (cons ?\x01 text) register-alist)))
          (if (and (bound-and-true-p evil-local-mode)
                   (evil-visual-state-p))
              (evil-visual-paste count ?\x01)
            (evil-paste-after count ?\x01))))))))

(map! :leader :desc "Yank to clipboard" "y" #'+yank-to-clipboard)

(map! :nv "C-S-v" #'+paste-from-clipboard
      :i  "C-S-v" #'+paste-from-clipboard
      :g  "C-S-v" #'+paste-from-clipboard)

;; Odin has no mode-local TAB binding, so Doom's smart-tab falls back to
;; evil-jump-item; make TAB indent the line instead.
(map! :after odin-mode
      :map odin-mode-map
      :m [tab] #'indent-for-tab-command)
(map! :after odin-ts-mode
      :map odin-ts-mode-map
      :m [tab] #'indent-for-tab-command)

;; Odin's convention (core library, odinfmt) is tab indentation. Doom defaults
;; indent-tabs-mode to nil and then highlights every tab as "incorrect", so
;; opt Odin buffers into tabs. Must run in the mode hook so it precedes
;; Doom's after-change-major-mode-hook whitespace check.
(add-hook! '(odin-mode-hook odin-ts-mode-hook)
  (defun +odin-use-tabs-h ()
    (setq-local indent-tabs-mode t
                tab-width 4)))

;; Block Cursor
(setq evil-normal-state-cursor   'box
      evil-insert-state-cursor   'box
      evil-visual-state-cursor   'box
      evil-replace-state-cursor  'box
      evil-operator-state-cursor 'box
      evil-emacs-state-cursor    'box
      evil-motion-state-cursor   'box)

;; JSONC
(add-to-list 'auto-mode-alist '("\\.jsonc\\'" . jsonc-mode))
(add-to-list 'auto-mode-alist '("/tsconfig\\(\\..+\\)?\\.json\\'" . jsonc-mode))
(add-to-list 'auto-mode-alist '("/\\.vscode/[^/]+\\.json\\'" . jsonc-mode))
(add-to-list 'auto-mode-alist '("/devcontainer\\.json\\'" . jsonc-mode))

(after! apheleia
  (setf (alist-get 'jsonc-mode apheleia-mode-alist) 'denofmt-jsonc))

(after! json-mode
  (set-electric! 'jsonc-mode :chars '(?\n ?: ?{ ?}))
  (add-hook 'jsonc-mode-local-vars-hook #'lsp! 'append))

;; Zoom
(setq doom-font-increment 1)

;; Odin: odin-ts-mode lumps operators, brackets and delimiters into
;; `font-lock-punctuation-face' and paints the package name as a constant.
;; Re-tag them the way nvim-treesitter's Odin query does, so the Everforest
;; theme can color operators orange, brackets fg, delimiters grey and the
;; package name yellow italic (@module).
(add-hook! 'odin-ts-mode-hook
  (defun +odin-everforest-faces-h ()
    (setq-local treesit-font-lock-settings
                (append treesit-font-lock-settings
                        (treesit-font-lock-rules
                         :language 'odin :override t :feature 'punctuation
                         `([,@odin-ts-mode--operators "::" "->"] @font-lock-operator-face
                           ["{" "}" "(" ")" "[" "]"] @font-lock-bracket-face
                           ["." "," ":" ";"] @font-lock-delimiter-face)
                         :language 'odin :override t :feature 'namespace
                         '((package_declaration (identifier) @font-lock-type-face)
                           (import_declaration alias: (identifier) @font-lock-type-face)))))
    (treesit-font-lock-recompute-features)))

;; Diagnostics inline at the end of the line, like nvim's virtual_text,
;; instead of flymake-popon's popup box under the cursor.
(after! flymake
  (setq flymake-inline-diagnostics 'eol)
  ;; Doom pins a flymake snapshot in which `flymake--handle-report' skips
  ;; refreshing the eol overlays whenever `flymake-timer' is set. The idle
  ;; timer calls `flymake-start' *before* clearing that variable, and eglot
  ;; reports synchronously inside it, so the refresh is skipped on exactly
  ;; the report that removes old diagnostics. Their underline overlays are
  ;; deleted, but the eol text keeps showing the stale message. Refresh
  ;; after every report once all backends have reported.
  (defadvice! +flymake-refresh-eol-overlays-a (&rest _)
    :after #'flymake--handle-report
    (when (and flymake-inline-diagnostics
               (not (cl-set-difference (flymake-running-backends)
                                       (flymake-reporting-backends))))
      (flymake--update-all-eol-overlays))))
(remove-hook 'flymake-mode-hook #'flymake-popon-mode)

;; Symbol-under-cursor highlight (eglot documentHighlight) and hover docs ride
;; eldoc's idle timer; the default 0.5s makes the highlight feel sluggish.
(setq eldoc-idle-delay 0.1)

;; Doom only builds the `SPC c l' LSP submenu for lsp-mode; with eglot the
;; key is free, so create it here. Eglot turns inlay hints on in every
;; managed buffer; `SPC c l h' toggles them per buffer.
(map! :leader
      (:prefix ("c l" . "lsp")
       :desc "Toggle inlay hints" "h" #'eglot-inlay-hints-mode))

;; Doom's +pretty swaps org-modern's checked box for "□x" (and org-modern
;; ships "□–" for partial), both composed into one cell. A TTY can't overlay
;; glyphs: Emacs counts one column, the terminal prints two, and the rest of
;; the line drifts. Use real single-cell glyphs that SauceCodePro NFM has:
;; the ☐/☑ ballot-box pair, and nf-fa-minus_square_o (U+F147) for partial.
(after! org-modern
  (setf (alist-get ?\s org-modern-checkbox) "☐"
        (alist-get ?X org-modern-checkbox) "☑"
        (alist-get ?- org-modern-checkbox) ""))
