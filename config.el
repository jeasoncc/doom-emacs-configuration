;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; 这里是你的私有配置文件。你修改这个文件后无需运行 'doom sync'。
;; 如果你是第一次配置，记得在修改完后保存文件。

;; 一些功能使用这个来识别你，例如 GPG 配置、电子邮件客户端、
;; 文件模板和代码片段等。它是可选的。
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom 提供了五个可选的变量，用于控制 Doom 中的字体：
;;
;; - `doom-font' -- 主字体
;; - `doom-variable-pitch-font' -- 非等宽字体（适用于某些地方）
;; - `doom-big-font' -- 用于 `doom-big-font-mode`，用于演示或直播
;; - `doom-symbol-font' -- 用于符号
;; - `doom-serif-font' -- 用于 `fixed-pitch-serif` 字体
;;
;; 详细配置见文档。你可以设置字体（如使用 Nerd Fonts 或其他等宽字体）。
(setq doom-font (font-spec :family "Hurmit Nerd Font" :size 15)
      doom-variable-pitch-font (font-spec :family "Hurmit Nerd Font" :size 15))

;; 如果 Emacs 找不到你的字体，可以使用 'M-x describe-font' 来查看字体，
;; 使用 'M-x eval-region' 来执行 elisp 代码，或者使用 'M-x doom/reload-font' 来刷新字体设置。

;; 设置 Doom 主题
(setq doom-theme 'doom-one)  ;; 使用 'doom-one' 主题，你也可以选择其他主题

;; 配置行号的显示类型：
;; `relative` 显示相对行号，`t` 显示绝对行号，`nil` 关闭行号
(setq display-line-numbers-type t)

;; 如果你不想让 Org 文件保存到默认路径，请修改 `org-directory`。
;; 注意，必须在 Org 加载之前设置。
(setq org-directory "~/org-roam/")

;; ----------------------------
;; 1. 配置 Org Babel 执行 Bun
;; ----------------------------
(after! org
  (require 'ob)  ;; 引入 Org Babel，支持代码块执行

  ;; 自定义执行器：通过 `bun run -` 执行 TypeScript 代码
  (defun org-babel-execute:bun (body params)
    "Execute TypeScript BODY using Bun."
    (let* ((default-directory (or (cdr (assoc :dir params)) default-directory))
           (cmd (or (cdr (assoc :cmd params)) "bun run -")))
      ;; 执行 bun run -，允许从标准输入读取 TS/JS 代码
      (org-babel-eval cmd body)))

  ;; 注意：不需要添加到 org-babel-load-languages，因为没有 ob-bun.el 文件
  ;; 函数定义本身就足够了
  
  ;; 设置 `bun` 语言块的语法高亮使用 `typescript-ts-mode`
  (add-to-list 'org-src-lang-modes '("bun" . typescript-ts))

  ;; 当进入 `typescript-ts-mode` 时自动启动 LSP（提供智能补全等功能）
  (add-hook 'typescript-ts-mode-hook #'lsp-deferred))

;; ----------------------------
;; 2. 配置拼写检查：使用 Hunspell
;; ----------------------------
(setq ispell-alternate-dictionary "/usr/share/dict/words")  ;; 设置备用字典
(setq company-ispell-dictionary "/usr/share/dict/words")    ;; 设置拼写检查词典

(setq ispell-program-name "hunspell")  ;; 使用 hunspell 作为拼写检查程序
(setq ispell-dictionary "en_US")      ;; 设置默认的拼写检查语言为英文

;; ----------------------------
;; 3. 配置 TypeScript LSP 设置
;; ----------------------------
(after! typescript-ts-mode
  (add-hook 'typescript-ts-mode-hook #'lsp!))  ;; 启动 TypeScript LSP 提供语言支持

;; --------------------------------
;; 自定义 `console.log` 命令
;; --------------------------------
(defun my-wrap-console-log (beg end)
  "Wrap region or symbol at point with console.log()."
  (interactive "r")
  (let* ((bounds (if (use-region-p)
                     (cons beg end)
                   (bounds-of-thing-at-point 'symbol)))
         (text   (buffer-substring-no-properties (car bounds) (cdr bounds))))
    (delete-region (car bounds) (cdr bounds))  ;; 删除选中的代码
    (insert (format "console.log(%s)" text))))  ;; 用 `console.log` 包裹代码

;; 绑定快捷键（`SPC c l`）来快速插入 `console.log`
(map! :leader
      :desc "Wrap with console.log"
      "c l" #'my-wrap-console-log)

;; 为 `src.bun` 配置一个缩写，按 Tab 键展开为完整的 Org Babel 代码块
(after! yasnippet
  (yas-define-snippets 'org-mode
                       '(("srcbun" "#+begin_src bun\n\n#+end_src" "bun")
                         ("srcshell" "#+begin_src shell\n\n#+end_src" "shell")
                         ("srclatex" "#+begin_src latex\n\\begin{tikzpicture}\n\n\\end{tikzpicture}\n#+end_src" "latex")


                         ;; 提示类模板
                         ("info" "#+begin_info\n🗎  这里是一个信息提示，具体内容可以填写。\n#+end_info" "info")
                         ("warning" "#+begin_warning\n⚡   这里是一个警告提示，提示内容可以根据需要编辑。\n#+end_warning" "warning")
                         ("danger" "#+begin_warning\n❗  这是一个危险提示，必须小心处理。\n#+end_warning" "danger")
                         ("note" "#+begin_note\nNOTE: 这里是一个备注提示。\n#+end_note" "note")
                         ("tip" "#+begin_tip\nTIP: 这是一个小提示。\n#+end_tip" "tip")
                         ("important" "#+begin_important\nTIP: 这是一个小提示。\n#+end_important" "important")
                         ("success" "#+begin_success\n✅ 这是一个成功的提示。\n#+end_success" "success")
                         ("question" "#+begin_question\n❓ 这是一个问题，等待回答。\n#+end_question" "question"))))

;; ============================================================

;; ============================================================
;; PlantUML AI 集成 - 智能分析文档生成PlantUML图表
;; ============================================================
(load! "plantuml-ai-simple")

;; PlantUML AI 快捷键绑定
(map! :leader
      :prefix ("n P" . "PlantUML AI")
      :desc "Auto-detect diagram type" "a" #'plantuml-ai-simple-generate
      :desc "Generate mindmap" "m" #'plantuml-ai-generate-mindmap
      :desc "Generate WBS diagram" "w" #'plantuml-ai-generate-wbs
      :desc "Generate JSON diagram" "j" #'plantuml-ai-generate-json
      :desc "Generate object diagram" "o" #'plantuml-ai-generate-object
      :desc "Generate sequence diagram" "s" #'plantuml-ai-generate-sequence
      :desc "Generate activity diagram" "A" #'plantuml-ai-generate-activity
      :desc "Generate class diagram" "c" #'plantuml-ai-generate-class
      :desc "Generate state diagram" "t" #'plantuml-ai-generate-state
      :desc "Generate usecase diagram" "u" #'plantuml-ai-generate-usecase)

;; ============================================================
;; Mermaid AI 集成 - 智能分析文档生成Mermaid图表
;; ============================================================
(load! "mermaid-ai")

;; Mermaid AI 快捷键绑定
(map! :leader
      :prefix ("n M" . "Mermaid AI")
      :desc "Auto-detect diagram type" "a" #'mermaid-ai-generate
      :desc "Generate flowchart" "f" #'mermaid-ai-generate-flowchart
      :desc "Generate sequence diagram" "s" #'mermaid-ai-generate-sequence
      :desc "Generate class diagram" "c" #'mermaid-ai-generate-class
      :desc "Generate state diagram" "t" #'mermaid-ai-generate-state
      :desc "Generate ER diagram" "e" #'mermaid-ai-generate-er
      :desc "Generate gantt chart" "g" #'mermaid-ai-generate-gantt
      :desc "Generate pie chart" "p" #'mermaid-ai-generate-pie
      :desc "Generate mindmap" "m" #'mermaid-ai-generate-mindmap
      :desc "Convert to Excalidraw" "x" #'mermaid-to-excalidraw-convert-block)

;; 基础 PlantUML 配置
(after! org
  ;; 启用 PlantUML 和 Mermaid 支持
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((plantuml . t)
     (mermaid . t)))
  
  ;; 使用系统安装的 plantuml 命令
  (setq org-plantuml-exec-mode 'plantuml)
  
  ;; 设置默认输出格式
  (setq org-plantuml-output-type "png")
  
  ;; Mermaid 配置 - 使用标准 mmdc（快速可靠）
  ;; 如需 Excalidraw 风格，使用 SPC n M x 手动转换
  (setq ob-mermaid-cli-path (executable-find "mmdc"))
  
  ;; 自动显示生成的图片
  (add-hook 'org-babel-after-execute-hook 'org-display-inline-images))

;; ============================================================
;; 剪贴板配置 - 确保 Emacs 与系统剪贴板同步
;; ============================================================
(setq select-enable-clipboard t          ; 启用系统剪贴板
      select-enable-primary nil          ; 禁用 X11 primary selection（鼠标中键粘贴）
      save-interprogram-paste-before-kill t)  ; 保存外部剪贴板内容到 kill-ring

;; 确保 Evil mode 使用系统剪贴板
(after! evil
  (setq evil-kill-on-visual-paste nil))  ; visual mode 粘贴后不删除被替换的文本到剪贴板

;; ============================================================
;; Org → LaTeX 导出配置
;; ============================================================
(defun my/ensure-org-latex-config-loaded ()
  "Ensure org-latex-config is loaded before exporting."
  (interactive)
  (unless (featurep 'org-latex-config)
    (require 'org)
    (require 'ox-latex)
    (load (expand-file-name "org-latex-config.el" "~/.config/doom/"))
    (message "org-latex-config loaded successfully")))

;; Load configuration when org-mode is first used
(with-eval-after-load 'org
  (my/ensure-org-latex-config-loaded))

;; Bind to a key for manual loading if needed
(map! :leader
      :desc "Load org-latex-config"
      "o L" #'my/ensure-org-latex-config-loaded)

;; ============================================================
;; Spiritual AI - 从当前 org-mode 文件生成核心观点和配图
;; ============================================================
;; 
;; 使用方法:
;;   1. 打开任意 org-mode 文件
;;   2. 按 SPC n i
;;   3. 等待 30-60 秒
;;   4. 核心观点和配图会自动插入到文件底部
;;
;; 快捷键: SPC n i (与其他 AI 插件保持一致)
;; ============================================================

;; 加载插件
(load! "~/Projects/personal/SpiritualContentAI/emacs/spiritual-ai.el")

;; 配置 Python 脚本路径
(setq spiritual-ai-python-script
      (expand-file-name "~/Projects/personal/SpiritualContentAI/scripts/generate_from_buffer.py"))

;; 配置图片宽度 (默认 400px)
(setq spiritual-ai-image-width 400)

;; 设置快捷键: SPC n i
(map! :leader
      :desc "Generate spiritual insights" "n i" #'spiritual-ai-generate-insights)

;; ============================================================
;; LaTeX PDF 导出：主题和封面配置
;; ============================================================
(setq my/latex-theme 'ocean)  ;; 可选：ocean, forest, sunset, lavender, monochrome, nord
(setq my/unsplash-access-key "kO03sjoVxVzXclr41CZmtbvAkpKQX-BZxlLMMFlEKYo")
(setq my/cover-query "nature,landscape")  ;; Unsplash 搜索关键词

;; 快捷键：SPC m P 快速导出 PDF（大写 P 避免冲突）
;; 标准导出菜单仍然是 SPC m e（org-export-dispatch）
(map! :after org
      :map org-mode-map
      :localleader
      :desc "Quick export to PDF" "P" #'org-latex-export-to-pdf)
