# Document Structure Expert Analysis

## 目录页码问题

### 当前实现

**封面和页码初始化流程 (org-latex-config.el:752-765):**
```latex
\renewcommand{\maketitle}{%
  \makecover%
  \pagenumbering{roman}%
  % 配置页眉页脚
  \clearpairofpagestyles%
  \ihead{\parbox[t]{0.4\textwidth}{\raggedright\leftmark}}%
  ...
}
```

**页码切换机制 (org-latex-config.el:774):**
```latex
\newcommand{\mainmatter}{\clearpage\pagenumbering{arabic}\pagestyle{scrheadings}}
```

**自动触发 mainmatter (org-latex-config.el:777-785):**
```latex
\let\oldsection\section
\renewcommand{\section}{%
  \@ifundefined{mainmattercalled}{%
    \mainmatter%
    \global\let\mainmattercalled\relax%
  }{}%
  \oldsection
}
```

**目录页样式 (org-latex-config.el:769):**
```latex
\AfterTOCHead{\thispagestyle{plain}\pagestyle{plain}}
```

### 问题根源

**核心问题：`\pagenumbering{arabic}` 会重置页码计数器为 1**

文档执行流程：
1. `\maketitle` 创建封面（titlepage 环境，无页码）
2. `\pagenumbering{roman}` 设置罗马数字页码，计数器从 i 开始
3. `\tableofcontents` 显示目录（此时在第 i 页）
4. 第一个 `\section` 触发 `\mainmatter`
5. `\mainmatter` 调用 `\pagenumbering{arabic}` **将页码计数器重置为 1**
6. 所有正文内容的页码从 1 开始计数

**为什么目录中所有页码都显示为 1：**

LaTeX 的目录生成机制：
- 第一次编译：遇到 `\section` 时，将标题和**当前页码**写入 `.toc` 文件
- 第二次编译：`\tableofcontents` 读取 `.toc` 文件并显示

问题在于：
- 当第一个 `\section` 被处理时，`\mainmatter` 立即被调用
- `\pagenumbering{arabic}` 将页码重置为 1
- 如果多个 section 在同一页，它们都会记录页码为 1
- 即使在不同页，如果文档很短或排版紧凑，前几个 section 可能都在第 1-2 页

**另一个可能的问题：**
目录本身占用了罗马数字页码（i, ii, iii...），但 `\mainmatter` 在第一个 section 时才被调用。如果目录后没有 `\clearpage`，第一个 section 可能与目录在同一页，导致页码混乱。

### 页码编号方案

**当前方案：**
- 封面：无页码（titlepage）
- 目录：罗马数字 i, ii, iii...（由 `\pagenumbering{roman}` 设置）
- 正文：阿拉伯数字 1, 2, 3...（由 `\mainmatter` 中的 `\pagenumbering{arabic}` 设置）

**问题：**
`\pagenumbering{arabic}` 会重置计数器，这是标准行为，但需要确保：
1. 目录和正文之间有明确的分页（`\clearpage`）
2. 目录生成时使用正确的页码引用

## 标题编号问题

### 当前编号控制

**编号格式定义 (org-latex-config.el:687-691):**
```latex
\renewcommand{\thesection}{}
\renewcommand{\thesubsection}{}
\renewcommand{\thesubsubsection}{\arabic{subsubsection}}
\renewcommand{\theparagraph}{\thesubsubsection.\arabic{paragraph}}
\renewcommand{\thesubparagraph}{\theparagraph.\arabic{subparagraph}}
```

**编号深度设置 (org-latex-config.el:677-678):**
```latex
\setcounter{secnumdepth}{5}
\setcounter{tocdepth}{3}
```

**分析：**
- `\thesection` 和 `\thesubsection` 被设置为空字符串，理论上应该无编号
- `secnumdepth=5` 表示所有层级都参与编号计数
- 但显示的编号格式由 `\the...` 命令控制

### 与 org-mode 的交互

**org-latex-classes 定义 (org-latex-config.el:787-791):**
```latex
("\\section{%s}" . "\\addsec{%s}")
("\\subsection{%s}" . "\\addsubsec{%s}")
("\\subsubsection{%s}" . "\\subsubsection*{%s}")
("\\paragraph{%s}" . "\\paragraph*{%s}")
("\\subparagraph{%s}" . "\\subparagraph*{%s}")
```

**映射规则：**
- 第一个是**有编号版本**（org-mode 默认标题）
- 第二个是**无编号版本**（org-mode 标题带 `:unnumbered:` 属性）

**问题分析：**
- `\section{%s}` 是标准的编号命令，但 `\thesection` 为空，所以不显示编号 ✓
- `\subsection{%s}` 同理，`\thesubsection` 为空，不显示编号 ✓
- `\subsubsection{%s}` 使用标准命令，但 `\thesubsubsection` 定义为 `\arabic{subsubsection}`，**会显示编号** ✗

**用户需求：一级、二级、三级标题都不应该有序号**

当前配置中，三级标题（subsubsection）会显示编号，这不符合需求。

### KOMA-Script 的 \addsec 和 \addsubsec

- `\addsec`：KOMA-Script 提供的无编号 section，会出现在目录中
- `\addsubsec`：无编号 subsection，会出现在目录中
- 这些命令比 `\section*` 更好，因为它们会自动添加到目录

## 根本原因分析

### 目录页码问题的根本原因

1. **`\pagenumbering` 的副作用**：每次调用都会重置页码计数器为 1
2. **缺少显式分页**：目录和正文之间可能没有明确的 `\clearpage`
3. **时机问题**：`\mainmatter` 在第一个 section 时才调用，如果此时目录还在同一页或页码引用未正确建立，会导致混乱

### 标题编号问题的根本原因

1. **`\thesubsubsection` 定义错误**：设置为 `\arabic{subsubsection}` 会显示编号
2. **org-latex-classes 映射不一致**：
   - section 和 subsection 使用 KOMA 的 `\addsec` / `\addsubsec`（无编号）
   - 但 subsubsection 使用 `\subsubsection*`（星号版本）
   - 应该统一使用 KOMA 命令或统一使用星号版本

## 修复方案

### 目录页码修复

**方案 1：在 \maketitle 后强制分页并确保目录独立**

```latex
\renewcommand{\maketitle}{%
  \makecover%
  \clearpage%  % 确保封面独立
  \pagenumbering{roman}%
  \clearpairofpagestyles%
  \ihead{\parbox[t]{0.4\textwidth}{\raggedright\leftmark}}%
  \chead{}%
  \ohead{\parbox[t]{0.4\textwidth}{\raggedleft\@title}}%
  \ifoot{\parbox[t]{0.3\textwidth}{\raggedright\@author}}%
  \cfoot{\pagemark}%
  \ofoot{\parbox[t]{0.3\textwidth}{\raggedleft\@date}}%
}
```

**方案 2：修改 \mainmatter，在切换页码前先分页**

当前的 \mainmatter 已经有 `\clearpage`，这是正确的。

**方案 3：在目录后添加显式分页**

需要在 org 文件中，在 `#+TOC: headlines 3` 后添加 `\clearpage`，或者修改配置：

```latex
% 在目录后自动分页
\AfterTOCHead{\thispagestyle{plain}\pagestyle{plain}}
\AtEndDocument{\clearpage}  % 这个不对，应该是 AfterTOC

% 正确的方式：
\usepackage{etoolbox}
\preto\tableofcontents{\clearpage}
\appto\tableofcontents{\clearpage}
```

**推荐方案：修改 \mainmatter 的调用时机**

不要在第一个 section 时才调用 \mainmatter，而是在目录后立即调用：

```latex
% 删除自动触发机制（第 777-785 行）
% 改为在目录后自动调用
\usepackage{etoolbox}
\appto\tableofcontents{\mainmatter}
```

这样：
- 封面：无页码
- 目录：罗马数字 i, ii, iii...
- 目录后自动 \clearpage 并切换到阿拉伯数字
- 正文：阿拉伯数字 1, 2, 3...

### 标题编号修复

**方案 1：将 subsubsection 的编号也设为空**

```latex
\renewcommand{\thesection}{}
\renewcommand{\thesubsection}{}
\renewcommand{\thesubsubsection}{}  % 改为空
\renewcommand{\theparagraph}{\arabic{paragraph}}  % 从 paragraph 开始编号
\renewcommand{\thesubparagraph}{\theparagraph.\arabic{subparagraph}}
```

**方案 2：使用 KOMA-Script 的 \addsubsubsec（如果存在）**

KOMA-Script 没有 `\addsubsubsec`，但可以使用星号版本 `\subsubsection*`。

**方案 3：统一使用星号版本并调整 org-latex-classes**

```elisp
("\\section*{%s}" . "\\section*{%s}")
("\\subsection*{%s}" . "\\subsection*{%s}")
("\\subsubsection*{%s}" . "\\subsubsection*{%s}")
```

但这样会导致标题不出现在目录中（需要手动 \addcontentsline）。

**推荐方案：方案 1 + 保持 org-latex-classes 不变**

只需修改 `\thesubsubsection` 为空字符串即可：

```latex
\renewcommand{\thesection}{}
\renewcommand{\thesubsection}{}
\renewcommand{\thesubsubsection}{}  % 修改这一行
```

### 完整修复代码

**修改 1：删除自动触发 \mainmatter 的代码（第 776-785 行）**

删除或注释掉：
```latex
% ---- 自动化 mainmatter：第一个 section 自动切换页码 ----
\makeatletter
\let\oldsection\section
\renewcommand{\section}{%
  \@ifundefined{mainmattercalled}{%
    \mainmatter%
    \global\let\mainmattercalled\relax%
  }{}%
  \oldsection
}
\makeatother
```

**修改 2：在目录后自动调用 \mainmatter**

在第 774 行的 `\newcommand{\mainmatter}` 定义后添加：
```latex
% ---- 页码编号方案 ----
\newcommand{\mainmatter}{\clearpage\pagenumbering{arabic}\pagestyle{scrheadings}}

% ---- 目录后自动切换到正文页码 ----
\usepackage{etoolbox}
\appto\tableofcontents{\mainmatter}
```

**修改 3：修复标题编号（第 687-691 行）**

```latex
\renewcommand{\thesection}{}
\renewcommand{\thesubsection}{}
\renewcommand{\thesubsubsection}{}  % 改为空字符串
\renewcommand{\theparagraph}{\arabic{paragraph}}  % 从 paragraph 开始编号
\renewcommand{\thesubparagraph}{\theparagraph.\arabic{subparagraph}}
```

### 测试建议

1. **创建测试 org 文件**：
```org
#+TITLE: 测试文档
#+AUTHOR: 测试作者
#+DATE: 2026-02-26
#+OPTIONS: toc:t num:t

* 第一章
这是第一章的内容。

** 第一节
这是第一节的内容。

*** 第一小节
这是第一小节的内容。

* 第二章
这是第二章的内容。

** 第二节
这是第二节的内容。
```

2. **导出为 PDF**：`C-c C-e l p`

3. **检查项**：
   - [ ] 封面无页码
   - [ ] 目录使用罗马数字页码（i, ii, iii...）
   - [ ] 正文使用阿拉伯数字页码（1, 2, 3...）
   - [ ] 目录中的页码正确指向对应页面
   - [ ] 一级标题（*）无编号
   - [ ] 二级标题（**）无编号
   - [ ] 三级标题（***）无编号
   - [ ] 四级标题（****）有编号（如果需要）

4. **调试方法**：
   - 查看生成的 `.tex` 文件，检查 `\tableofcontents` 和 `\mainmatter` 的位置
   - 查看 `.toc` 文件，检查记录的页码
   - 使用 `\clearpage` 强制分页，观察页码变化

5. **常见问题**：
   - 如果页码仍然不对，检查是否编译了两次（LaTeX 需要两次编译才能正确生成目录）
   - 如果标题仍有编号，检查 `secnumdepth` 设置
   - 如果目录中缺少某些标题，检查 `tocdepth` 设置
