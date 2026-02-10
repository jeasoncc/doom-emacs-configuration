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
;; Org → LaTeX 导出配置：封面 + 目录 + 代码高亮 + 书签
;; ============================================================

(setq org-latex-pdf-process
      '("xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"
        "xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"))

(after! org
  (setq org-latex-classes
        '(("article"
           "\\documentclass[12pt]{article}

% ---- 基础宏包 ----
\\usepackage{ctex}
\\usepackage{emoji}          % Arch: texlive-emoji 已自带
\\usepackage{twemojis}
\\usepackage{fontawesome5}
\\usepackage{amsmath,amsfonts,amssymb}
\\usepackage{geometry}
\\geometry{top=0.8in,bottom=0.8in,left=0.8in,right=0.8in}
\\setlength{\\parskip}{0.6em}
\\setlength{\\parindent}{0pt}

% ---- 标题格式设置 ----
\\usepackage{titlesec}
\\usepackage{tocloft}

% 一级标题：无编号，有下划线，大字体
\\titleformat{\\section}
  {\\normalfont\\LARGE\\bfseries}
  {}
  {0em}
  {}
  [\\titlerule]

% 二级标题：无编号，无下划线，中等字体
\\titleformat{\\subsection}
  {\\normalfont\\Large\\bfseries}
  {}
  {0em}
  {}

% 三级标题：有编号，小字体
\\titleformat{\\subsubsection}
  {\\normalfont\\large\\bfseries}
  {\\thesubsubsection}
  {1em}
  {}

% 四级标题：有编号
\\titleformat{\\paragraph}[hang]
  {\\normalfont\\normalsize\\bfseries}
  {\\theparagraph}
  {1em}
  {}

% 五级标题：有编号
\\titleformat{\\subparagraph}[hang]
  {\\normalfont\\normalsize\\bfseries}
  {\\thesubparagraph}
  {1em}
  {}

% 标题编号设置（从3级开始编号）
\\setcounter{secnumdepth}{5}  % 设置编号深度到5级
\\setcounter{tocdepth}{3}     % 目录显示到3级

% 重新定义编号格式（从3级开始编号）
\\renewcommand{\\thesubsubsection}{\\arabic{subsubsection}}
\\renewcommand{\\theparagraph}{\\thesubsubsection.\\arabic{paragraph}}
\\renewcommand{\\thesubparagraph}{\\theparagraph.\\arabic{subparagraph}}

% 目录美化
\\renewcommand{\\cftsecfont}{\\bfseries\\large}
\\renewcommand{\\cftsecpagefont}{\\bfseries\\large}
\\renewcommand{\\cftsubsecfont}{\\normalsize}
\\renewcommand{\\cftsubsubsecfont}{\\small}
\\renewcommand{\\cftsecleader}{\\cftdotfill{\\cftdotsep}}
\\setlength{\\cftbeforesecskip}{0.5em}
\\setlength{\\cftbeforesubsecskip}{0.3em}
\\setlength{\\cftbeforesubsubsecskip}{0.2em}
\\renewcommand{\\contentsname}{\\LARGE\\bfseries 目录}

% ---- 字体 ----
\\usepackage{fontspec}
\\setmainfont{Hack Nerd Font}
\\renewcommand{\\ttfamily}{\\fontspec{Hack Nerd Font}}

% ---- latex绘图 ----
% ---- \\usepackage{smartdiagram}
% ---- \\usepackage{dtklogos}
\\usepackage{tikz}
\\usepackage{pgf-pie}


% ---- 表格美化 ----
\\usepackage{booktabs}
\\usepackage{array}
\\usepackage{tabularx}
\\usepackage{multirow}
\\usepackage{makecell}
\\usepackage{longtable}
\\usepackage[table]{xcolor}
\\usepackage{caption}

% 表格行高设置
\\renewcommand{\\arraystretch}{1.5}

% 表格列类型定义（确保表头和内容等宽）
\\renewcommand{\\tabularxcolumn}[1]{>{\\small}m{#1}}
\\newcolumntype{Y}{>{\\centering\\arraybackslash}X}
\\newcolumntype{L}[1]{>{\\raggedright\\arraybackslash}p{#1}}
\\newcolumntype{C}[1]{>{\\centering\\arraybackslash}p{#1}}
\\newcolumntype{R}[1]{>{\\raggedleft\\arraybackslash}p{#1}}

% 表格颜色定义
\\definecolor{HeaderGray}{rgb}{0.9,0.9,0.9}
\\newcommand{\\grayhead}{\\rowcolor{HeaderGray}}
\\rowcolors{2}{gray!5}{white}

% 表格标题样式
\\captionsetup[table]{
  position=top,
  labelfont=bf,
  textfont=it,
  skip=10pt
}

% 美化表格环境
\\newenvironment{prettytable}[1][]{
  \\rowcolors{2}{gray!5}{white}
  \\renewcommand{\\arraystretch}{1.5}
  \\tabularx{\\linewidth}{#1}
}{\\endtabularx}

% ---- 超链接 ----
\\usepackage[colorlinks=true,linkcolor=blue,urlcolor=blue,citecolor=blue,
            pdfborder={0 0 0},bookmarksnumbered,bookmarksopen]{hyperref}

% ---- 图片设置 ----
\\usepackage{graphicx}
\\usepackage{float}
\\usepackage{eso-pic}

% 限制图片最大高度为页面高度的 75%，保持宽高比
\\setkeys{Gin}{width=\\linewidth,height=0.75\\textheight,keepaspectratio}

% 图片标题样式
\\captionsetup[figure]{
  position=bottom,
  labelfont=bf,
  textfont=it,
  skip=10pt
}

% 封面命令：支持背景图片，标题/作者/日期在底部黑色方框中
\\newcommand{\\makecover}[3]{%
  \\begin{titlepage}
    % 背景图片或渐变色
    \\AddToShipoutPictureBG*{
      \\ifx\\relax#3\\relax
        % 如果没有提供背景图，使用渐变色背景
        \\begin{tikzpicture}[remember picture,overlay]
          \\fill[top color=blue!30, bottom color=blue!60] 
            (current page.south west) rectangle (current page.north east);
        \\end{tikzpicture}
      \\else
        % 使用提供的背景图
        \\includegraphics[width=\\paperwidth,height=\\paperheight]{#3}
      \\fi
    }
    
    % 底部黑色方框（高度为页面的 1/5）
    \\AddToShipoutPictureBG*{
      \\AtPageLowerLeft{
        \\begin{tikzpicture}
          \\fill[black,opacity=0.8] 
            (0,0) rectangle (\\paperwidth,0.2\\paperheight);
        \\end{tikzpicture}
      }
    }
    
    % 标题、作者、日期（放在黑色方框内）
    \\null
    \\vfill
    \\begin{center}
      \\color{white}
      {\\Huge\\bfseries #1\\par}
      \\vspace{1cm}
      {\\Large #2\\par}
      \\vspace{0.5cm}
      {\\large \\today\\par}
    \\end{center}
    \\vspace{0.1\\paperheight}
  \\end{titlepage}
  \\clearpage
}

% ===================================================================
% ===  以 下 是 给 quote 块 加 样 式 （begin_quote / end_quote） ===
% ===================================================================
\\usepackage{tcolorbox}   % 彩色盒子
\\tcbuselibrary{breakable,skins}
\\definecolor{quoteleft}{RGB}{66,133,244} % Google 蓝
\\definecolor{quotefill}{RGB}{245,247,250} % 极淡灰蓝背景

% 重定义 quote 环境：左侧 4 pt 彩条 + 圆角 + 内边距
\\renewenvironment{quote}{
  \\par\\vspace{0.5em}
  \\begin{tcolorbox}[
    enhanced,
    breakable,
    left      = 1em,
    right     = 1em,
    top       = 0.8em,
    bottom    = 0.8em,
    boxrule   = 0pt,
    frame hidden,
    borderline west={4pt}{0pt}{quoteleft},
    colback   = quotefill,
    sharpish corners,
    before skip=0.5em,
    after skip=0.5em
  ]
}{
  \\end{tcolorbox}
  \\par
}
% ===================================================================

% ===================================================================
% ===  给 #+begin_info … #+end_info 做样式（图标+圆角+背景）     ===
% ===================================================================
% 前面已 \\usepackage{tcolorbox}，这里不再重复
\\definecolor{infobg}{RGB}{232,244,253}   % 淡蓝背景
\\definecolor{infoleft}{RGB}{66,133,244}  % Google 蓝左边条

% 注意：下面整段是 Elisp 字符串，所以所有反斜杠都要双写！
\\newtcolorbox{info}{
  enhanced,
  breakable,
  left       = 1em,
  right      = 1em,
  top        = 0.8em,
  bottom     = 0.8em,
  boxrule    = 0pt,
  frame hidden,
  colback    = infobg,
  borderline west={4pt}{0pt}{infoleft},
  sharpish corners,
  before upper={\\textcolor{infoleft}{\\faIcon{info-circle}}\\hspace{0.5em}}
}
% ===================================================================

% ===================================================================
% ===  给 #+begin_note … #+end_note 做样式（灰条+淡黄+圆角）    ===
% ===================================================================
\\definecolor{notebg}{RGB}{255,249,230}   % 淡黄背景
\\definecolor{noteleft}{RGB}{128,128,128} % 灰色左边条

\\newtcolorbox{note}{
  enhanced,
  breakable,
  left       = 1em,
  right      = 1em,
  top        = 0.8em,
  bottom     = 0.8em,
  boxrule    = 0pt,
  frame hidden,
  colback    = notebg,
  borderline west={4pt}{0pt}{noteleft},
  sharpish corners,
  before upper={\\textcolor{noteleft1}{\\faIcon{thumbtack}}~\\textbf{Note:~}}
}
% ===================================================================

% 多选 checkbox：牛仔蓝条 + 淡蓝底 + 方块勾选

% ---- 代码高亮 ----
\\usepackage{minted}
\\usepackage[skins]{tcolorbox}
\\renewcommand{\\theFancyVerbLine}{\\textcolor{gray!40}{\\scriptsize\\arabic{FancyVerbLine}}}
\\BeforeBeginEnvironment{minted}{%
  \\begin{tcolorbox}[colback=gray!4,colframe=gray!40,boxrule=0.4pt,arc=3pt,
                     drop shadow=black!15,left=6pt,right=6pt,top=6pt,bottom=6pt]}
\\AfterEndEnvironment{minted}{\\end{tcolorbox}}

% ---- 文档信息 ----
\\title{\\thetitle}
\\author{\\theauthor}
\\date{\\today}

\\begin{document}
% 调用封面命令：\\makecover{标题}{作者}{背景图片路径}
% 如果不需要背景图片，第三个参数留空
\\makecover{\\thetitle}{\\theauthor}{}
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
(setq org-latex-src-block-backend 'minted)
(setq org-latex-minted-options
      '(("framesep"     "3mm")
        ("rulecolor"    "\\color{gray!50}")
        ("bgcolor"      "gray!4")
        ("xleftmargin"  "1.4em")
        ("xrightmargin" "1.4em")
        ("baselinestretch" "1.1")
        ;; ("framesep"      "10pt")             ; 内边距（上下左右一起）
        ;; ("frameshape"    "{10pt}{10pt}{10pt}{10pt}") ; 四个圆角半径
;;         ;; 字体
;;         ("fontsize"     "\\footnotesize")
        ("fontfamily"   "tt")
;;         ;; 行号
        ("linenos"      "true")
        ;; ("numbersep"    "1em")
        ("firstnumber"  "1")
;;         ;; 其他效果
        ("breaklines"   "true")
        ("breakanywhere" "true")
        ("highlightcolor"  "none")
        ("breakautoindent" "true")
        ("tabsize"      "4")
        ("obeytabs"     "true")
        ("autogobble"   "true")))

;; ============================================================
;; 自定义语言映射：bun -> typescript
;; ============================================================
(after! ox-latex
  (add-to-list 'org-latex-minted-langs '(bun "typescript")))

;; ============================================================
;; 加载 Org LaTeX 导出配置
;; ============================================================
(load! "org-latex-config")
