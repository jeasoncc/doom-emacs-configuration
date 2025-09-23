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

  ;; 注册 org-babel 支持 `bun` 语言
  (add-to-list 'org-babel-load-languages '(bun . t))

  ;; 设置 `bun` 语言块的语法高亮使用 `typescript-ts-mode`
  (add-to-list 'org-src-lang-modes '("bun" . typescript-ts))

  ;; 当进入 `typescript-ts-mode` 时自动启动 LSP（提供智能补全等功能）
  (add-hook 'org-src-mode-hook
            (lambda ()
              (when (derived-mode-p 'typescript-ts-mode)
                (lsp-deferred)))))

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
;; Org → LaTeX 导出配置：封面 + 目录 + 代码高亮 + 书签
;; ============================================================

(setq org-latex-pdf-process
      '("xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"
        "xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"))

;; (after! org
;;   (setq org-latex-classes
;;         '(("article"
;;            "\\documentclass[12pt]{article}

;; % ---- 基础宏包 ----
;; \\usepackage{ctex}
;; \\usepackage{amsmath,amsfonts,amssymb}
;; \\usepackage{geometry}
;; \\geometry{top=0.8in,bottom=0.8in,left=0.8in,right=0.8in}
;; \\setlength{\\parskip}{0.6em}
;; \\setlength{\\parindent}{0pt}

;; % ---- 字体 ----
;; \\usepackage{fontspec}
;; \\setmainfont{Hack Nerd Font}
;; \\renewcommand{\\ttfamily}{\\fontspec{Hack Nerd Font}}
;; % ✅ 添加 Noto Emoji 支持（单色轮廓，完美兼容 xelatex）
;; \\newfontfamily\\emojifont{Noto Emoji}
;; % ---- 代码高亮 ----
;; \\usepackage{minted}
;; \\usepackage[skins]{tcolorbox}
;; \\renewcommand{\\theFancyVerbLine}{\\textcolor{gray!40}{\\scriptsize\\arabic{FancyVerbLine}}}
;; \\BeforeBeginEnvironment{minted}{%
;;   \\begin{tcolorbox}[colback=gray!4,colframe=gray!40,boxrule=0.4pt,arc=3pt,
;;                      drop shadow=black!15,left=6pt,right=6pt,top=6pt,bottom=6pt]}
;; \\AfterEndEnvironment{minted}{\\end{tcolorbox}}

;; % ---- 表格美化 ----
;; \\usepackage{booktabs}            % \toprule \midrule \bottomrule
;; \\usepackage{array}               % 自定义列格式
;; \\usepackage{tabularx}            % 自动宽度列 X
;; \\usepackage{multirow}            % 跨行
;; \\usepackage{makecell}            % 单元格换行/多行标题
;; \\usepackage[table]{xcolor}       % 表格着色

;; \\renewcommand{\\arraystretch}{1.25}          % 行高
;; \\renewcommand{\\tabularxcolumn}[1]{>{\\small}m{#1}} % TabularX 默认文字大小&垂直居中
;; \\newcolumntype{Y}{>{\\centering\\arraybackslash}X}   % 自动居中+自适应宽度列
;; \\definecolor{HeaderGray}{gray!20}{0.9}          % 表头背景
;; \\newcommand{\\grayhead}{\\rowcolor{HeaderGray}}
;; \\rowcolors{2}{gray!5}{white}                 % 奇偶行交替颜色
;; \\newenvironment{prettytable}[1][]{
;;   \\rowcolors{2}{gray!5}{white}
;;   \\renewcommand{\\arraystretch}{1.25}
;;   \\tabularx{\\linewidth}{#1}
;; }{\\endtabularx}

;; % ---- 超链接 ----
;; \\usepackage[colorlinks=true,linkcolor=blue,urlcolor=blue,citecolor=blue,
;;             pdfborder={0 0 0},bookmarksnumbered,bookmarksopen]{hyperref}

;; % ---- 封面 ----
;; \\usepackage{graphicx}
;; \\newcommand{\\makecover}{%
;;   \\begin{titlepage}
;;     \\centering
;;     \\vspace*{1cm}
;;     \\includegraphics[width=0.4\\textwidth]{/home/lotus/org-roam/img/adwaita-l.png}\\\\[2cm]
;;     % 如果定义了 \\coverimage 就插入
;;     \\ifdefined\\coverimage
;;       \\includegraphics[width=0.4\\textwidth]{\\coverimage}\\\\[2cm]
;;     \\fi
;;     {\\Huge\\bfseries \\thetitle \\\\[1.5cm]}
;;     {\\Large \\theauthor \\\\[0.8cm]}
;;     {\\large \\today}
;;     \\vfill
;;   \\end{titlepage}
;; }

;; % ---- 文档信息 ----
;; \\title{\\thetitle}
;; \\author{\\theauthor}
;; \\date{\\today}

;; \\begin{document}
;; \\makecover
;; \\tableofcontents
;; \\newpage"
;;            ("\\section{%s}" . "\\section*{%s}")
;;            ("\\subsection{%s}" . "\\subsection*{%s}")
;;            ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
;;            ("\\paragraph{%s}" . "\\paragraph*{%s}")
;;            ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))))
(after! org
  (setq org-latex-classes
        '(("article"
           "\\documentclass[12pt]{article}

% ---- 基础宏包 ----
\\usepackage{ctex}
\\usepackage{amsmath,amsfonts,amssymb}
\\usepackage{geometry}
\\geometry{top=0.8in,bottom=0.8in,left=0.8in,right=0.8in}
\\setlength{\\parskip}{0.6em}
\\setlength{\\parindent}{0pt}

% ---- 字体 ----
\\usepackage{fontspec}
\\setmainfont{Hack Nerd Font}
\\renewcommand{\\ttfamily}{\\fontspec{Hack Nerd Font}}

% ✅ 使用 Noto Emoji（单色）
\\newfontfamily\\emojifont{Noto Emoji}

% ---- 代码高亮 ----
\\usepackage{minted}
\\usepackage[skins]{tcolorbox}
\\renewcommand{\\theFancyVerbLine}{\\textcolor{gray!40}{\\scriptsize\\arabic{FancyVerbLine}}}
\\BeforeBeginEnvironment{minted}{%
  \\begin{tcolorbox}[colback=gray!4,colframe=gray!40,boxrule=0.4pt,arc=3pt,
                     drop shadow=black!15,left=6pt,right=6pt,top=6pt,bottom=6pt]}
\\AfterEndEnvironment{minted}{\\end{tcolorbox}}

% ---- 表格美化 ----
\\usepackage{booktabs}
\\usepackage{array}
\\usepackage{tabularx}
\\usepackage{multirow}
\\usepackage{makecell}
\\usepackage[table]{xcolor}

\\renewcommand{\\arraystretch}{1.25}
\\renewcommand{\\tabularxcolumn}[1]{>{\\small}m{#1}}
\\newcolumntype{Y}{>{\\centering\\arraybackslash}X}
\\definecolor{HeaderGray}{rgb}{0.9,0.9,0.9}
\\newcommand{\\grayhead}{\\rowcolor{HeaderGray}}
\\rowcolors{2}{gray!5}{white}
\\newenvironment{prettytable}[1][]{
  \\rowcolors{2}{gray!5}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\tabularx{\\linewidth}{#1}
}{\\endtabularx}

% ---- 超链接 ----
\\usepackage[colorlinks=true,linkcolor=blue,urlcolor=blue,citecolor=blue,
            pdfborder={0 0 0},bookmarksnumbered,bookmarksopen]{hyperref}

% ---- 封面 ----
\\usepackage{graphicx}
\\newcommand{\\makecover}{%
  \\begin{titlepage}
    \\centering
    \\vspace*{1cm}
    \\includegraphics[width=0.4\\textwidth]{/home/lotus/org-roam/img/adwaita-l.png}\\\\[2cm]
    \\ifdefined\\coverimage
      \\includegraphics[width=0.4\\textwidth]{\\coverimage}\\\\[2cm]
    \\fi
    {\\Huge\\bfseries \\thetitle \\\\[1.5cm]}
    {\\Large \\theauthor \\\\[0.8cm]}
    {\\large \\today}
    \\vfill
  \\end{titlepage}
}

% ---- 文档信息 ----
\\title{\\thetitle}
\\author{\\theauthor}
\\date{\\today}

\\begin{document}
\\makecover
\\tableofcontents
\\newpage"
           ("\\section{%s}" . "\\section*{%s}")
           ("\\subsection{%s}" . "\\subsection*{%s}")
           ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
           ("\\paragraph{%s}" . "\\paragraph*{%s}")
           ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))))
;; ============================================================
;; minted 选项：行号更淡、背景更浅
;; ============================================================
(setq org-latex-listings 'minted)
(setq org-latex-minted-options
      '(("framesep"     "3mm")
        ("rulecolor"    "\\color{gray!50}")
        ("bgcolor"      "gray!4")
        ("xleftmargin"  "1.4em")
        ("xrightmargin" "1.4em")
        ("baselinestretch" "1.1")
        ;; 字体
        ("fontsize"     "\\footnotesize")
        ("fontfamily"   "tt")
        ;; 行号
        ("linenos"      "true")
        ("numbersep"    "8pt")
        ("firstnumber"  "1")
        ;; 其他效果
        ("breaklines"   "true")
        ("breakanywhere" "true")
        ("breakautoindent" "true")
        ("tabsize"      "4")
        ("obeytabs"     "true")
        ("autogobble"   "true")))

;; ============================================================
;; 自定义语言映射：bun -> typescript
;; ============================================================
(after! ox-latex
  (add-to-list 'org-latex-minted-langs '(bun "typescript")))
