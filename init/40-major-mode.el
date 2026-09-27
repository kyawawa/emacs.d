;;; 40-major-mode.el --- Configuration for major mode  -*- lexical-binding: t; -*-

(use-package vrml-mode
  :mode "\\.wrl\\'")

(use-package yaml-mode
  :ensure t
  :mode ("\\.rosinstall\\'"
         "\\.cnoid\\'" ;; Choreonoid project file
         "\\.body\\'"  ;; Choreonoid body file
         ))

(use-package cmake-mode
  :ensure t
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
