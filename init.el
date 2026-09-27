;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

;; (require 'profiler)
;; (profiler-start 'cpu)

(defun my-enable-advanced-config ()
  "Create symbolic links for advanced Emacs configuration files."
  (interactive)
  (let ((source-dir (expand-file-name "~/.emacs.d/advanced/"))
        (dest-dir   (expand-file-name "~/.emacs.d/init/")))
    (dolist (source
             (directory-files source-dir t "\\.el\\'"))
      (let ((dest (expand-file-name
                   (file-name-nondirectory source)
                   dest-dir)))
        (cond
         ;; Skip if the correct symbolic link already exists.
         ((equal (file-symlink-p dest) source)
          (message "Already linked: %s" dest))

         ;; Do not overwrite an existing regular file or another symlink.
         ((or (file-exists-p dest)
              (file-symlink-p dest))
          (message "Skipped because destination exists: %s" dest))

         ;; Create the symbolic link.
         (t
          (make-symbolic-link source dest)
          (message "Created: %s -> %s" dest source)))))))

;; Install elpaca
(defvar elpaca-installer-version 0.12)
(defvar elpaca-directory (expand-file-name "elpaca/" user-emacs-directory))
(defvar elpaca-builds-directory (expand-file-name "builds/" elpaca-directory))
(defvar elpaca-sources-directory (expand-file-name "sources/" elpaca-directory))
(defvar elpaca-order '(elpaca :repo "https://github.com/progfolio/elpaca.git"
                              :ref nil :depth 1 :inherit ignore
                              :files (:defaults "elpaca-test.el" (:exclude "extensions"))
                              :build (:not elpaca-activate)))
(let* ((repo  (expand-file-name "elpaca/" elpaca-sources-directory))
       (build (expand-file-name "elpaca/" elpaca-builds-directory))
       (order (cdr elpaca-order))
       (default-directory repo))
  (add-to-list 'load-path (if (file-exists-p build) build repo))
  (unless (file-exists-p repo)
    (make-directory repo t)
    (when (<= emacs-major-version 28) (require 'subr-x))
    (condition-case-unless-debug err
        (if-let* ((buffer (pop-to-buffer-same-window "*elpaca-bootstrap*"))
                  ((zerop (apply #'call-process `("git" nil ,buffer t "clone"
                                                  ,@(when-let* ((depth (plist-get order :depth)))
                                                      (list (format "--depth=%d" depth) "--no-single-branch"))
                                                  ,(plist-get order :repo) ,repo))))
                  ((zerop (call-process "git" nil buffer t "checkout"
                                        (or (plist-get order :ref) "--"))))
                  (emacs (concat invocation-directory invocation-name))
                  ((zerop (call-process emacs nil buffer nil "-Q" "-L" "." "--batch"
                                        "--eval" "(byte-recompile-directory \".\" 0 'force)")))
                  ((require 'elpaca))
                  ((elpaca-generate-autoloads "elpaca" repo)))
            (progn (message "%s" (buffer-string)) (kill-buffer buffer))
          (error "%s" (with-current-buffer buffer (buffer-string))))
      ((error) (warn "%s" err) (delete-directory repo 'recursive))))
  (unless (require 'elpaca-autoloads nil t)
    (require 'elpaca)
    (elpaca-generate-autoloads "elpaca" repo)
    (let ((load-source-file-function nil)) (load "./elpaca-autoloads"))))
(add-hook 'after-init-hook #'elpaca-process-queues)
(elpaca `(,@elpaca-order))

;; Install use-package support
(elpaca elpaca-use-package
        ;; Enable use-package :ensure support for Elpaca.
        (elpaca-use-package-mode))
;; Ensure use-package integration is active before compiling/loading
;; configuration files through init-loader.
(elpaca-wait)
;; elpaca

(add-to-list 'load-path (locate-user-emacs-file "site-lisp"))

;; (eval-when-compile
;;   (message "Byte compile site-lisp")
;;   (byte-recompile-directory (locate-user-emacs-file "site-lisp") 0)
;;   )

;; Byte compile when opening emacs if init.el is newer than init.elc
;; (add-hook 'after-init-hook
;;           #'(lambda ()
;;              (let* ((el (expand-file-name "init.el" user-emacs-directory))
;;                     (elc (concat el "c")))
;;                (when (file-newer-than-file-p el elc)
;;                  (byte-compile-file el)))))

(require 'bind-key)

;; Do not pop warnings for third-party files without lexical-binding cookies.
(add-to-list 'warning-suppress-types
             '(files missing-lexbind-cookie))

(use-package init-loader
  :ensure (:wait t)
  :custom
  (init-loader-byte-compile t)
  (init-loader-show-log-after-init 'error-only)
  :config
  (init-loader-load (expand-file-name "init" user-emacs-directory))
  )

(add-hook 'emacs-startup-hook
          #'(lambda ()
              "Recover GC values after startup."
              (setq gc-cons-threshold 16777216))) ;; 16MB

;; Change color theme
(add-hook 'tty-setup-hook #'(lambda () (set-terminal-parameter nil 'background-mode 'dark)))

;; Auto reload when file is changed
(global-auto-revert-mode 1)
;; Show line and column number
(line-number-mode t)
(column-number-mode t)
;; Ask whether to insert newline at final line
(setq require-final-newline 0)

;; Set buffer that can not be killed.
(with-current-buffer "*scratch*"
  (emacs-lock-mode 'kill))
(with-current-buffer "*Messages*"
  (emacs-lock-mode 'kill))

;;; Windows settings
(when (member "Cascadia Code" (font-family-list))
  (add-to-list 'default-frame-alist '(font . "Cascadia Code 14")))

(set-default-coding-systems 'utf-8-unix)
(set-keyboard-coding-system 'utf-8)
(prefer-coding-system 'utf-8)
;;; End Windows settings

;; Share clipboard
(use-package xclip
  :ensure t
  :if (eq system-type 'gnu/linux)
  :config
  (when (executable-find "xclip")
    (xclip-mode 1)))

;; Don't distinguish upper/lower cases when search
(setq case-fold-search t)
;; Don't distinguish upper/lower cases when incremental search
(setq isearch-case-fold-search t)
;; Don't distinguish upper/lower cases when complete buffer name
(setq read-buffer-completion-ignore-case t)
;; Don't distinguish upper/lower cases when complete file name
(setq read-file-name-completion-ignore-case t)

;;; Setting of indent
(setq-default tab-width 4)
;; Prohibit using use hard tab.
(setq-default indent-tabs-mode nil)
;; Auto indent
(electric-indent-mode t)

;; don't make backup file such as (*.~)
(setq make-backup-files nil)

;; ignore start message
(setq inhibit-startup-message t)

;; Turn off alarms completely
(setq ring-bell-function 'ignore)

;;; Delete endline whitespace with saving files
(defvar delete-trailing-whitespece-before-save nil)
(defun my-delete-trailing-whitespace ()
  (if delete-trailing-whitespece-before-save
      (delete-trailing-whitespace)))
(add-hook 'before-save-hook 'my-delete-trailing-whitespace)
;; Disable delete-trailing-whitespace at some modes below
(add-hook 'markdown-mode-hook
          #'(lambda ()
              (set (make-local-variable 'delete-trailing-whitespece-before-save) nil)))

;; Show paren
(show-paren-mode t)
(setq show-paren-delay 0)

;; Follow the symlink and visit the real file
(setq vc-follow-symlinks t)

;;; add color tab, zenkaku-space, hankaku-space
(defface my-tab-face '((t (:background "orange"))) nil)
(defface my-zenkaku-face '((t (:background "gray10"))) nil)
(defface my-hankaku-face '((t (:background "SteelBlue1" :underline t))) nil)
(defvar my-tab-face 'my-tab-face)
(defvar my-zenkaku-face 'my-zenkaku-face)
(defvar my-hankaku-face 'my-hankaku-face)

(defadvice font-lock-mode (before my-font-lock-mode ())
  (font-lock-add-keywords
   major-mode
   '(
     ("\t" 0 my-tab-face append)
     ("　" 0 my-zenkaku-face append)
     ;; ("[ \t]+$" 0 my-hankaku-face append)
     )))
(ad-enable-advice 'font-lock-mode 'before 'my-font-lock-mode)
(ad-activate 'font-lock-mode)

;;; Basic keybindings
(bind-key* "C-j" 'newline-and-indent (not (eq major-mode 'lisp-interaction-mode)))
(define-key key-translation-map (kbd "C-h") (kbd "<DEL>"))
(bind-key* "\M-g" 'goto-line)
(bind-key* "\C-xL" 'goto-line)
(bind-key* "\C-xR" 'revert-buffer)
(bind-key* "C-x k" (lambda () (interactive) (kill-buffer (buffer-name))))
(bind-key* "C-S-k" 'kill-whole-line)

;;; Rectangle mark
;; C-x Space ( M-x cua-set-rectangle-mark ) 矩形モード開始
;; キーバインド | 説明
;; | M-b          | 矩形をスペースで埋める
;; | M-f          | 矩形を入力された1文字で埋める
;; | M-i          | 矩形の各行の数値をインクリメントする
;; | M-k          | 矩形をキルする
;; | M-n          | 矩形の各行にインクリメントされた数値をフォーマットして挿入する
;; | M-r          | 矩形を置換する
;; | M-t          | 矩形を入力された文字列で埋める
;; | M-|          | 矩形を入力としてシェルコマンドを実行する。引数が指定されている場合はシェルコマンドの結果が矩形に埋まる
;; | M-/          | 矩形の正規表現にマッチする行をハイライト
(use-package cua-base
  :bind ("C-x SPC" . cua-set-rectangle-mark)
  :config
  (cua-mode t)
  (setq cua-enable-cua-keys nil))

;; Scroll line by line
(setq scroll-conservatively 1)
;;; Scroll up and down by M-n and M-p
(defun scroll-up-in-place (n)
  (interactive "p")
  (previous-line n)
  (scroll-down n))
(defun scroll-down-in-place (n)
  (interactive "p")
  (next-line n)
  (scroll-up n))
(bind-key "M-n" 'scroll-down-in-place)
(bind-key "M-p" 'scroll-up-in-place)

;; Completion using C-o
(bind-key* "\C-o" 'dabbrev-expand)

;;; M-qで括弧間を移動
(defun match-paren (arg)
  "Go to the matching parenthesis if on parenthesis."
  (interactive "p")
  (cond ((looking-at "\\s\(") (forward-list 1) (backward-char 1))
        ((looking-at "\\s\)") (forward-char 1) (backward-list 1))
        )
  )
(bind-key* "M-q" 'match-paren)

;;; For folding
;; http://d.hatena.ne.jp/yutoichinohe/20121119/1353321674
;; (dolist (mode-hook '(scheme-mode-hook
;;                      emacs-lisp-mode-hook
;;                      lisp-mode-hook
;;                      python-mode-hook
;;                      ruby-mode-hook))
;;   (add-hook mode-hook #'(lambda () (hs-minor-mode t))))
;; (bind-key "C-c ;" 'hs-toggle-hiding)
(use-package origami
  :ensure t
  :demand
  :config
  (define-prefix-command 'origami-mode-map)
  (define-key ctl-x-map (kbd "z") 'origami-mode-map)
  (global-origami-mode)
  :bind
  (:map origami-mode-map
        ("o" . origami-open-node)
        ("O" . origami-open-node-recursively)
        ("c" . origami-close-node)
        ("C" . origami-close-node-recursively)
        ("a" . origami-toggle-node)
        ("A" . origami-recursively-toggle-node)
        ("R" . origami-open-all-nodes)
        ("M" . origami-close-all-nodes)
        ("v" . origami-show-only-node)
        ("k" . origami-previous-fold)
        ("j" . origami-forward-fold)
        ("x" . origami-reset)))

;;; anzu
(use-package anzu
  :ensure t
  :config
  (global-anzu-mode +1)
  (set-face-attribute 'anzu-mode-line nil
                      :foreground "#0000ff" :background "orange" :weight 'bold)
  (bind-key* "M-r" 'anzu-query-replace (not (eq major-mode 'shell-mode)))
  :custom
  (anzu-mode-lighter "")
  (anzu-deactivate-region t)
  (anzu-search-threshold 1000)
  (anzu-replace-to-string-separator " => "))

;;; dtrt-indent
(use-package dtrt-indent
  :ensure t
  :config
  (dtrt-indent-global-mode t)
  :custom
  (dtrt-indent-min-quality 50.0))

;;; Keybindings
;; (use-package which-key
;;   :config
;;   (which-key-setup-side-window-right-bottom)
;;   (which-key-mode t))

;;; Git
(use-package git-modes
  :defer t
  :config
  (add-hook 'gitconfig-mode-hook #'(lambda () (setq indent-tabs-mode nil))))

;; (use-package git-gutter
;;   :init
;;   ;; If you enable global minor mode
;;   (global-git-gutter-mode t)
;;   ;; If you would like to use git-gutter.el and linum-mode
;;   ;; (git-gutter:linum-setup)
;;   ;; If you enable git-gutter-mode for some modes
;;   ;; (add-hook 'ruby-mode-hook 'git-gutter-mode)
;;   :config
;;   (set-face-background 'git-gutter:modified "purple") ;; background color
;;   (set-face-foreground 'git-gutter:added "green")
;;   (set-face-foreground 'git-gutter:deleted "red")
;;   (set-face-foreground 'git-gutter:separator "blue")
;;   :bind
;;   ;; ("C-x g" . git-gutter-mode)
;;   ("C-x v =" . git-gutter:popup-hunk)
;;   ("C-x p" . git-gutter:previous-hunk)
;;   ("C-x n" . git-gutter:next-hunk)
;;   ("C-x v r" . git-gutter:revert-hunk)
;;   ("C-x v s" . git-gutter:stage-hunk)
;;   ("C-x v SPC" . git-gutter:mark-hunk)
;;   :custom
;;   (git-gutter:modified-sign " ")
;;   (git-gutter:added-sign "+")
;;   (git-gutter:deleted-sign "-")
;;   (git-gutter:separator-sign "|")
;;   (git-gutter:always-show-separator t))

;; magit
(use-package magit
  :ensure t
  :config
  (defalias 'magit 'magit-status)
  :bind
  ("C-x g" . magit-status)
  ("C-c g" . magit-dispatch)
  ("C-c f" . magit-file-dispatch)
  )

(setenv "GIT_EDITOR" "emacsclient")
(add-hook 'shell-mode-hook 'with-editor-export-git-editor)

;;; rainbow-mode
(use-package rainbow-mode
  :ensure t
  :config
  (dolist (mode-hook '(css-mode-hook  web-mode-hook
                       html-mode-hook vrml-mode-hook
                       emacs-lisp-mode-hook qml-mode-hook
                       python-mode-hook))
    (add-hook mode-hook 'rainbow-mode)))

;;; Setting for minor modes

(dolist (mode-hook '(python-mode-hook))
  ;; (add-hook mode-hook #'(lambda () (electric-indent-local-mode -1)))) ;; for emacs 24.4 or above
  (add-hook mode-hook #'(lambda () (set (make-local-variable 'electric-indent-mode) nil))))

;; shell mode
;; (defvar shell-command-option "-c")
;; (use-package bash-completion
;;   :hook shell-mode
;;   :config
;;   (add-hook 'shell-dynamic-complete-functions
;;             'bash-completion-dynamic-complete))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(completions-first-difference ((t (:inherit bold :foreground "color-164"))))
 '(font-lock-warning-face ((t (:foreground "#ff3700"))))
 '(query-replace ((t (:inherit isearch :background "color-40")))))

;; (profiler-report)
;; (profiler-stop)

;;; init.el ends here
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(safe-local-variable-values '((no-compile . t))))
