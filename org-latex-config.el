;;; org-latex-config.el --- Org-mode LaTeX 导出配置 -*- lexical-binding: t; -*-

;;; Commentary:
;; 这个文件包含所有 Org-mode 导出为 PDF 的配置
;; 包括编译器设置、LaTeX 类定义、代码高亮等

;;; Code:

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
\\renewcommand{\\thesection}{\\Roman{section}}
\\renewcommand{\\thesubsection}{\\thesection.\\Alph{subsection}}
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

(provide 'org-latex-config)
;;; org-latex-config.el ends here
