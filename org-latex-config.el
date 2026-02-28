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
;; 编译流程：xelatex → biber → xelatex × 2（生成正确的目录、交叉引用和参考文献）
(setq org-latex-pdf-process
      '("xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"
        "biber %b"
        "xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"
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
\\PassOptionsToPackage{colorlinks=true,linkcolor=ThemePrimary,urlcolor=ThemeSecondary,citecolor=ThemeAccent,pdfborder={0 0 0},bookmarksnumbered,bookmarksopen}{hyperref}

% ---- 超链接美化：添加下划线和悬停效果 ----
\\usepackage{soul}  % 用于文字装饰
\\usepackage[normalem]{ulem}  % 用于下划线（normalem保持\\emph为斜体）

% 自定义超链接样式：带下划线的彩色链接
\\makeatletter
\\newcommand{\\styledurl}[1]{%
  \\href{#1}{\\textcolor{ThemePrimary}{\\\\uline{#1}}}%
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

\\usepackage{fontawesome5}
\\usepackage{amsmath,amsfonts,amssymb}
\\usepackage[table]{xcolor}  % 一次性加载 xcolor 并启用 table 选项

% ============================================================
% 主题颜色变量系统
% ============================================================
% 默认值（ocean 主题），通过 Elisp 注入 \\renewcommand 覆盖
\\definecolor{ThemePrimary}{HTML}{1B3A5C}       % 深海蓝 - 一级标题、链接
\\definecolor{ThemeSecondary}{HTML}{2E6B9E}      % 皇家蓝 - 二级标题、列表图标
\\definecolor{ThemeAccent}{HTML}{D4A843}         % 金色 - 强调色、页码
\\definecolor{ThemeTertiary}{HTML}{4A90B8}       % 天蓝 - 三级标题
\\definecolor{ThemeBg}{HTML}{F8F9FA}             % 极淡灰 - 代码块/表格背景
\\definecolor{ThemeHeaderBg}{HTML}{E8EDF2}       % 淡蓝灰 - 表头背景
\\definecolor{ThemeQuoteBorder}{HTML}{2E6B9E}    % 引用框左边条
\\definecolor{ThemeText}{HTML}{1A1A2E}           % 深墨色 - 正文
\\definecolor{ThemeSubtle}{HTML}{6B7B8D}         % 灰蓝 - 页眉页脚
\\definecolor{ThemeCoverA}{HTML}{0D1B2A}         % 封面渐变起始（深）
\\definecolor{ThemeCoverB}{HTML}{1B3A5C}         % 封面渐变结束（浅）
\\definecolor{ThemeHeadRule}{HTML}{D4A843}        % 页眉装饰线
\\definecolor{ThemeFootnote}{HTML}{2E6B9E}       % 脚注颜色
\\definecolor{ThemeTableStripe}{HTML}{F0F4F8}    % 表格斑马纹
% ============================================================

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
\\usepackage{xltabular}  % longtable + tabularx 结合体：跨页 + 自动换行
\\usepackage{multirow}
\\usepackage{makecell}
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

% 表格颜色定义（使用主题变量）
\\newcommand{\\grayhead}{\\rowcolor{ThemeHeaderBg}}
\\rowcolors{2}{ThemeTableStripe}{white}

% prettytable环境：自动美化表格
\\newenvironment{prettytable}[1][]{
  \\rowcolors{2}{ThemeTableStripe}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\tabularx{\\linewidth}{#1}
}{\\endtabularx}

% xltabular 跨页表格环境：支持自动换行 + 跨页 + 表头重复
\\newenvironment{longtabularx}[1]{
  \\rowcolors{2}{ThemeTableStripe}{white}
  \\renewcommand{\\arraystretch}{1.25}
  \\xltabular{\\linewidth}{#1}
}{\\endxltabular}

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

% ---- 封面设计：全页背景图 + 半透明渐变遮罩 + 装饰线 ----
\\usepackage{graphicx}
\\usepackage{eso-pic}  % 用于添加背景图片
\\usetikzlibrary{calc,fadings}

\\makeatletter
\\newcommand{\\makecover}{%
  \\begin{titlepage}
    \\thispagestyle{empty}
    \\newgeometry{margin=0pt}
    
    \\begin{tikzpicture}[remember picture,overlay]
      % === 背景层 ===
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
            % 无封面图片时：主题色渐变背景 + 装饰图案
            \\shade[top color=ThemeCoverB,bottom color=ThemeCoverA]
              (current page.south west) rectangle (current page.north east);
            % 装饰圆形（半透明）
            \\fill[white,opacity=0.03] 
              ($(current page.north east)+(-5cm,-4cm)$) circle (8cm);
            \\fill[white,opacity=0.02] 
              ($(current page.south west)+(3cm,6cm)$) circle (6cm);
            \\fill[white,opacity=0.04] 
              ($(current page.center)+(7cm,2cm)$) circle (4cm);
            \\typeout{Info: No cover image found (cover.jpg/png/pdf), using gradient background}
          }
        }
      }
      
      % === 底部渐变遮罩（从透明到深色） ===
      \\shade[top color=black!0,bottom color=black!90]
        (current page.south west) rectangle
        ($(current page.south east)+(0,0.38\\paperheight)$);
      
      % === 顶部轻微暗角 ===
      \\shade[bottom color=black!0,top color=black!30]
        ($(current page.north west)+(0,-0.08\\paperheight)$) rectangle
        (current page.north east);
      
      % === 装饰线（主题强调色） ===
      \\fill[ThemeAccent]
        ($(current page.south west)+(0,0.28\\paperheight)$) rectangle
        ($(current page.south west)+(\\paperwidth,0.28\\paperheight+2pt)$);
      
      % === 标题区域 ===
      \\node[
        text=white,
        text width=0.82\\paperwidth,
        align=center,
        font=\\fontsize{34}{42}\\selectfont\\sffamily\\bfseries
      ] at ($(current page.south)+(0,0.20\\paperheight)$) {
        \\@title
      };
      
      % === 副标题装饰线 ===
      \\fill[ThemeAccent,opacity=0.8]
        ($(current page.south)+(-4cm,0.155\\paperheight)$) rectangle
        ($(current page.south)+(4cm,0.155\\paperheight+1pt)$);
      
      % === 作者 ===
      \\node[
        text=white,
        font=\\fontsize{16}{22}\\selectfont\\sffamily
      ] at ($(current page.south)+(0,0.11\\paperheight)$) {
        \\@author
      };
      
      % === 日期 ===
      \\node[
        text=white!70,
        font=\\fontsize{11}{14}\\selectfont\\sffamily
      ] at ($(current page.south)+(0,0.06\\paperheight)$) {
        \\@date
      };
      
      % === 底部装饰条 ===
      \\fill[ThemeAccent]
        (current page.south west) rectangle
        ($(current page.south east)+(0,3pt)$);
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
\\definecolor{quoteleft}{named}{ThemeSecondary} % 主题色引用边条
\\definecolor{quotefill}{HTML}{F5F7FA} % 极淡灰蓝背景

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

% 无序列表：使用主题色图标
\\setlist[itemize,1]{
  label={\\textcolor{ThemePrimary}{\\faIcon{circle}}},
  leftmargin=2em,
  itemsep=0.3em,
  parsep=0.2em
}
\\setlist[itemize,2]{
  label={\\textcolor{ThemeSecondary}{\\faIcon{angle-right}}},
  leftmargin=2.5em,
  itemsep=0.2em
}
\\setlist[itemize,3]{
  label={\\textcolor{ThemeTertiary}{\\faIcon{minus}}},
  leftmargin=3em,
  itemsep=0.2em
}

% 有序列表：美化编号样式
\\setlist[enumerate,1]{
  label={\\textcolor{ThemePrimary}{\\arabic*.}},
  leftmargin=2em,
  itemsep=0.3em,
  parsep=0.2em
}
\\setlist[enumerate,2]{
  label={\\textcolor{ThemeSecondary}{(\\alph*)}},
  leftmargin=2.5em,
  itemsep=0.2em
}
\\setlist[enumerate,3]{
  label={\\textcolor{ThemeTertiary}{\\roman*.}},
  leftmargin=3em,
  itemsep=0.2em
}

% 描述列表：加粗标签
\\setlist[description]{
  font=\\bfseries\\color{ThemePrimary},
  leftmargin=2em,
  itemsep=0.3em
}
% ===================================================================

% ===================================================================
% ===  图片和表格标题美化:添加编号和样式                          ===
% ===================================================================
% 注意:caption 和 subcaption 包已移到 hyperref 之后加载(见文件末尾)
% 配置代码也移到包加载之后(见文件末尾 hyperref 之后的配置部分)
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
\\setkomafont{headsepline}{\\color{ThemeHeadRule}}

% 页脚装饰线
\\KOMAoptions{footsepline=false}

% 页眉页脚文字颜色
\\setkomafont{pageheadfoot}{\\normalfont\\small\\color{ThemeSubtle}}
\\setkomafont{pagenumber}{\\normalfont\\small\\color{ThemeAccent}}
% ===================================================================

% ===================================================================
% ===  脚注美化：自定义脚注样式和编号                              ===
% ===================================================================
\\usepackage[bottom,hang]{footmisc}

% 脚注编号样式：使用主题色
\\renewcommand{\\thefootnote}{\\textcolor{ThemeFootnote}{\\arabic{footnote}}}

% 脚注文字样式：小字体，灰色
\\renewcommand{\\footnotelayout}{\\color{ThemeSubtle}\\footnotesize}

% 脚注分隔线样式
\\renewcommand{\\footnoterule}{%
  \\kern-3pt
  \\textcolor{ThemeHeadRule}{\\hrule width 0.4\\columnwidth height 0.4pt}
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
  {\\bfseries\\color{ThemePrimary}} % 标题字体
  {:}                      % 标题后标点
  {0.5em}                  % 标题后空格
  {}                       % 标题格式

\\newtheoremstyle{mydefinitionstyle}
  {1em}
  {1em}
  {\\normalfont}
  {}
  {\\bfseries\\color{successleft}}
  {:}
  {0.5em}
  {}

\\newtheoremstyle{myexamplestyle}
  {1em}
  {1em}
  {\\normalfont}
  {}
  {\\bfseries\\color{ThemeAccent}}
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
\\renewcommand{\\qedsymbol}{\\textcolor{ThemePrimary}{$\\blacksquare$}}
% ===================================================================

% ===================================================================
% ===  侧边栏注释：支持边注功能                                    ===
% ===================================================================
\\usepackage{marginnote}
\\usepackage{mparhack}

% 边注样式：小字体，主题色，右对齐
\\renewcommand*{\\marginfont}{\\footnotesize\\color{ThemeSubtle}\\raggedright}

% 边注宽度
\\setlength{\\marginparwidth}{3cm}
\\setlength{\\marginparsep}{1em}

% 自定义边注命令（带颜色框）
\\newcommand{\\sidenote}[1]{%
  \\marginpar{%
    \\begin{tcolorbox}[
      colback=ThemeBg,
      colframe=ThemeSecondary!30,
      boxrule=0.5pt,
      arc=2pt,
      left=3pt,
      right=3pt,
      top=3pt,
      bottom=3pt,
      fontupper=\\footnotesize\\color{ThemeSubtle}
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

% ---- Verbatim 环境自动换行 ----
% 说明：fvextra 已通过 minted 加载，这里配置 verbatim 支持自动换行
\\usepackage{fvextra}
\\fvset{breaklines=true,breakanywhere=true}

% 代码块主题：默认使用 friendly（亮色）
\\usemintedstyle{friendly}
% 如果想使用暗色主题，取消下面的注释：
% \\usemintedstyle{monokai}
% 其他可选主题：vim, tango, autumn, rainbow_dash, etc.

\\renewcommand{\\theFancyVerbLine}{\\textcolor{ThemeSubtle!50}{\\scriptsize\\arabic{FancyVerbLine}}}
\\BeforeBeginEnvironment{minted}{%
  \\begin{tcolorbox}[colback=ThemeBg,colframe=ThemeSubtle!40,boxrule=0.4pt,arc=3pt,
                     drop shadow=black!15,left=6pt,right=6pt,top=6pt,bottom=6pt]}
\\AfterEndEnvironment{minted}{\\end{tcolorbox}}

% ---- 超链接支持（必须在大多数包之后加载） ----
% 说明：hyperref 应该在接近文档末尾的位置加载
\\usepackage{hyperref}

% ---- URL 断行支持 ----
% 说明：允许 URL 在多个位置断行，避免长 URL 溢出页面
\\usepackage{url}
\\urlstyle{same}
\\def\\UrlBreaks{\\do\\/\\do\\-\\do\\.\\do\\=\\do\\?\\do\\&}

% ---- BibLaTeX 参考文献支持 ----
% 说明：biblatex 必须在 hyperref 之后加载以获得正确的超链接
% 使用 GB/T 7714-2015 中文文献标准样式
% 如需切换样式，修改 style= 为 apa, ieee, numeric 等
\\usepackage[backend=biber,
            style=gb7714-2015,
            sorting=none,
            gbpub=false,
            url=true,
            doi=true,
            gbnamefmt=lowercase]{biblatex}
% 参考文献标题样式
\\defbibheading{bibliography}[\\bibname]{%
  \\addsec{#1}%
  \\markboth{#1}{#1}%
}

% ---- 图表标题包（必须在 hyperref 之后加载） ----
% 说明：caption 和 subcaption 在 hyperref 之后加载可避免潜在冲突
\\usepackage{caption}
\\usepackage{subcaption}

% ===================================================================
% ===  图表标题配置（必须在 caption 包加载之后）                    ===
% ===================================================================
% 图片标题样式
\\DeclareCaptionFormat{figureformat}{%
  \\colorbox{ThemeSecondary!10}{%
    \\parbox{\\dimexpr\\linewidth-2\\fboxsep\\relax}{%
      \\centering\\small#1#2#3%
    }%
  }%
}

\\captionsetup[figure]{
  format=figureformat,
  labelfont={bf,color=ThemePrimary},
  textfont={it,color=ThemeText!80},
  labelsep=period,
  justification=centering,
  skip=10pt
}

% 表格标题样式
\\DeclareCaptionFormat{tableformat}{%
  \\colorbox{ThemeHeaderBg}{%
    \\parbox{\\dimexpr\\linewidth-2\\fboxsep\\relax}{%
      \\centering\\small#1#2#3%
    }%
  }%
}

\\captionsetup[table]{
  format=tableformat,
  labelfont={bf,color=ThemeSubtle},
  textfont={it,color=ThemeText!80},
  labelsep=period,
  justification=centering,
  skip=10pt,
  position=top
}
% ===================================================================

% ---- 标题格式设置（KOMA-Script 原生） ----
% 设置编号深度：只有 subsubsection 及以下有编号
\\setcounter{secnumdepth}{5}
\\setcounter{tocdepth}{2}

% ===================================================================
% ===  章节装饰：专家优化的视觉层次系统                              ===
% ===================================================================
% 说明：一级标题左侧竖条、二级标题竖条、三级标题无装饰
% 字号：huge → LARGE → Large，颜色：ThemeText → ThemePrimary → ThemeSecondary

% 一级和二级标题无编号，三级起有编号（连续编号，不重置）
\\renewcommand{\\thesection}{}
\\renewcommand{\\thesubsection}{}
\\renewcommand{\\thesubsubsection}{\\arabic{subsubsection}}
\\renewcommand{\\theparagraph}{\\thesubsubsection.\\arabic{paragraph}}
\\renewcommand{\\thesubparagraph}{\\theparagraph.\\arabic{subparagraph}}

% 一级标题：无编号，左侧蓝色竖条装饰
\\setkomafont{section}{\\sffamily\\bfseries\\huge\\color{ThemeText}}
\\RedeclareSectionCommand[
  beforeskip=2.5em,
  afterskip=1.25em,
  runin=false,
  tocindent=0pt,
  tocnumwidth=0pt,
  tocentryformat=\\sffamily\\bfseries,
  tocpagenumberformat=\\sffamily\\bfseries\\color{ThemeAccent}
]{section}

% 二级标题：无编号，蓝色竖条装饰
\\setkomafont{subsection}{\\sffamily\\bfseries\\LARGE\\color{ThemePrimary}}
\\RedeclareSectionCommand[
  beforeskip=1.8em,
  afterskip=0.9em,
  tocindent=1.5em,
  tocnumwidth=0pt,
  tocentryformat=\\sffamily,
  tocpagenumberformat=\\sffamily\\color{ThemeSecondary}
]{subsection}

% 三级标题：有编号，常规字重
\\setkomafont{subsubsection}{\\sffamily\\mdseries\\Large\\color{ThemeSecondary}}
\\RedeclareSectionCommand[
  beforeskip=1.2em,
  afterskip=0.6em,
  tocindent=3em,
  tocnumwidth=2.5em,
  tocentryformat=\\sffamily\\small,
  tocpagenumberformat=\\sffamily\\small\\color{ThemeSubtle}
]{subsubsection}

% 统一的标题装饰：竖条系统
\\makeatletter
\\renewcommand{\\sectionlinesformat}[4]{%
  \\@hangfrom{%
    \\Ifstr{#1}{section}{%
      % 一级标题：4pt宽、1.5em高的主题色竖条
      \\hspace*{-0.8em}{\\color{ThemePrimary}\\rule{4pt}{1.5em}}\\hspace{0.8em}#3%
    }{%
      \\Ifstr{#1}{subsection}{%
        % 二级标题：4pt宽、0.9em高的次要色竖条
        \\hspace*{-0.8em}{\\color{ThemeSecondary}\\rule{4pt}{0.9em}}\\hspace{0.8em}#3%
      }{%
        % 三级及以下：无装饰
        #3%
      }%
    }%
  }#4%
}
\\makeatother

% ---- 目录美化（KOMA-Script 原生 + tocbasic） ----
\\setkomafont{sectionentry}{\\sffamily\\bfseries\\color{ThemePrimary}}

% 目录标题居中，带装饰线
\\AtBeginDocument{%
  \\renewcommand{\\contentsname}{%
    \\hfill{\\color{ThemePrimary}\\rule{2cm}{2pt}}\\hspace{0.8em}%
    {\\sffamily\\bfseries\\color{ThemeText} 目录}%
    \\hspace{0.8em}{\\color{ThemePrimary}\\rule{2cm}{2pt}}\\hfill%
  }%
}

% 目录点线引导样式（使用主题色）
\\makeatletter
\\renewcommand{\\@dotsep}{1.5}
\\makeatother

% ---- 图片限制：高度不超过页面的 75% ----
\\setkeys{Gin}{width=\\linewidth,height=0.75\\textheight,keepaspectratio}

% ---- 重定义 maketitle 为自定义封面 ----
\\makeatletter
\\renewcommand{\\maketitle}{%
  \\makecover%
  \\pagenumbering{roman}%
  % 在标题设置后配置页眉页脚（添加宽度约束防止溢出）
  \\clearpairofpagestyles%
  \\ihead{\\parbox[t]{0.4\\textwidth}{\\raggedright\\leftmark}}%
  \\chead{}%
  \\ohead{\\parbox[t]{0.4\\textwidth}{\\raggedleft\\@title}}%
  \\ifoot{\\parbox[t]{0.3\\textwidth}{\\raggedright\\@author}}%
  \\cfoot{\\pagemark}%
  \\ofoot{\\parbox[t]{0.3\\textwidth}{\\raggedleft\\@date}}%
  % 注意：不在这里调用 \\tableofcontents，让 Org-mode 自动插入
  % 页码切换在 \\AfterTOCHead 中处理
}
\\makeatother

% ---- 目录页样式和页码切换 ----
% 目录结束后切换到阿拉伯数字页码并启用页眉页脚
\\AfterTOCHead{\\clearpage\\pagenumbering{arabic}\\pagestyle{scrheadings}}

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
        ("rulecolor"    "\\color{ThemeSubtle}")
        ("bgcolor"      "ThemeBg")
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

;; ============================================================
;; 主题系统：6 套精美配色方案
;; ============================================================
;; 使用方式：(setq my/latex-theme 'ocean)
;; 可选主题：ocean, forest, sunset, lavender, monochrome, nord

(defvar my/latex-theme 'ocean
  "当前 LaTeX 导出主题。可选值：ocean, forest, sunset, lavender, monochrome, nord")

(defvar my/latex-themes
  '((ocean
     . ((ThemePrimary    . "1B3A5C")    ; 深海蓝
        (ThemeSecondary  . "2E6B9E")    ; 皇家蓝
        (ThemeAccent     . "D4A843")    ; 金色
        (ThemeTertiary   . "4A90B8")    ; 天蓝
        (ThemeBg         . "F8F9FA")    ; 极淡灰
        (ThemeHeaderBg   . "E8EDF2")    ; 淡蓝灰
        (ThemeQuoteBorder . "2E6B9E")   ; 引用边条
        (ThemeText       . "1A1A2E")    ; 深墨
        (ThemeSubtle     . "6B7B8D")    ; 灰蓝
        (ThemeCoverA     . "0D1B2A")    ; 封面渐变深
        (ThemeCoverB     . "1B3A5C")    ; 封面渐变浅
        (ThemeHeadRule   . "D4A843")    ; 页眉线
        (ThemeFootnote   . "2E6B9E")    ; 脚注
        (ThemeTableStripe . "F0F4F8"))) ; 斑马纹

    (forest
     . ((ThemePrimary    . "2D5016")    ; 深森林绿
        (ThemeSecondary  . "4A7C2E")    ; 橄榄绿
        (ThemeAccent     . "C17817")    ; 暖棕橙
        (ThemeTertiary   . "6B8E4E")    ; 苔藓绿
        (ThemeBg         . "F7F9F4")    ; 极淡绿
        (ThemeHeaderBg   . "E8EDE2")    ; 淡绿灰
        (ThemeQuoteBorder . "4A7C2E")
        (ThemeText       . "1C2B12")    ; 深绿墨
        (ThemeSubtle     . "7A8B6F")    ; 灰绿
        (ThemeCoverA     . "1A2E0D")    ; 封面深绿
        (ThemeCoverB     . "2D5016")
        (ThemeHeadRule   . "C17817")
        (ThemeFootnote   . "4A7C2E")
        (ThemeTableStripe . "F0F4EC")))

    (sunset
     . ((ThemePrimary    . "8B2500")    ; 深红棕
        (ThemeSecondary  . "C4541A")    ; 暖橙红
        (ThemeAccent     . "D4943A")    ; 金橙
        (ThemeTertiary   . "D97B4A")    ; 珊瑚橙
        (ThemeBg         . "FDF8F4")    ; 极淡暖白
        (ThemeHeaderBg   . "F5E6D8")    ; 淡杏色
        (ThemeQuoteBorder . "C4541A")
        (ThemeText       . "2C1810")    ; 深棕墨
        (ThemeSubtle     . "8C7B6B")    ; 灰棕
        (ThemeCoverA     . "1A0A04")    ; 封面深棕
        (ThemeCoverB     . "8B2500")
        (ThemeHeadRule   . "D4943A")
        (ThemeFootnote   . "C4541A")
        (ThemeTableStripe . "FAF0E8")))

    (lavender
     . ((ThemePrimary    . "5B2C6F")    ; 深紫罗兰
        (ThemeSecondary  . "7D3C98")    ; 玫瑰紫
        (ThemeAccent     . "C39BD3")    ; 淡紫粉
        (ThemeTertiary   . "A569BD")    ; 兰花紫
        (ThemeBg         . "FBF5FF")    ; 极淡紫
        (ThemeHeaderBg   . "F0E4F5")    ; 淡紫灰
        (ThemeQuoteBorder . "7D3C98")
        (ThemeText       . "1C0F26")    ; 深紫墨
        (ThemeSubtle     . "8B7B96")    ; 灰紫
        (ThemeCoverA     . "1A0826")    ; 封面深紫
        (ThemeCoverB     . "5B2C6F")
        (ThemeHeadRule   . "C39BD3")
        (ThemeFootnote   . "7D3C98")
        (ThemeTableStripe . "F5EEF8")))

    (monochrome
     . ((ThemePrimary    . "1A1A1A")    ; 纯黑
        (ThemeSecondary  . "404040")    ; 深灰
        (ThemeAccent     . "C0392B")    ; 一点红（唯一彩色）
        (ThemeTertiary   . "606060")    ; 中灰
        (ThemeBg         . "FAFAFA")    ; 极淡灰
        (ThemeHeaderBg   . "EEEEEE")    ; 浅灰
        (ThemeQuoteBorder . "404040")
        (ThemeText       . "111111")    ; 近黑
        (ThemeSubtle     . "888888")    ; 灰
        (ThemeCoverA     . "000000")    ; 纯黑
        (ThemeCoverB     . "333333")
        (ThemeHeadRule   . "C0392B")
        (ThemeFootnote   . "404040")
        (ThemeTableStripe . "F5F5F5")))

    (nord
     . ((ThemePrimary    . "2E3440")    ; Nord Polar Night
        (ThemeSecondary  . "5E81AC")    ; Nord Frost Blue
        (ThemeAccent     . "EBCB8B")    ; Nord Aurora Yellow
        (ThemeTertiary   . "81A1C1")    ; Nord Frost Light
        (ThemeBg         . "ECEFF4")    ; Nord Snow Storm
        (ThemeHeaderBg   . "D8DEE9")    ; Nord Snow Storm 2
        (ThemeQuoteBorder . "5E81AC")
        (ThemeText       . "2E3440")    ; Nord Polar Night
        (ThemeSubtle     . "4C566A")    ; Nord Polar Night 3
        (ThemeCoverA     . "2E3440")
        (ThemeCoverB     . "3B4252")
        (ThemeHeadRule   . "EBCB8B")
        (ThemeFootnote   . "5E81AC")
        (ThemeTableStripe . "E5E9F0"))))
  "LaTeX 主题配色方案定义。每个主题包含完整的颜色变量映射。")

(defun my/latex-theme-header ()
  "根据 `my/latex-theme` 生成 LaTeX 颜色覆盖命令。"
  (let* ((theme-name my/latex-theme)
         (colors (cdr (assq theme-name my/latex-themes))))
    (if (null colors)
        (progn
          (message "Warning: 未知主题 '%s'，使用默认 ocean" theme-name)
          "")
      (mapconcat
       (lambda (pair)
         (format "\\definecolor{%s}{HTML}{%s}" (car pair) (cdr pair)))
       colors
       "\n"))))

(defun my/inject-latex-theme (backend)
  "在 LaTeX 导出前注入主题颜色定义。"
  (when (org-export-derived-backend-p backend 'latex)
    (let ((theme-header (my/latex-theme-header)))
      (when (> (length theme-header) 0)
        (save-excursion
          (goto-char (point-min))
          ;; 在文件头部插入 LATEX_HEADER 行
          (if (re-search-forward "^#\\+LATEX_CLASS:" nil t)
              (progn (end-of-line) (insert "\n"))
            (goto-char (point-min)))
          (dolist (line (split-string theme-header "\n"))
            (insert (format "#+LATEX_HEADER: %s\n" line))))))))

(add-hook 'org-export-before-processing-functions #'my/inject-latex-theme)

;; ============================================================
;; 封面图片自动获取系统
;; ============================================================
;; Unsplash API + 本地目录 fallback
;; 使用方式：导出前自动调用，或手动 M-x my/fetch-cover-image

(defvar my/cover-query "nature,landscape"
  "Unsplash 搜索关键词。可在 config.el 中自定义。")

(defvar my/cover-local-dir "~/Pictures/covers/"
  "本地封面图片目录，作为 Unsplash 不可用时的 fallback。")

(defvar my/unsplash-access-key nil
  "Unsplash API Access Key。设置后启用在线封面获取。
获取方式：https://unsplash.com/developers 注册应用。
设置方式：(setq my/unsplash-access-key \"your-key-here\")")

(defun my/fetch-unsplash-cover (dest-path query)
  "从 Unsplash 下载随机图片到 DEST-PATH，搜索关键词为 QUERY。"
  (when my/unsplash-access-key
    (let* ((url (format "https://api.unsplash.com/photos/random?query=%s&orientation=landscape&w=2400&h=1600"
                        (url-hexify-string query)))
           (url-request-extra-headers
            `(("Authorization" . ,(format "Client-ID %s" my/unsplash-access-key))
              ("Accept" . "application/json")))
           (url-request-method "GET"))
      (condition-case err
          (with-current-buffer (url-retrieve-synchronously url t nil 10)
            (goto-char (point-min))
            (when (re-search-forward "\n\n" nil t)
              (let* ((json-object-type 'alist)
                     (json-array-type 'list)
                     (data (json-read))
                     (download-url (alist-get 'full (alist-get 'urls data))))
                (when download-url
                  ;; 下载实际图片
                  (let ((img-buf (url-retrieve-synchronously download-url t nil 30)))
                    (when img-buf
                      (with-current-buffer img-buf
                        (goto-char (point-min))
                        (when (re-search-forward "\n\n" nil t)
                          (let ((coding-system-for-write 'binary))
                            (write-region (point) (point-max) dest-path nil 'silent))
                          (message "封面图片已从 Unsplash 下载: %s" dest-path)
                          t))))))))
        (error
         (message "Unsplash 下载失败: %s" (error-message-string err))
         nil)))))

(defun my/pick-local-cover (dest-path)
  "从本地目录随机选取一张图片复制到 DEST-PATH。"
  (let* ((dir (expand-file-name my/cover-local-dir))
         (files (when (file-directory-p dir)
                  (directory-files dir t "\\.\\(jpg\\|jpeg\\|png\\|pdf\\)$"))))
    (when files
      (let ((chosen (nth (random (length files)) files)))
        (copy-file chosen dest-path t)
        (message "封面图片已从本地选取: %s" chosen)
        t))))

(defun my/fetch-cover-image ()
  "获取封面图片：优先 Unsplash，fallback 到本地目录。"
  (interactive)
  (let ((dest (expand-file-name "cover.jpg" default-directory)))
    (unless (or (my/fetch-unsplash-cover dest my/cover-query)
                (my/pick-local-cover dest))
      (message "未能获取封面图片，将使用主题渐变色背景"))))

(defun my/auto-fetch-cover (backend)
  "导出前自动获取封面图片。"
  (when (org-export-derived-backend-p backend 'latex)
    (my/fetch-cover-image)))

(add-hook 'org-export-before-processing-functions #'my/auto-fetch-cover)

(provide 'org-latex-config)
