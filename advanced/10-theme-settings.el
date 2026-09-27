;;; theme-settings.el --- Elisp theme settings

;; (add-hook 'tty-setup-hook '(lambda () (set-terminal-parameter nil 'background-mode 'dark)))

;; ;; Temporary fix for TERM=screen environment
;; (let ((frame-background-mode 'light)) (frame-set-background-mode nil))

;; (defun set-background-for-terminal (&optional frame)
;;   (or frame (setq frame (selected-frame)))
;;   "unsets the background color in terminal mode"
;;   (unless (display-graphic-p frame)
;;     (set-face-background 'default "unspecified-bg" frame)))
;; (add-hook 'after-make-frame-functions 'set-background-for-terminal)
;; (add-hook 'window-setup-hook 'set-background-for-terminal)

;; set transparency
;; (set-frame-parameter (selected-frame) 'alpha '(85 85))
;; (add-to-list 'default-frame-alist '(alpha 85 85))

;; Theme
(use-package cyberpunk-theme
  :ensure (:host github
           :repo "n3mo/cyberpunk-theme.el"
           :branch "master"
           :inherit nil)
  :no-require t
  :init
  (when-let* ((library (locate-library "cyberpunk-theme"))
              (theme-dir (file-name-directory library)))
    (add-to-list 'custom-theme-load-path theme-dir)
    (load-theme 'cyberpunk t))

  ;; Override theme settings.
  (set-background-color "#1e1e1e")
  (set-face-background 'vertical-border "#880000")
  (set-face-foreground
   'vertical-border
   (face-background 'vertical-border)))

;; (use-package cyberpunk-theme
;;   :ensure t
;;   ;; :demand t
;;   :no-require t
;;   :init
;;   (load-theme 'cyberpunk t)
;;   ;; :config
;;   ;; (message "Loading cyberpunk theme")
;;   ;; ;; Memo: Autumn theme
;;   ;; ;; (setq cyberpunk-pink "#ff9500")
;;   ;; ;; (setq cyberpunk-pink-1 "#ff0000")
;;   ;; (load-theme 'cyberpunk t)
;;   (set-background-color "#1e1e1e"))

(provide 'theme-settings)
