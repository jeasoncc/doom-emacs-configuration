# LaTeX 模板优化实现计划

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 将现有 org-latex-config.el 升级为支持多主题配色、自动封面图片获取、跨页表格、BibLaTeX 引用、美化目录的完整精美 PDF 模板系统。

**Architecture:** 重构 org-latex-config.el，将颜色硬编码替换为主题变量系统。新增 Elisp 函数处理封面图片获取和主题切换。LaTeX 端通过 `\newcommand` 定义颜色变量，Elisp 端根据主题生成对应的 `\renewcommand`。

**Tech Stack:** Emacs Lisp, LaTeX (KOMA-Script/scrartcl), XeLaTeX, tcolorbox, xltabular, biblatex+biber, tikz, Unsplash API (curl)

---

### Task 1: 主题颜色变量系统

**Files:**
- Modify: `org-latex-config.el` — LaTeX 类定义中的颜色部分

**Step 1: 定义 LaTeX 颜色变量命令**

在 LaTeX 类头部（`\usepackage[table]{xcolor}` 之后）添加主题颜色变量：

```latex
% ---- 主题颜色变量系统 ----
\newcommand{\ThemePrimary}{blue!70}
\newcommand{\ThemeSecondary}{blue!50}
\newcommand{\ThemeAccent}{blue!85}
\newcommand{\ThemeBg}{gray!4}
\newcommand{\ThemeHeaderBg}{gray!90}
\newcommand{\ThemeQuoteBorder}{blue!60}
\newcommand{\ThemeText}{black!90}
\newcommand{\ThemeSubtle}{gray!70}
\newcommand{\ThemeCoverA}{blue!30}
\newcommand{\ThemeCoverB}{blue!60}
```

**Step 2: 替换所有硬编码颜色为变量引用**

全文搜索替换：
- `blue!70` → `\ThemePrimary`（标题、链接、列表图标等）
- `blue!50` → `\ThemeSecondary`（二级标题装饰等）
- `blue!85` → `\ThemeAccent`（强调色）
- `gray!70` → `\ThemeSubtle`（页眉页脚）
- 封面渐变 `blue!30`/`blue!60` → `\ThemeCoverA`/`\ThemeCoverB`

注意：admonition 框（info/warning/danger 等）的颜色保持不变，它们有自己的语义色彩。

**Step 3: 在 Elisp 端定义 6 套主题**

```elisp
(defvar my/latex-themes
  '((ocean . ((primary . "NavyBlue")
              (secondary . "RoyalBlue!70")
              (accent . "Goldenrod")
              ...))
    (forest . ...)
    (sunset . ...)
    (lavender . ...)
    (monochrome . ...)
    (nord . ...)))
```

**Step 4: 编写主题注入函数**

根据 `my/latex-theme` 变量值，在导出时通过 `org-latex-classes` 的 header 注入 `\renewcommand`。

---

### Task 2: 修复已知 Bug

**Files:**
- Modify: `org-latex-config.el:146,545,755,802`

**Step 1: 合并重复的 `\setkomafont{pageheadfoot}`**

删除第 146 行的定义，保留第 545 行（在 scrlayer-scrpage 之后的那个）。

**Step 2: 合并重复的 `\RedeclareSectionCommand[section]`**

将第 755-759 行和第 802-806 行合并为一个定义，保留 beforeskip=2.5em, afterskip=1.25em, tocindent=0pt。

---

### Task 3: 表格系统升级 — xltabular 跨页支持

**Files:**
- Modify: `org-latex-config.el` — 表格部分

**Step 1: 添加 xltabular 包**

```latex
\usepackage{xltabular}  % longtable + tabularx 结合体
```

**Step 2: 定义 LongTable 环境**

```latex
\newenvironment{longtabularx}[1]{
  \rowcolors{2}{gray!5}{white}
  \renewcommand{\arraystretch}{1.25}
  \xltabular{\linewidth}{#1}
}{\endxltabular}
```

**Step 3: 在 Elisp 端注册 xltabular 环境**

确保 org-mode 导出时能识别 `:environment xltabular`。

---

### Task 4: BibLaTeX 引用支持

**Files:**
- Modify: `org-latex-config.el` — 包加载和编译流程

**Step 1: 添加 biblatex 包**

```latex
\usepackage[backend=biber,style=gb7714-2015,sorting=none]{biblatex}
```

**Step 2: 更新编译流程**

```elisp
(setq org-latex-pdf-process
      '("xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"
        "biber %b"
        "xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"
        "xelatex -shell-escape -interaction nonstopmode -output-directory %o %f"))
```

---

### Task 5: 封面系统升级

**Files:**
- Modify: `org-latex-config.el` — 封面 TikZ 代码
- Modify: `org-latex-config.el` — 新增 Elisp 封面获取函数

**Step 1: 优化封面 TikZ 设计**

- 底部黑色块改为半透明渐变遮罩
- 添加装饰线条
- 标题区域增加毛玻璃效果（frosted glass）

**Step 2: 编写 Unsplash 封面获取函数**

```elisp
(defun my/fetch-cover-image ()
  "从 Unsplash 下载封面图片，fallback 到本地目录"
  ...)
```

**Step 3: 挂载到导出 hook**

在 `org-export-before-processing-functions` 中调用。

---

### Task 6: 目录美化

**Files:**
- Modify: `org-latex-config.el` — 目录部分

**Step 1: 使用 tocbasic + KOMA 原生方式美化目录**

- 章节条目带主题色圆点
- 页码右对齐带点线引导
- 目录标题居中带装饰线

---

### Task 7: 测试验证

**Files:**
- Modify: `latex-test.org` — 添加完整测试用例

**Step 1: 更新测试文档**

添加引用测试、长表格测试、主题切换测试。

**Step 2: 编译验证**

运行 xelatex 编译，确认无错误。
