;;; org-latex-config.el --- Org-mode LaTeX 导出配置 -*- lexical-binding: t; -*-

;;; Commentary:
;; 这个文件包含所有 Org-mode 导出为 PDF 的配置
;; 包括编译器设置、LaTeX 类定义、代码高亮等

;;; Code:

(message ">>> org-latex-config.el is being loaded <<<")

;; Org → LaTeX 导出配置：封面 + 目录 + 代码高亮 + 书签
;; ============================================================

;; 禁用 Org-mode 默认包加载，避免与自定义模板冲突
;; 说明：我们在自定义 LaTeX 类中已经加载了所有需要的包
(setq org-latex-default-packages-alist nil)  ; 禁用默认包
(setq org-latex-packages-alist nil)          ; 清空额外包列表

;; PDF 编译命令：使用 XeLaTeX 支持中文和现代字体
;; -shell-escape: 允许 minted 调用 Pygments 进行代码高亮
;; 编译两次以生成正确的目录和交叉引用
(setq org-latex-pdf-process
      '("xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"
        "xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"))

;; ============================================================
;; 依赖检查：确保必需的工具已安装
;; ============================================================
(defun my/check-latex-dependencies ()
  "检查 LaTeX 导出所需的依赖是否已安装"
  (let ((issues '()))
    ;; 检查 XeLaTeX
    (unless (executable-find "xelatex")
      (push "XeLaTeX 未找到。请安装 TeX Live: sudo pacman -S texlive-core" issues))
    
    ;; 检查 Pygments（minted 需要）
    (unless (executable-find "pygmentize")
      (push "Pygments 未安装。代码高亮将不可用。\n  安装方法: pip install Pygments" issues))
    
    ;; 如果有问题，显示警告
    (when issues
      (display-warning 'org-latex
                       (format "发现 %d 个依赖问题:\n\n%s\n\n提示: 如果不需要代码高亮，可以忽略 Pygments 警告。"
                               (length issues)
                               (mapconcat 'identity issues "\n\n"))
                       :warning))))

;; 在 org-mode 加载后检查依赖
(with-eval-after-load 'org
  (my/check-latex-dependencies))

;; ============================================================
;; Org-mode LaTeX 导出配置
;; ============================================================
(with-eval-after-load 'ox-latex
  ;; 禁用 Org-mode 默认包加载，避免与自定义模板冲突
  ;; 说明：我们在自定义 LaTeX 类中已经加载了所有需要的包
  (setq org-latex-default-packages-alist nil)  ; 禁用默认包
  (setq org-latex-packages-alist nil)          ; 清空额外包列表
  
  ;; 定义自定义 LaTeX 类
  ;; 使用 add-to-list 而不是 setq，保留其他可能的 LaTeX 类
  (add-to-list 'org-latex-classes
        '("article"
           "\\documentclass[12pt]{scrartcl}

% ---- hyperref 选项配置（避免与 Org mode 冲突） ----
\\PassOptionsToPackage{colorlinks=true,linkcolor=blue!70,urlcolor=blue!70,citecolor=green!60,pdfborder={0 0 0},bookmarksnumbered,bookmarksopen}{hyperref}

% ---- 超链接美化：添加下划线和悬停效果 ----
\\usepackage{soul}  % 用于文字装饰
\\usepackage[normalem]{ulem}  % 用于下划线（normalem保持\\emph为斜体）

% 自定义超链接样式：带下划线的彩色链接
\\makeatletter
\\newcommand{\\styledurl}[1]{%
  \\href{#1}{\\textcolor{blue!70}{\\\\uline{#1}}}%
}
\\makeatother

% ---- 基础宏包 ----
\\usepackage[UTF8,scheme=chinese]{ctex}     % 中文支持，UTF8 编码，中文排版方案

% 强制设置中文环境和名称
\\ctexset{
  contentsname = {目录},
  listfigurename = {插图目录},
  listtablename = {表格目录},
  figurename = {图},
  tablename = {表},
  abstractname = {摘要},
  indexname = {索引},
  appendixname = {附录},
  proofname = {证明},
  bibname = {参考文献}
}

% ---- 中文标点优化 ----
\\xeCJKsetup{
  PunctStyle = quanjiao,
  CheckSingle = true,
  CJKecglue = {\\hskip 0.15em plus 0.05em minus 0.05em},
}

\\usepackage{fontawesome5}
\\usepackage{amsmath,amsfonts,amssymb}
\\usepackage[table]{xcolor}  % 一次性加载 xcolor 并启用 table 选项
\\usepackage{geometry}
\\geometry{top=0.8in,bottom=0.8in,left=0.8in,right=0.8in}

% ---- 页眉页脚高度设置 ----
% 说明：KOMA-Script 需要显式设置 headheight 以避免溢出警告
\\setlength{\\headheight}{1.5\\baselineskip}
\\setlength{\\footskip}{2\\baselineskip}

% ---- 段落格式：西式排版（段间距，无缩进） ----
% 说明：中文传统排版使用首行缩进，西式排版使用段间距
% 当前配置为西式。如需中式，改为：\\setlength{\\parskip}{0pt} 和 \\setlength{\\parindent}{2em}
\\setlength{\\parskip}{0.6em}
\\setlength{\\parindent}{0pt}

% 中文文档行距优化
\\linespread{1.3}
\\selectfont

% ---- PDF 元数据语言设置 ----
% 说明：设置 PDF 文档语言为中文，影响 PDF 阅读器的文本提取和屏幕阅读器
\\hypersetup{
  pdflang={Chinese}
}

% ---- 字体配置 ----
% 说明：ctex 在 XeLaTeX 下会自动加载 fontspec，现在可以安全地设置字体

% 西文正文字体（衬线）
\\setmainfont{DejaVu Serif}

% 西文无衬线字体
\\setsansfont{DejaVu Sans}

% 等宽字体（用于代码）
\\setmonofont{DejaVu Sans Mono}

% 中文字体配置 - 显式配置粗体变体以确保粗体正常显示
\\setCJKmainfont{Noto Serif CJK SC}[
  BoldFont={Noto Serif CJK SC Bold},
  ItalicFont={Noto Serif CJK SC},
  BoldItalicFont={Noto Serif CJK SC Bold}
]
\\setCJKsansfont{Noto Sans CJK SC}[
  BoldFont={Noto Sans CJK SC Bold}
]
\\setCJKmonofont{Noto Sans Mono CJK SC}[
  BoldFont={Noto Sans Mono CJK SC Bold}
]

% ---- 页眉页脚 (scrlayer-scrpage) ----
\\usepackage{scrlayer-scrpage}
\\setkomafont{pageheadfoot}{\\normalfont\\small\\color{gray}}
\\setkomafont{pagenumber}{\\normalfont\\small}

% ---- latex绘图 ----
% ---- \\usepackage{smartdiagram}
% ---- \\usepackage{dtklogos}
\\usepackage{tikz}
\\usepackage{pgf-pie}


% ---- 表格美化 ----
\\usepackage{booktabs}
\\usepackage{array}
\\usepackage{tabularx}
\\usepackage{longtable}
\\usepackage{multirow}
\\usepackage{makecell}
\\usepackage{pdflscape}
% 注意：xcolor[table] 已在前面加载，此处不再重复

% 基础表格样式
\\renewcommand{\\arraystretch}{1.25}                    % 行高拉伸
\\renewcommand{\\tabularxcolumn}[1]{>{\\small}m{#1}}   % X列基础定义

% ============================================================
% 自动换行列类型定义（解决内容溢出问题）
% ============================================================
% 基于tabularx的X列，自动分配宽度并支持换行
\\newcolumntype{L}{>{\\raggedright\\arraybackslash}X}   % 左对齐，自动换行
\\newcolumntype{C}{>{\\centering\\arraybackslash}X}     % 居中，自动换行
\\newcolumntype{R}{>{\\raggedleft\\arraybackslash}X}    % 右对齐，自动换行
\\newcolumntype{Y}{>{\\centering\\arraybackslash}X}     % 向后兼容（同C）

% 固定宽度换行列（需要时使用）
\\newcolumntype{P}[1]{>{\\raggedright\\arraybackslash}p{#1}}  % 左对齐，固定宽度
\\newcolumntype{M}[1]{>{\\centering\\arraybackslash}m{#1}}    % 居中，固定宽度
\\newcolumntype{B}[1]{>{\\raggedleft\\arraybackslash}b{#1}}   % 右对齐，固定宽度

% 表格颜色定义
\\definecolor{HeaderGray}{rgb}{0.9,0.9,0.9}
\\newcommand{\\grayhead}{\\rowcolor{HeaderGray}}
\\rowcolors{2}{gray!5}{white}

% prettytable环境：自动美化表格
\\newenvironment{prettytable}[1][]{
  \\rowcolors{2}{gray!5}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\tabularx{\\linewidth}{#1}
}{\\endtabularx}

% ---- 预设表格样式 ----
\\newenvironment{table3lcc}{
  \\rowcolors{2}{gray!5}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\tabularx{\\linewidth}{Lcc}
}{\\endtabularx}

\\newenvironment{table2ll}{
  \\rowcolors{2}{gray!5}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\tabularx{\\linewidth}{LL}
}{\\endtabularx}

\\newenvironment{table4clcc}{
  \\rowcolors{2}{gray!5}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\tabularx{\\linewidth}{clLcc}
}{\\endtabularx}

\\newenvironment{widetable}[1]{
  \\rowcolors{2}{gray!5}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\tabularx{\\linewidth}{#1}
}{\\endtabularx}

% ============================================================
% 使用说明（注释）
% ============================================================
% 在org-mode中使用：
% #+ATTR_LATEX: :environment tabularx :width \\linewidth :align LCC
% | 长文本列 | 短列 | 短列 |
%
% 列类型说明：
% L = 左对齐+自动换行    适用于：描述、长文本
% C = 居中+自动换行      适用于：标题、需要居中的长文本
% R = 右对齐+自动换行    适用于：数字、金额
% l/c/r = 不换行         适用于：确定很短的内容
% ============================================================

% ---- URL 和长单词自动断行配置 ----
\\usepackage{url}
\\def\\UrlBreaks{\\do\\\\/\\\\do-\\\\do.\\\\do=\\\\do?\\\\do&\\\\do_\\\\do\\\\%\\\\do\\\\a\\\\do\\\\b\\\\do\\\\c\\\\do\\\\d\\\\do\\\\e\\\\do\\\\f\\\\do\\\\g\\\\do\\\\h\\\\do\\\\i\\\\do\\\\j\\\\do\\\\k\\\\do\\\\l\\\\do\\\\m\\\\do\\\\n\\\\do\\\\o\\\\do\\\\p\\\\do\\\\q\\\\do\\\\r\\\\do\\\\s\\\\do\\\\t\\\\do\\\\u\\\\do\\\\v\\\\do\\\\w\\\\do\\\\x\\\\do\\\\y\\\\do\\\\z\\\\do\\\\A\\\\do\\\\B\\\\do\\\\C\\\\do\\\\D\\\\do\\\\E\\\\do\\\\F\\\\do\\\\G\\\\do\\\\H\\\\do\\\\I\\\\do\\\\J\\\\do\\\\K\\\\do\\\\L\\\\do\\\\M\\\\do\\\\N\\\\do\\\\O\\\\do\\\\P\\\\do\\\\Q\\\\do\\\\R\\\\do\\\\S\\\\do\\\\T\\\\do\\\\U\\\\do\\\\V\\\\do\\\\W\\\\do\\\\X\\\\do\\\\Y\\\\do\\\\Z}
\\usepackage[none]{hyphenat}
\\sloppy

% ---- 封面设计：全页背景图 + 底部黑色方框 ----
\\usepackage{graphicx}
\\usepackage{eso-pic}  % 用于添加背景图片
\\usetikzlibrary{calc}

\\makeatletter
\\newcommand{\\makecover}{%
  \\begin{titlepage}
    \\thispagestyle{empty}
    \\newgeometry{margin=0pt}
    
    % 背景图片（铺满整页）
    \\begin{tikzpicture}[remember picture,overlay]
      % 检查封面图片是否存在
      % 支持的图片格式：cover.jpg, cover.png, cover.pdf
      % 按优先级检查：jpg > png > pdf，如果都不存在则使用渐变色背景
      \\IfFileExists{./cover.jpg}{
        \\node[inner sep=0pt] at (current page.center) {
          \\includegraphics[width=\\paperwidth,height=\\paperheight]{./cover.jpg}
        };
      }{
        \\IfFileExists{./cover.png}{
          \\node[inner sep=0pt] at (current page.center) {
            \\includegraphics[width=\\paperwidth,height=\\paperheight]{./cover.png}
          };
        }{
          \\IfFileExists{./cover.pdf}{
            \\node[inner sep=0pt] at (current page.center) {
              \\includegraphics[width=\\paperwidth,height=\\paperheight]{./cover.pdf}
            };
          }{
            % 如果没有封面图片，使用渐变色背景
            \\shade[top color=blue!30,bottom color=blue!60] 
              (current page.south west) rectangle (current page.north east);
            \\typeout{Info: No cover image found (cover.jpg/png/pdf), using gradient background}
          }
        }
      }
      
      % 底部黑色方框（高度为页面的 1/5）
      \\fill[black,opacity=0.85] 
        (current page.south west) rectangle 
        ($(current page.south east)+(0,0.2\\paperheight)$);
      
      % 标题（白色，位于黑色框内）
      \\node[
        text=white,
        text width=0.85\\paperwidth,
        align=center,
        font=\\fontsize{32}{38}\\selectfont\\bfseries
      ] at ($(current page.south)+(0,0.13\\paperheight)$) {
        \\@title
      };
      
      % 作者（白色，位于标题下方）
      \\node[
        text=white,
        font=\\fontsize{16}{20}\\selectfont
      ] at ($(current page.south)+(0,0.07\\paperheight)$) {
        \\@author
      };
      
      % 日期（白色，位于作者下方）
      \\node[
        text=white!80,
        font=\\fontsize{11}{13}\\selectfont
      ] at ($(current page.south)+(0,0.03\\paperheight)$) {
        \\@date
      };
    \\end{tikzpicture}
    
    \\restoregeometry
  \\end{titlepage}
}
\\makeatother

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
  before upper={\\textcolor{noteleft}{\\faIcon{thumbtack}}~\\textbf{Note:~}}
}
% ===================================================================

% ===================================================================
% ===  给 #+begin_warning … #+end_warning 做样式（橙色警告框）  ===
% ===================================================================
\\definecolor{warningbg}{RGB}{255,243,224}   % 淡橙背景
\\definecolor{warningleft}{RGB}{255,152,0}   % 橙色左边条

\\newtcolorbox{warning}{
  enhanced,
  breakable,
  left       = 1em,
  right      = 1em,
  top        = 0.8em,
  bottom     = 0.8em,
  boxrule    = 0pt,
  frame hidden,
  colback    = warningbg,
  borderline west={4pt}{0pt}{warningleft},
  sharpish corners,
  before upper={\\textcolor{warningleft}{\\faIcon{exclamation-triangle}}~\\textbf{Warning:~}}
}
% ===================================================================

% ===================================================================
% ===  给 #+begin_danger … #+end_danger 做样式（红色危险框）    ===
% ===================================================================
\\definecolor{dangerbg}{RGB}{255,235,238}    % 淡红背景
\\definecolor{dangerleft}{RGB}{244,67,54}    % 红色左边条

\\newtcolorbox{danger}{
  enhanced,
  breakable,
  left       = 1em,
  right      = 1em,
  top        = 0.8em,
  bottom     = 0.8em,
  boxrule    = 0pt,
  frame hidden,
  colback    = dangerbg,
  borderline west={4pt}{0pt}{dangerleft},
  sharpish corners,
  before upper={\\textcolor{dangerleft}{\\faIcon{times-circle}}~\\textbf{Danger:~}}
}
% ===================================================================

% ===================================================================
% ===  给 #+begin_success … #+end_success 做样式（绿色成功框）  ===
% ===================================================================
\\definecolor{successbg}{RGB}{232,245,233}   % 淡绿背景
\\definecolor{successleft}{RGB}{76,175,80}   % 绿色左边条

\\newtcolorbox{success}{
  enhanced,
  breakable,
  left       = 1em,
  right      = 1em,
  top        = 0.8em,
  bottom     = 0.8em,
  boxrule    = 0pt,
  frame hidden,
  colback    = successbg,
  borderline west={4pt}{0pt}{successleft},
  sharpish corners,
  before upper={\\textcolor{successleft}{\\faIcon{check-circle}}~\\textbf{Success:~}}
}
% ===================================================================

% ===================================================================
% ===  给 #+begin_tip … #+end_tip 做样式（紫色提示框）          ===
% ===================================================================
\\definecolor{tipbg}{RGB}{243,229,245}       % 淡紫背景
\\definecolor{tipleft}{RGB}{156,39,176}      % 紫色左边条

\\newtcolorbox{tip}{
  enhanced,
  breakable,
  left       = 1em,
  right      = 1em,
  top        = 0.8em,
  bottom     = 0.8em,
  boxrule    = 0pt,
  frame hidden,
  colback    = tipbg,
  borderline west={4pt}{0pt}{tipleft},
  sharpish corners,
  before upper={\\textcolor{tipleft}{\\faIcon{lightbulb}}~\\textbf{Tip:~}}
}
% ===================================================================

% ===================================================================
% ===  给 #+begin_important … #+end_important 做样式（青色重要框）===
% ===================================================================
\\definecolor{importantbg}{RGB}{224,247,250} % 淡青背景
\\definecolor{importantleft}{RGB}{0,188,212} % 青色左边条

\\newtcolorbox{important}{
  enhanced,
  breakable,
  left       = 1em,
  right      = 1em,
  top        = 0.8em,
  bottom     = 0.8em,
  boxrule    = 0pt,
  frame hidden,
  colback    = importantbg,
  borderline west={4pt}{0pt}{importantleft},
  sharpish corners,
  before upper={\\textcolor{importantleft}{\\faIcon{star}}~\\textbf{Important:~}}
}
% ===================================================================

% ===================================================================
% ===  自定义列表样式：美化无序列表和有序列表                      ===
% ===================================================================
\\usepackage{enumitem}

% 无序列表：使用彩色图标
\\setlist[itemize,1]{
  label={\\textcolor{blue!70}{\\faIcon{circle}}},
  leftmargin=2em,
  itemsep=0.3em,
  parsep=0.2em
}
\\setlist[itemize,2]{
  label={\\textcolor{blue!50}{\\faIcon{angle-right}}},
  leftmargin=2.5em,
  itemsep=0.2em
}
\\setlist[itemize,3]{
  label={\\textcolor{blue!30}{\\faIcon{minus}}},
  leftmargin=3em,
  itemsep=0.2em
}

% 有序列表：美化编号样式
\\setlist[enumerate,1]{
  label={\\textcolor{blue!70}{\\arabic*.}},
  leftmargin=2em,
  itemsep=0.3em,
  parsep=0.2em
}
\\setlist[enumerate,2]{
  label={\\textcolor{blue!50}{(\\alph*)}},
  leftmargin=2.5em,
  itemsep=0.2em
}
\\setlist[enumerate,3]{
  label={\\textcolor{blue!30}{\\roman*.}},
  leftmargin=3em,
  itemsep=0.2em
}

% 描述列表：加粗标签
\\setlist[description]{
  font=\\bfseries\\color{blue!70},
  leftmargin=2em,
  itemsep=0.3em
}
% ===================================================================

% ===================================================================
% ===  图片和表格标题美化：添加编号和样式                          ===
% ===================================================================
% 注意：caption 和 subcaption 包已移到 hyperref 之后加载（见文件末尾）
% 这里仅保留配置代码，包加载在 hyperref 之后

% 图片标题样式
\\DeclareCaptionFormat{figureformat}{%
  \\colorbox{blue!10}{%
    \\parbox{\\dimexpr\\linewidth-2\\fboxsep\\relax}{%
      \\centering\\small#1#2#3%
    }%
  }%
}

\\captionsetup[figure]{
  format=figureformat,
  labelfont={bf,color=blue!70},
  textfont={it,color=black!80},
  labelsep=period,
  justification=centering,
  skip=10pt
}

% 表格标题样式
\\DeclareCaptionFormat{tableformat}{%
  \\colorbox{gray!10}{%
    \\parbox{\\dimexpr\\linewidth-2\\fboxsep\\relax}{%
      \\centering\\small#1#2#3%
    }%
  }%
}

\\captionsetup[table]{
  format=tableformat,
  labelfont={bf,color=gray!70},
  textfont={it,color=black!80},
  labelsep=period,
  justification=centering,
  skip=10pt,
  position=top
}
% ===================================================================

% ===================================================================
% ===  代码块主题：提供多种配色方案（在 minted 包加载后设置）     ===
% ===================================================================
% 注意：此部分已移到 minted 包加载之后
% ===================================================================

% ===================================================================
% ===  页面装饰：添加页眉装饰线和页脚装饰                          ===
% ===================================================================
% 页眉装饰线（已在 scrlayer-scrpage 中配置）
\\KOMAoptions{headsepline=true}
\\setkomafont{headsepline}{\\color{blue!30}}

% 页脚装饰线
\\KOMAoptions{footsepline=false}

% 页眉页脚文字颜色
\\setkomafont{pageheadfoot}{\\normalfont\\small\\color{gray!70}}
\\setkomafont{pagenumber}{\\normalfont\\small\\color{blue!70}}
% ===================================================================

% ===================================================================
% ===  脚注美化：自定义脚注样式和编号                              ===
% ===================================================================
\\usepackage[bottom,hang]{footmisc}

% 脚注编号样式：使用彩色圆圈
\\renewcommand{\\thefootnote}{\\textcolor{blue!70}{\\arabic{footnote}}}

% 脚注文字样式：小字体，灰色
\\renewcommand{\\footnotelayout}{\\color{gray!80}\\footnotesize}

% 脚注分隔线样式
\\renewcommand{\\footnoterule}{%
  \\kern-3pt
  \\textcolor{blue!30}{\\hrule width 0.4\\columnwidth height 0.4pt}
  \\kern2.6pt
}

% 脚注悬挂缩进
\\setlength{\\footnotemargin}{1em}
% ===================================================================

% ===================================================================
% ===  数学公式美化：定理环境和公式样式                            ===
% ===================================================================
\\usepackage{amsthm}

% 定义定理环境样式（使用 amsthm 的简单方式，不需要 thmtools）
\\newtheoremstyle{mytheoremstyle}
  {1em}                    % 上方间距
  {1em}                    % 下方间距
  {\\normalfont}           % 正文字体
  {}                       % 缩进
  {\\bfseries\\color{blue!70}} % 标题字体
  {:}                      % 标题后标点
  {0.5em}                  % 标题后空格
  {}                       % 标题格式

\\newtheoremstyle{mydefinitionstyle}
  {1em}
  {1em}
  {\\normalfont}
  {}
  {\\bfseries\\color{green!70}}
  {:}
  {0.5em}
  {}

\\newtheoremstyle{myexamplestyle}
  {1em}
  {1em}
  {\\normalfont}
  {}
  {\\bfseries\\color{orange!70}}
  {:}
  {0.5em}
  {}

% 应用样式并定义定理环境
\\theoremstyle{mytheoremstyle}
\\newtheorem{theorem}{定理}[section]
\\newtheorem{lemma}[theorem]{引理}
\\newtheorem{corollary}[theorem]{推论}

\\theoremstyle{mydefinitionstyle}
\\newtheorem{definition}[theorem]{定义}

\\theoremstyle{myexamplestyle}
\\newtheorem{example}[theorem]{例子}
\\newtheorem{exercise}[theorem]{练习}

% 证明环境样式
\\renewcommand{\\qedsymbol}{\\textcolor{blue!70}{$\\blacksquare$}}
% ===================================================================

% ===================================================================
% ===  侧边栏注释：支持边注功能                                    ===
% ===================================================================
\\usepackage{marginnote}
\\usepackage{mparhack}

% 边注样式：小字体，灰色，右对齐
\\renewcommand*{\\marginfont}{\\footnotesize\\color{gray!70}\\raggedright}

% 边注宽度
\\setlength{\\marginparwidth}{3cm}
\\setlength{\\marginparsep}{1em}

% 自定义边注命令（带颜色框）
\\newcommand{\\sidenote}[1]{%
  \\marginpar{%
    \\begin{tcolorbox}[
      colback=blue!5,
      colframe=blue!30,
      boxrule=0.5pt,
      arc=2pt,
      left=3pt,
      right=3pt,
      top=3pt,
      bottom=3pt,
      fontupper=\\footnotesize\\color{gray!80}
    ]
    #1
    \\end{tcolorbox}
  }%
}
% ===================================================================

% ---- 代码高亮 ----
% 说明：minted 需要 Python 和 Pygments，编译时需要 -shell-escape 选项
% 如果编译速度慢，可以添加 cache=true 选项：\\usepackage[cache=true]{minted}
\\usepackage{minted}

% 代码块主题：默认使用 friendly（亮色）
\\usemintedstyle{friendly}
% 如果想使用暗色主题，取消下面的注释：
% \\usemintedstyle{monokai}
% 其他可选主题：vim, tango, autumn, rainbow_dash, etc.

\\renewcommand{\\theFancyVerbLine}{\\textcolor{gray!40}{\\scriptsize\\arabic{FancyVerbLine}}}
\\BeforeBeginEnvironment{minted}{%
  \\begin{tcolorbox}[colback=gray!4,colframe=gray!40,boxrule=0.4pt,arc=3pt,
                     drop shadow=black!15,left=6pt,right=6pt,top=6pt,bottom=6pt]}
\\AfterEndEnvironment{minted}{\\end{tcolorbox}}

% ---- 超链接支持（必须在大多数包之后加载） ----
% 说明：hyperref 应该在接近文档末尾的位置加载
\\usepackage{hyperref}

% ---- 图表标题包（必须在 hyperref 之后加载） ----
% 说明：caption 和 subcaption 在 hyperref 之后加载可避免潜在冲突
\\usepackage{caption}
\\usepackage{subcaption}

% ---- 标题格式设置（KOMA-Script 原生） ----
% 设置编号深度：只有 subsubsection 及以下有编号
\\setcounter{secnumdepth}{5}
\\setcounter{tocdepth}{3}

% ===================================================================
% ===  章节装饰：专家优化的视觉层次系统                              ===
% ===================================================================
% 说明：一级标题左侧竖条、二级标题方块、三级标题无装饰
% 字号：huge → LARGE → Large，颜色：black!90 → blue!85 → blue!60

% 一级和二级标题无编号，三级起有编号（连续编号，不重置）
\\renewcommand{\\thesection}{}
\\renewcommand{\\thesubsection}{}
\\renewcommand{\\thesubsubsection}{\\arabic{subsubsection}}
\\renewcommand{\\theparagraph}{\\thesubsubsection.\\arabic{paragraph}}
\\renewcommand{\\thesubparagraph}{\\theparagraph.\\arabic{subparagraph}}

% 一级标题：无编号，左侧蓝色竖条装饰
\\setkomafont{section}{\\sffamily\\bfseries\\huge\\color{black!90}}
\\RedeclareSectionCommand[
  beforeskip=2.5em,
  afterskip=1em,
  runin=false
]{section}

% 一级标题装饰：左侧蓝色竖条（CJK优化）
\\renewcommand{\\sectionlinesformat}[4]{%
  \\ifstr{#1}{section}{%
    \\llap{\\raisebox{-0.15em}{{\\color{blue!70}\\rule{3pt}{1.2em}}}\\hspace{0.5em}}%
    \\strut#3#4%
  }{%
    #3#4%
  }%
}

% 二级标题：无编号，蓝色方块装饰
\\setkomafont{subsection}{\\sffamily\\bfseries\\LARGE\\color{blue!85}}
\\RedeclareSectionCommand[
  beforeskip=1.8em,
  afterskip=0.7em
]{subsection}

% 二级标题装饰：蓝色方块（CJK优化）
\\renewcommand{\\subsectionformat}{%
  \\llap{\\raisebox{0.1em}{{\\color{blue!85}\\rule{0.6em}{0.6em}}}\\hspace{0.4em}}%
  \\strut%
}

% 三级标题：有编号，常规字重
\\setkomafont{subsubsection}{\\sffamily\\mdseries\\Large\\color{blue!60}}
\\RedeclareSectionCommand[
  beforeskip=1.2em,
  afterskip=0.5em
]{subsubsection}

% ---- 目录美化（KOMA-Script 原生） ----
\\setkomafont{sectionentry}{\\sffamily\\bfseries}
\\setkomafont{subsectionentry}{\\sffamily}
\\setkomafont{subsubsectionentry}{\\small}

% 目录标题居中（双重保险：在文档开始时再次设置）
\\AtBeginDocument{%
  \\renewcommand{\\contentsname}{目录}%
}
\\RedeclareSectionCommand[
  beforeskip=0pt,
  afterskip=1em,
  tocindent=0pt
]{section}

% 目录项间距
\\RedeclareSectionCommands[
  tocdynskip=0.8em
]{section}
\\RedeclareSectionCommands[
  tocdynskip=0.3em
]{subsection}
\\RedeclareSectionCommands[
  tocdynskip=0.2em
]{subsubsection}

% ---- 图片限制：高度不超过页面的 75% ----
\\setkeys{Gin}{width=\\linewidth,height=0.75\\textheight,keepaspectratio}

% ---- 重定义 maketitle 为自定义封面 ----
\\makeatletter
\\renewcommand{\\maketitle}{%
  \makecover%
  \pagenumbering{roman}%
  % 在标题设置后配置页眉页脚（添加宽度约束防止溢出）
  \clearpairofpagestyles%
  \ihead{\parbox[t]{0.4\textwidth}{\raggedright\leftmark}}%
  \chead{}%
  \ohead{\parbox[t]{0.4\textwidth}{\raggedleft\@title}}%
  \ifoot{\parbox[t]{0.3\textwidth}{\raggedright\@author}}%
  \cfoot{\pagemark}%
  \ofoot{\parbox[t]{0.3\textwidth}{\raggedleft\@date}}%
}
\\makeatother

% ---- 目录页样式：只显示页码，不显示页眉页脚 ----
\\AfterTOCHead{\\thispagestyle{plain}\\pagestyle{plain}}

% ---- 页码编号方案 ----
% 封面后使用罗马数字（i, ii, iii...）用于目录
% 正文开始时切换为阿拉伯数字（1, 2, 3...）
\\newcommand{\\mainmatter}{\\clearpage\\pagenumbering{arabic}\\pagestyle{scrheadings}}

% ---- 自动化 mainmatter：第一个 section 自动切换页码 ----
\\makeatletter
\\let\\oldsection\\section
\\renewcommand{\\section}{%
  \\@ifundefined{mainmattercalled}{%
    \\mainmatter%
    \\global\\let\\mainmattercalled\\relax%
  }{}%
  \\oldsection
}
\\makeatother"
           ("\\section{%s}" . "\\addsec{%s}")
           ("\\subsection{%s}" . "\\addsubsec{%s}")
           ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
           ("\\paragraph{%s}" . "\\paragraph*{%s}")
           ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))

  ;; ============================================================
  ;; Export filter: Convert *text* to \textbf{text} in lists
  ;; ============================================================
  (defun my/org-latex-bold-in-lists (text backend info)
    "Convert *text* to \\textbf{text} in LaTeX export."
    (when (org-export-derived-backend-p backend 'latex)
      (replace-regexp-in-string
       "\\*\\([^*]+\\)\\*"
       "\\\\textbf{\\1}"
       text)))

  (add-to-list 'org-export-filter-plain-list-functions
               'my/org-latex-bold-in-lists))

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
(with-eval-after-load 'ox-latex
  (add-to-list 'org-latex-minted-langs '(bun "typescript")))

(provide 'org-latex-config)
;;; org-latex-config.el ends here
