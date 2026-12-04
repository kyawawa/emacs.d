;;; 40-major-mode.el --- Configuration for major mode  -*- lexical-binding: t; -*-

;; rust
;; $ git clone https://github.com/rust-analyzer/rust-analyzer.git
;; $ cd rust-analyzer
;; $ cargo xtask install --server # will install rust-analyzer into $HOME/.cargo/bin

(use-package rustic
  :ensure t
  :config
  (setq rustic-format-on-save nil)
  :custom
  (rustic-cargo-use-last-stored-arguments t)
  ;; (rustic-lsp-server 'rls)
  ;; (rustic-lsp-client 'eglot)
  :mode "\\.rs\\'"
  ;; :bind (:map rustic-mode-map
  ;;             ("C-c C-c l" . flycheck-list-errors)
  ;;             ("C-c C-c a" . lsp-execute-code-action)
  ;;             ("C-c C-c r" . lsp-rename)
  ;;             ("C-c C-c q" . lsp-workspace-restart)
  ;;             ("C-c C-c Q" . lsp-workspace-shutdown)
  ;;             ("C-c C-c s" . lsp-rust-analyzer-status)
  ;;             ("C-c C-c e" . lsp-rust-analyzer-expand-macro)
  ;;             ("C-c C-c d" . dap-hydra)
  ;;             ("C-c C-c h" . lsp-ui-doc-glance)
  ;;             ("C-c C-r r" . rustic-cargo-run)
  ;;             ("C-c s" . (lambda() (interactive)
  ;;                          (print "Execute current file by rust-script" t)
  ;;                          (print
  ;;                           (shell-command-to-string
  ;;                            (mapconcat #'shell-quote-argument
  ;;                                       (list "rust-script" (buffer-file-name))
  ;;                                       " "))
  ;;                           t)))
  ;;             )
  )

;; C#
;; (use-package csharp-mode)

(use-package vrml-mode
  :mode "\\.wrl\\'")

(use-package yaml-mode
  :ensure t
  :mode ("\\.rosinstall\\'"
         "\\.cnoid\\'" ;; Choreonoid project file
         "\\.body\\'"  ;; Choreonoid body file
         ))

(use-package cmake-mode
  :ensure (:depth 1)
  :defer t)

(use-package euslisp-mode
  :mode "\\.l\\'")

;; Docker
(use-package dockerfile-mode
  :ensure t
  :defer t
  :mode "Dockerfile\\'")

;; /docker:container:/path/to/file
;; (use-package docker-tramp
;;   :custom
;;   (docker-tramp-use-names t))

(use-package docker-tramp-compat
  :after docker-tramp)

;; Qt
(use-package qml-mode
  :ensure t
  :defer t
  :mode "\\.qml\\'"
  :config
  ;; Change comment style from /* */ to //
  (with-eval-after-load 'qml-mode
    (defun my-qml-style()
      (setq comment-start "//")
      (setq comment-end "")
      )
    (add-hook 'qml-mode-hook 'my-qml-style))
  )

(use-package toml-mode
  :ensure t
  ;; (:type git :host github :repo "dryman/toml-mode.el")
  :defer t
  )

(add-to-list 'auto-mode-alist '("\\.qrc\\'" . nxml-mode))


;;; 40-major-mode.el ends here
