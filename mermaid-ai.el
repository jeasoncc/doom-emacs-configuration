;;; mermaid-ai.el --- Mermaid AI diagram generator -*- lexical-binding: t; -*-

(require 'url)
(require 'json)

(defun mermaid-ai-generate (&optional diagram-type)
  "分析当前buffer并在底部生成Mermaid代码。
如果指定了 DIAGRAM-TYPE，则强制生成该类型的图表。"
  (interactive)
  (let ((content (buffer-substring-no-properties (point-min) (point-max)))
        (original-buffer (current-buffer)))
    (message "=== Step 1: Analyzing document for Mermaid ===")
    (mermaid-ai--call-api content original-buffer diagram-type)))

;; 手动指定图表类型的函数
(defun mermaid-ai-generate-flowchart ()
  "生成流程图 (flowchart)。"
  (interactive)
  (mermaid-ai-generate "flowchart"))

(defun mermaid-ai-generate-sequence ()
  "生成时序图 (sequenceDiagram)。"
  (interactive)
  (mermaid-ai-generate "sequenceDiagram"))

(defun mermaid-ai-generate-class ()
  "生成类图 (classDiagram)。"
  (interactive)
  (mermaid-ai-generate "classDiagram"))

(defun mermaid-ai-generate-state ()
  "生成状态图 (stateDiagram)。"
  (interactive)
  (mermaid-ai-generate "stateDiagram"))

(defun mermaid-ai-generate-er ()
  "生成实体关系图 (erDiagram)。"
  (interactive)
  (mermaid-ai-generate "erDiagram"))

(defun mermaid-ai-generate-gantt ()
  "生成甘特图 (gantt)。"
  (interactive)
  (mermaid-ai-generate "gantt"))

(defun mermaid-ai-generate-pie ()
  "生成饼图 (pie)。"
  (interactive)
  (mermaid-ai-generate "pie"))

(defun mermaid-ai-generate-mindmap ()
  "生成思维导图 (mindmap)。"
  (interactive)
  (mermaid-ai-generate "mindmap"))

(defun mermaid-ai--call-api (content original-buffer &optional diagram-type)
  "调用API生成Mermaid代码。
如果指定了 DIAGRAM-TYPE，则强制生成该类型的图表。"
  (let* ((url-request-method "POST")
         (url-request-extra-headers
          '(("Content-Type" . "application/json")
            ("Authorization" . "Bearer kiro-claude-api-2026")))
         (type-instruction
          (if diagram-type
              (format "**强制要求**：你必须且只能生成 %s 类型的Mermaid图表。不要生成其他任何类型的图表。" diagram-type)
            "根据内容选择合适的图表类型。"))
         (diagram-examples
          (cond
           ((equal diagram-type "flowchart")
            "\n示例格式：\n```mermaid\nflowchart TD\n    A[开始] --> B[步骤1]\n    B --> C[结束]\n```")
           ((equal diagram-type "sequenceDiagram")
            "\n示例格式：\n```mermaid\nsequenceDiagram\n    Actor->>System: 请求\n    System->>Database: 查询\n    Database-->>System: 返回\n    System-->>Actor: 响应\n```")
           ((equal diagram-type "classDiagram")
            "\n示例格式：\n```mermaid\nclassDiagram\n    class User {\n        +String name\n        +login()\n    }\n```")
           ((equal diagram-type "stateDiagram")
            "\n示例格式：\n```mermaid\nstateDiagram-v2\n    [*] --> 状态1\n    状态1 --> 状态2\n    状态2 --> [*]\n```")
           ((equal diagram-type "erDiagram")
            "\n示例格式：\n```mermaid\nerDiagram\n    USER ||--o{ ORDER : places\n    USER {\n        string name\n    }\n```")
           ((equal diagram-type "gantt")
            "\n示例格式：\n```mermaid\ngantt\n    title 项目计划\n    section 阶段1\n    任务1 :a1, 2024-01-01, 30d\n```")
           ((equal diagram-type "pie")
            "\n示例格式：\n```mermaid\npie title 数据分布\n    \"A\" : 30\n    \"B\" : 70\n```")
           ((equal diagram-type "mindmap")
            "\n示例格式：\n```mermaid\nmindmap\n  root((中心主题))\n    子主题1\n      细节1\n    子主题2\n```")
           (t "")))
         (prompt (format "你必须根据以下文档内容生成Mermaid代码。

规则：
1. 只返回Mermaid代码，不要任何解释或说明
2. 代码必须用 ```mermaid 包裹
3. %s%s
4. 可选的图表类型：
   - flowchart: 流程图
   - sequenceDiagram: 时序图
   - classDiagram: 类图
   - stateDiagram: 状态图
   - erDiagram: 实体关系图
   - gantt: 甘特图
   - pie: 饼图
   - mindmap: 思维导图

文档内容：
%s

现在立即生成Mermaid代码：" type-instruction diagram-examples content))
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
       (mermaid-ai--handle-response status original-buffer)))))

(defun mermaid-ai--handle-response (status original-buffer)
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
            (mermaid-ai--insert-code ai-content original-buffer))))
     (error
             (message "[ERROR] Response handling error: %s" (error-message-string err)))))

(defun mermaid-ai--insert-code (ai-content original-buffer)
  "提取并插入Mermaid代码。"
  (condition-case err
      (progn
        (message "=== Step 5: Extracting Mermaid code ===")
        (let ((code ai-content))
          ;; 移除markdown代码块标记
          (when (string-match "```mermaid\n\\(\\(?:.\\|\n\\)*?\\)\n```" code)
            (setq code (match-string 1 code))
            (message "Extracted from ```mermaid```"))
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
            (insert "#+begin_src mermaid :file ~/org-roam/images/mermaid-")
            (insert (format-time-string "%Y%m%d-%H%M%S"))
            (insert ".png\n")
            (insert code)
            (insert "\n#+end_src\n")
            (message "+ Mermaid code inserted at bottom!"))))
     (error
      (message "[ERROR] Code insertion error: %s" (error-message-string err)))))

;; ============================================================
;; Mermaid to Excalidraw 转换功能
;; ============================================================

(defun mermaid-to-excalidraw-convert-block ()
  "将当前 org-mode 中的 Mermaid 代码块自动转换为 Excalidraw 风格的图片并插入文档。"
  (interactive)
  (save-excursion
    (let* ((element (org-element-at-point))
           (type (org-element-type element)))
      (if (not (eq type 'src-block))
          (message "[ERROR] Not in a source block. Place cursor inside a mermaid code block.")
        (let* ((lang (org-element-property :language element))
               (value (org-element-property :value element))
               (begin (org-element-property :begin element))
               (end (org-element-property :end element)))
          (if (not (string= lang "mermaid"))
              (message "[ERROR] Not a mermaid source block. Current language: %s" lang)
            (message "=== Converting Mermaid to Excalidraw PNG ===")
            (message "Mermaid code length: %d characters" (length value))
            
            ;; 创建临时文件
              (let* ((temp-input (make-temp-file "mermaid-" nil ".mmd"))
                   (output-dir (expand-file-name "~/org-roam/images/"))
                   (output-file (concat output-dir "excalidraw-" (format-time-string "%Y%m%d-%H%M%S") ".png"))
                   (script-path (expand-file-name "~/.config/doom/mermaid-to-excalidraw-bridge.js")))
              
              ;; 确保输出目录存在
              (unless (file-exists-p output-dir)
                (make-directory output-dir t))
              
              ;; 写入 Mermaid 代码到临时文件
              (with-temp-file temp-input
                (insert value))
              
              (message "+ Step 1: Mermaid code saved to temp file")
              (message "+ Step 2: Launching headless browser...")
              
              ;; 调用转换脚本
              (let* ((command (format "node %s %s %s 2>&1"
                                     (shell-quote-argument script-path)
                                     (shell-quote-argument temp-input)
                                     (shell-quote-argument output-file)))
                     (result (shell-command-to-string command)))
                
                (message "%s" result)
                
                ;; 检查输出文件是否生成
                (if (file-exists-p output-file)
                    (progn
                      (message "+ Step 3: Conversion successful!")
                      (message "+ Step 4: Inserting image into document...")
                      
                      ;; 在代码块后插入图片链接
                      (goto-char end)
                      (unless (bolp) (newline))
                      (newline)
                      (insert (format "[[file:%s]]" output-file))
                      (newline)
                      
                      ;; 显示图片
                      (org-display-inline-images)
                      
                      (message "")
                      (message "========================================")
                      (message "+ Excalidraw image inserted!")
                      (message "+ File: %s" output-file)
                      (message "========================================")
                      
                      ;; 清理临时文件
                      (delete-file temp-input))
                  
                  (message "[ERROR] Conversion failed - output file not created")
                  (message "Command output: %s" result)
                  (delete-file temp-input))))))))))

(provide 'mermaid-ai)
;;; mermaid-ai.el ends here
