;;; plantuml-ai.el --- AI-powered PlantUML generation for Emacs -*- lexical-binding: t; -*-

;; Copyright (C) 2026

;; Author: OpenCode
;; Version: 1.0.0
;; Package-Requires: ((emacs "27.1"))
;; Keywords: tools, plantuml, ai
;; URL: https://github.com/opencode

;;; Commentary:

;; This package provides AI-powered PlantUML diagram generation
;; by analyzing org-roam document content.
;;
;; Usage:
;;   M-x plantuml-ai-generate-from-buffer - Analyze entire buffer
;;   M-x plantuml-ai-generate-from-region - Analyze selected region
;;
;; Keybindings (in Doom):
;;   SPC n p - Generate PlantUML from region or context

;;; Code:

(require 'org)
(require 'json)

(defgroup plantuml-ai nil
  "AI-powered PlantUML generation."
  :group 'tools
  :prefix "plantuml-ai-")

(defcustom plantuml-ai-api-url "http://localhost:9881/v1/chat/completions"
  "API endpoint for AI service."
  :type 'string
  :group 'plantuml-ai)

(defcustom plantuml-ai-api-key "kiro-claude-api-2026"
  "API key for AI service."
  :type 'string
  :group 'plantuml-ai)

(defcustom plantuml-ai-model "claude-sonnet-4.5"
  "AI model to use."
  :type 'string
  :group 'plantuml-ai)

(defcustom plantuml-ai-output-dir "~/org-roam/images/"
  "Directory to store generated PlantUML diagrams."
  :type 'string
  :group 'plantuml-ai)

(defun plantuml-ai--ensure-output-dir ()
  "Ensure the output directory exists."
  (unless (file-exists-p plantuml-ai-output-dir)
    (make-directory plantuml-ai-output-dir t)))

(defun plantuml-ai--call-api (content)
  "Call AI API to analyze CONTENT and generate PlantUML code."
  (message "正在调用AI API...")
  (let* ((url-request-method "POST")
         (url-request-extra-headers
          `(("Content-Type" . "application/json")
            ("Authorization" . ,(concat "Bearer " plantuml-ai-api-key))))
         (url-request-data
          (encode-coding-string
           (json-encode
            `(("model" . ,plantuml-ai-model)
              ("messages" . [((role . "user")
                              (content . ,(format "请分析以下文档内容，提取其中的核心思路、流程、关系或结构，然后生成相应的PlantUML代码。只返回PlantUML代码，不要有任何其他解释。根据内容类型选择合适的图表类型（时序图、类图、活动图、思维导图等）。\n\n文档内容：\n%s" content)))])))
           'utf-8))
         (buffer (url-retrieve-synchronously plantuml-ai-api-url nil nil 30)))
    (unless buffer
      (error "无法连接到AI API"))
    (with-current-buffer buffer
      (goto-char (point-min))
      (unless (re-search-forward "^$" nil t)
        (error "API响应格式错误"))
      (let* ((json-object-type 'alist)
             (json-array-type 'list)
             (json-key-type 'symbol)
             (response (condition-case err
                           (json-read)
                         (error (progn
                                  (message "JSON解析错误: %s" (error-message-string err))
                                  (message "响应内容: %s" (buffer-substring-no-properties (point) (point-max)))
                                  (kill-buffer)
                                  (error "无法解析API响应")))))
             (choices (alist-get 'choices response))
             (msg (alist-get 'message (aref choices 0)))
             (plantuml-code (alist-get 'content msg)))
        (kill-buffer)
        (message "AI响应成功，正在生成PlantUML...")
        plantuml-code))))

(defun plantuml-ai--extract-plantuml-code (response)
  "Extract PlantUML code from AI RESPONSE."
  (let ((code response))
    ;; Remove markdown code blocks if present
    (when (string-match "```plantuml\n\\(\\(?:.\\|\n\\)*?\\)\n```" code)
      (setq code (match-string 1 code)))
    (when (string-match "```\n\\(\\(?:.\\|\n\\)*?\\)\n```" code)
      (setq code (match-string 1 code)))
    ;; Ensure @startuml and @enduml are present
    (unless (string-match "@startuml" code)
      (setq code (concat "@startuml\n" code)))
    (unless (string-match "@enduml" code)
      (setq code (concat code "\n@enduml")))
    ;; Clean up the code
    (setq code (string-trim code))
    (message "提取的PlantUML代码长度: %d" (length code))
    code))

(defun plantuml-ai--generate-filename ()
  "Generate a unique filename for the diagram."
  (format "plantuml-%s.png" (format-time-string "%Y%m%d-%H%M%S")))

(defun plantuml-ai--insert-plantuml-block (plantuml-code)
  "Insert PlantUML code block with PLANTUML-CODE at point."
  (let* ((filename (plantuml-ai--generate-filename))
         (filepath (expand-file-name filename plantuml-ai-output-dir)))
    (plantuml-ai--ensure-output-dir)
    
    ;; Insert PlantUML source block
    (insert (format "#+begin_src plantuml :file %s\n" filepath))
    (insert plantuml-code)
    (insert "\n#+end_src\n\n")
    
    (message "PlantUML代码已插入，按 C-c C-c 执行生成图片")))

;;;###autoload
(defun plantuml-ai-generate-from-region (start end)
  "Generate PlantUML diagram from selected region between START and END."
  (interactive "r")
  (if (use-region-p)
      (let ((content (buffer-substring-no-properties start end)))
        (message "Analyzing content and generating PlantUML...")
        (condition-case err
            (let* ((response (plantuml-ai--call-api content))
                   (plantuml-code (plantuml-ai--extract-plantuml-code response)))
              (goto-char end)
              (newline 2)
              (plantuml-ai--insert-plantuml-block plantuml-code))
          (error
           (message "Error generating PlantUML: %s" (error-message-string err)))))
    (message "No region selected")))

;;;###autoload
(defun plantuml-ai-generate-from-buffer ()
  "Generate PlantUML diagram from entire buffer content."
  (interactive)
  (let ((content (buffer-substring-no-properties (point-min) (point-max))))
    (message "正在分析整个文档内容并生成PlantUML...")
    (condition-case err
        (let* ((response (plantuml-ai--call-api content))
               (plantuml-code (plantuml-ai--extract-plantuml-code response)))
          (message "PlantUML代码生成成功，正在插入...")
          ;; 移动到文档最底部
          (goto-char (point-max))
          ;; 确保有空行
          (unless (bolp) (newline))
          (newline)
          (plantuml-ai--insert-plantuml-block plantuml-code)
          (message "PlantUML代码已插入到文档底部"))
      (error
       (message "生成PlantUML时出错: %s" (error-message-string err))
       (error "生成失败: %s" (error-message-string err))))))

;;;###autoload
(defun plantuml-ai-generate-smart ()
  "Smart PlantUML generation: use region if selected, otherwise use surrounding context."
  (interactive)
  (if (use-region-p)
      (plantuml-ai-generate-from-region (region-beginning) (region-end))
    ;; Get surrounding paragraphs or subtree
    (let ((content (if (derived-mode-p 'org-mode)
                       (save-excursion
                         (org-back-to-heading t)
                         (let ((start (point)))
                           (org-end-of-subtree t)
                           (buffer-substring-no-properties start (point))))
                     (thing-at-point 'paragraph t))))
      (if content
          (progn
            (message "Analyzing context and generating PlantUML...")
            (condition-case err
                (let* ((response (plantuml-ai--call-api content))
                       (plantuml-code (plantuml-ai--extract-plantuml-code response)))
                  (end-of-line)
                  (newline 2)
                  (plantuml-ai--insert-plantuml-block plantuml-code))
              (error
               (message "Error generating PlantUML: %s" (error-message-string err)))))
        (message "No content found to analyze")))))

(provide 'plantuml-ai)

;;; plantuml-ai.el ends here
