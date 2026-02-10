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
;; Org → LaTeX 导出配置（完整版，直接在 config.el 中）
;; ============================================================

;; 设置编译器
(setq org-latex-compiler "xelatex")
(setq org-latex-pdf-process
      '("xelatex -shell-escape -interaction=nonstopmode -output-directory=%o %f"
        "xelatex -shell-escape -interaction=nonstopmode -output-directory=%o %f"))

;; 在 org 加载后设置 LaTeX 类
(after! org
  ;; 再次确认编译器设置
  (setq org-latex-compiler "xelatex")
  (setq org-latex-pdf-process
        '("xelatex -shell-escape -interaction=nonstopmode -output-directory=%o %f"
          "xelatex -shell-escape -interaction=nonstopmode -output-directory=%o %f"))
  
  ;; 设置 LaTeX 类
  (add-to-list 'org-latex-classes
               '("article"
                 "\\documentclass[12pt,a4paper]{article}
\\usepackage{ctex}
\\usepackage{fontawesome5}
\\usepackage{amsmath,amsfonts,amssymb}
\\usepackage{geometry}
\\geometry{top=1in,bottom=1in,left=0.8in,right=0.8in}
\\usepackage{fontspec}
\\usepackage{graphicx}
\\usepackage{tikz}
\\usepackage{booktabs}
\\usepackage{longtable}
\\usepackage{array}
\\usepackage{tabularx}
\\usepackage{xcolor}
\\usepackage{titlesec}
\\usepackage{tocloft}
\\usepackage{hyperref}
\\usepackage{minted}

% 标题格式
\\titleformat{\\section}{\\sffamily\\bfseries\\LARGE}{}{0em}{#1\\vspace{0.3em}\\par\\noindent{\\color{black!30}\\rule{\\textwidth}{1.5pt}}}
\\titleformat{\\subsection}{\\sffamily\\bfseries\\Large}{}{0em}{#1}
\\titleformat{\\subsubsection}{\\sffamily\\bfseries\\large}{\\thesubsubsection}{0.5em}{#1}

% 标题编号
\\setcounter{secnumdepth}{5}
\\setcounter{tocdepth}{3}
\\renewcommand{\\thesection}{}
\\renewcommand{\\thesubsection}{}
\\renewcommand{\\thesubsubsection}{\\arabic{subsubsection}}

% 图片限制
\\setkeys{Gin}{width=\\linewidth,height=0.75\\textheight,keepaspectratio}

% 表格设置
\\renewcommand{\\arraystretch}{1.3}

[NO-DEFAULT-PACKAGES]
[NO-PACKAGES]"
                 ("\\section{%s}" . "\\section*{%s}")
                 ("\\subsection{%s}" . "\\subsection*{%s}")
                 ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
                 ("\\paragraph{%s}" . "\\paragraph*{%s}")
                 ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))
  
  ;; 设置默认类
  (setq org-latex-default-class "article")
  
  ;; 代码高亮
  (setq org-latex-src-block-backend 'minted)
  (setq org-latex-minted-options
        '(("bgcolor" "gray!5")
          ("fontsize" "\\small")
          ("linenos" "true")
          ("breaklines" "true"))))

;; 不加载独立配置文件（暂时禁用）
;; (load! "org-latex-config")
