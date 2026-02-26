;;; plantuml-ai-simple.el --- Simplified PlantUML AI generator -*- lexical-binding: t; -*-

(require 'url)
(require 'json)

(defun plantuml-ai-simple-generate (&optional diagram-type)
  "分析当前buffer并在底部生成PlantUML代码。
如果指定了 DIAGRAM-TYPE，则强制生成该类型的图表。"
  (interactive)
  (let ((content (buffer-substring-no-properties (point-min) (point-max)))
        (original-buffer (current-buffer)))
    (message "=== Step 1: Analyzing document ===")
    (plantuml-ai--call-api content original-buffer diagram-type)))

;; 手动指定图表类型的函数
(defun plantuml-ai-generate-mindmap ()
  "生成思维导图 (mindmap)。"
  (interactive)
  (plantuml-ai-simple-generate "mindmap"))

(defun plantuml-ai-generate-wbs ()
  "生成工作分解图 (WBS)。"
  (interactive)
  (plantuml-ai-simple-generate "wbs"))

(defun plantuml-ai-generate-json ()
  "生成 JSON 图。"
  (interactive)
  (plantuml-ai-simple-generate "json"))

(defun plantuml-ai-generate-object ()
  "生成对象图 (object)。"
  (interactive)
  (plantuml-ai-simple-generate "object"))

(defun plantuml-ai-generate-sequence ()
  "生成时序图 (sequence)。"
  (interactive)
  (plantuml-ai-simple-generate "sequence"))

(defun plantuml-ai-generate-activity ()
  "生成活动图 (activity)。"
  (interactive)
  (plantuml-ai-simple-generate "activity"))

(defun plantuml-ai-generate-class ()
  "生成类图 (class)。"
  (interactive)
  (plantuml-ai-simple-generate "class"))

(defun plantuml-ai-generate-state ()
  "生成状态图 (state)。"
  (interactive)
  (plantuml-ai-simple-generate "state"))

(defun plantuml-ai-generate-usecase ()
  "生成用例图 (usecase)。"
  (interactive)
  (plantuml-ai-simple-generate "usecase"))

(defun plantuml-ai--call-api (content original-buffer &optional diagram-type)
  "调用API生成PlantUML代码。
如果指定了 DIAGRAM-TYPE，则强制生成该类型的图表。"
  (let* ((url-request-method "POST")
         (url-request-extra-headers
          '(("Content-Type" . "application/json")
            ("Authorization" . "Bearer kiro-claude-api-2026")))
         (type-instruction
          (if diagram-type
              (format "**强制要求**：你必须且只能生成 %s 类型的PlantUML图表。不要生成其他任何类型的图表。" diagram-type)
            "根据内容选择合适的图表类型。"))
         (diagram-examples
          (cond
           ((equal diagram-type "sequence")
            "\n示例格式：\n@startuml\nActor -> System: 请求\nSystem -> Database: 查询\nDatabase --> System: 返回数据\nSystem --> Actor: 响应\n@enduml")
           ((equal diagram-type "json")
            "\n示例格式：\n@startjson\n{\n  \"key\": \"value\"\n}\n@endjson")
           ((equal diagram-type "wbs")
            "\n示例格式：\n@startwbs\n+ 项目\n++ 阶段1\n+++ 任务1\n@endwbs")
           ((equal diagram-type "object")
            "\n示例格式：\n@startuml\nobject User {\n  name = \"张三\"\n}\n@enduml")
           ((equal diagram-type "activity")
            "\n示例格式：\n@startuml\nstart\n:步骤1;\n:步骤2;\nstop\n@enduml")
           ((equal diagram-type "state")
            "\n示例格式：\n@startuml\n[*] --> 状态1\n状态1 --> 状态2\n@enduml")
           ((equal diagram-type "class")
            "\n示例格式：\n@startuml\nclass User {\n  +name\n  +login()\n}\n@enduml")
           ((equal diagram-type "usecase")
            "\n示例格式：\n@startuml\nactor 用户\n用户 --> (登录)\n@enduml")
           ((equal diagram-type "mindmap")
            "\n示例格式：\n@startmindmap\n+ 中心主题\n++ 子主题1\n++ 子主题2\n@endmindmap")
           (t "")))
         (prompt (format "你必须根据以下文档内容生成PlantUML代码。

规则：
1. 只返回PlantUML代码，不要任何解释或说明
2. %s%s
3. **重要**：因为代码会插入到org-mode文档中，所以：
   - 思维导图(mindmap)必须使用 + 和 - 符号表示层级，绝对不要使用 * 符号
   - WBS图(wbs)也必须使用 + 和 - 符号表示层级，绝对不要使用 * 符号
   - 禁止使用 * ** *** 这样的星号语法

文档内容：
%s

现在立即生成PlantUML代码：" type-instruction diagram-examples content))
         (url-request-data
          (encode-coding-string
           (json-encode
            `(("model" . "claude-sonnet-4.5")
              ("messages" . [((role . "user") (content . ,prompt))])))
           'utf-8)))
    (message "=== Step 2: Calling API ===")
    (url-retrieve
     "http://localhost:9881/v1/chat/completions"
     (lambda (status)
        (message "=== Step 3: Received API response ===")
       (plantuml-ai--handle-response status original-buffer)))))

(defun plantuml-ai--handle-response (status original-buffer)
  "处理API响应。"
  (condition-case err
      (progn
        (if (plist-get status :error)
            (message "[ERROR] API call failed: %s" (plist-get status :error))
          ;; Set buffer encoding to UTF-8
          (set-buffer-multibyte t)
          (goto-char (point-min))
          (re-search-forward "^$")
          (decode-coding-region (point) (point-max) 'utf-8)
          (let* ((json-object-type 'alist)
                 (json-array-type 'list)
                 (json-key-type 'symbol)
                 (response (json-read))
                 (choices (alist-get 'choices response))
                 (msg (alist-get 'message (car choices)))
                 (ai-content (alist-get 'content msg)))
            (message "=== Step 4: JSON parsed successfully ===")
            (message "Content length: %d" (length ai-content))
            (message "First 100 chars: %s" (substring ai-content 0 (min 100 (length ai-content))))
            (plantuml-ai--insert-code ai-content original-buffer))))
     (error
             (message "[ERROR] Response handling error: %s" (error-message-string err)))))

(defun plantuml-ai--insert-code (ai-content original-buffer)
  "提取并插入PlantUML代码。"
  (condition-case err
      (progn
        (message "=== Step 5: Extracting PlantUML code ===")
        (let ((code ai-content))
          ;; 移除markdown代码块标记
          (when (string-match "```plantuml\n\\(\\(?:.\\|\n\\)*?\\)\n```" code)
            (setq code (match-string 1 code))
            (message "Extracted from ```plantuml```"))
          (when (string-match "```\n\\(\\(?:.\\|\n\\)*?\\)\n```" code)
            (setq code (match-string 1 code))
            (message "Extracted from ```"))
          (setq code (string-trim code))
          (message "Extracted code length: %d" (length code))
          (message "=== Step 6: Inserting into document ===")
          ;; 插入到原buffer
          (with-current-buffer original-buffer
            (goto-char (point-max))
            (unless (bolp) (newline))
            (newline)
            (insert "#+begin_src plantuml :file ~/org-roam/images/plantuml-")
            (insert (format-time-string "%Y%m%d-%H%M%S"))
            (insert ".png\n")
            (insert code)
            (insert "\n#+end_src\n")
            (message "+ PlantUML code inserted at bottom!"))))
     (error
      (message "[ERROR] Code insertion error: %s" (error-message-string err)))))

(provide 'plantuml-ai-simple)
;;; plantuml-ai-simple.el ends here
