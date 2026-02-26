# 封面生成问题分析 - Dr. Cover

## 问题诊断

通过对比生成的 LaTeX 文件 (`latex-test.tex`) 和配置文件 (`org-latex-config.el`)，我发现了**根本问题**：

### 实际生成的 LaTeX 文件使用的是 Org-mode 默认类
```latex
% latex-test.tex (第3行)
\documentclass[11pt]{article}  % ← 标准 LaTeX article 类
```

### 期望使用的自定义类
```latex
% org-latex-config.el (第65行)
\documentclass[12pt]{scrartcl}  % ← KOMA-Script 类 + 自定义配置
```

**关键发现**：生成的 .tex 文件中**完全没有**包含自定义配置中的任何内容：
- ❌ 没有 `\makecover` 命令定义
- ❌ 没有 `\maketitle` 重定义
- ❌ 没有 TikZ 封面代码
- ❌ 没有中文支持包 (ctex)
- ❌ 没有自定义页眉页脚
- ❌ 没有任何自定义 LaTeX 前导代码

## 根本原因

**Org-mode 导出器没有使用自定义的 LaTeX 类定义**

虽然 `.org` 文件中指定了 `#+LATEX_CLASS: article`，但 Org-mode 使用的是**内置的默认 "article" 类**，而不是 `org-latex-config.el` 中定义的自定义 "article" 类。

### 可能的原因

1. **配置文件未加载**
   - `org-latex-config.el` 可能没有被 Emacs 加载
   - 或者在导出时还未加载

2. **类定义未生效**
   - `add-to-list 'org-latex-classes` 可能被后续代码覆盖
   - 或者 `ox-latex` 模块加载顺序问题

3. **配置作用域问题**
   - 配置被包裹在 `with-eval-after-load 'ox-latex` 中
   - 如果 `ox-latex` 未正确加载，配置不会生效

## 封面生成机制分析

### 设计逻辑（正确的流程）

```
用户导出 PDF
    ↓
Org-mode 使用自定义 "article" 类
    ↓
LaTeX 前导代码包含 \makecover 定义 (第220-288行)
    ↓
LaTeX 前导代码重定义 \maketitle (第809-822行)
    ↓
文档中调用 \maketitle
    ↓
触发 \makecover
    ↓
生成封面页
```

### 实际流程（当前问题）

```
用户导出 PDF
    ↓
Org-mode 使用默认 "article" 类 ← 问题在这里！
    ↓
LaTeX 前导代码只包含标准包
    ↓
\maketitle 使用标准定义（无封面）
    ↓
❌ 没有封面生成
```

## \makecover 命令分析

### 命令结构（第220-288行）

```latex
\newcommand{\makecover}{%
  \begin{titlepage}
    \thispagestyle{empty}
    \newgeometry{margin=0pt}
    
    \begin{tikzpicture}[remember picture,overlay]
      % 1. 检查封面图片 (cover.jpg/png/pdf)
      \IfFileExists{./cover.jpg}{...}{
        \IfFileExists{./cover.png}{...}{
          \IfFileExists{./cover.pdf}{...}{
            % 2. 如果没有图片，使用渐变背景
            \shade[top color=blue!30,bottom color=blue!60] ...
          }
        }
      }
      
      % 3. 底部黑色半透明方框
      \fill[black,opacity=0.85] ...
      
      % 4. 标题（白色，32pt，粗体）
      \node[text=white,...] {\@title};
      
      % 5. 作者（白色，16pt）
      \node[text=white,...] {\@author};
      
      % 6. 日期（白色，11pt）
      \node[text=white!80,...] {\@date};
    \end{tikzpicture}
    
    \restoregeometry
  \end{titlepage}
}
```

**技术评估**：
- ✅ TikZ 语法正确
- ✅ 图片检测逻辑合理
- ✅ 布局设计专业
- ✅ 无语法错误

**问题**：这段代码根本没有被包含在生成的 .tex 文件中！

## 解决方案

### 方案 1：确保配置文件被加载（推荐）

**检查 `init.el` 或 `config.el`**：

```elisp
;; 确保 org-latex-config.el 被加载
(load-file "~/.config/doom/org-latex-config.el")

;; 或者使用 require（如果文件提供了 feature）
(require 'org-latex-config)
```

### 方案 2：验证类定义是否注册

**在 Emacs 中执行**：

```elisp
;; 检查自定义类是否存在
(assoc "article" org-latex-classes)

;; 应该返回自定义类的完整定义
;; 如果返回 nil 或默认定义，说明配置未生效
```

### 方案 3：强制重新加载配置

**在导出前执行**：

```elisp
;; 重新加载配置
(load-file "~/.config/doom/org-latex-config.el")

;; 验证加载
(message "Custom article class loaded: %s" 
         (if (assoc "article" org-latex-classes) "YES" "NO"))
```

### 方案 4：使用唯一的类名（避免冲突）

**修改 org-latex-config.el (第63行)**：

```elisp
;; 将类名从 "article" 改为 "myarticle" 避免与默认类冲突
(add-to-list 'org-latex-classes
      '("myarticle"  ; ← 改为唯一名称
         "\\documentclass[12pt]{scrartcl}
...
```

**然后在 .org 文件中使用**：

```org
#+LATEX_CLASS: myarticle
```

### 方案 5：检查 Doom Emacs 配置加载顺序

**在 `~/.config/doom/config.el` 中添加**：

```elisp
;; 确保在 org-mode 加载后立即加载自定义配置
(after! org
  (load-file (expand-file-name "org-latex-config.el" doom-user-dir)))
```

## 验证方法

### 步骤 1：验证配置已加载

在 Emacs 中执行 `M-x eval-expression`：

```elisp
(assoc "article" org-latex-classes)
```

**期望结果**：应该返回一个包含 `\documentclass[12pt]{scrartcl}` 的列表

**如果返回 nil 或不包含自定义内容**：配置未加载

### 步骤 2：重新导出并检查 .tex 文件

导出后检查生成的 `.tex` 文件：

```bash
head -20 latex-test.tex | grep -E "documentclass|makecover|scrartcl"
```

**期望输出**：
```latex
\documentclass[12pt]{scrartcl}
```

**当前输出**：
```latex
\documentclass[11pt]{article}
```

### 步骤 3：检查完整前导代码

```bash
grep -n "makecover\|maketitle" latex-test.tex
```

**期望结果**：应该找到 `\makecover` 和重定义的 `\maketitle`

**当前结果**：只有标准的 `\maketitle` 调用（第27行）

### 步骤 4：测试编译

如果配置正确加载，编译应该成功并生成封面：

```bash
cd ~/.config/doom
xelatex -shell-escape latex-test.tex
```

**期望结果**：
- 第1页：封面（蓝色渐变背景 + 底部黑色框 + 白色标题）
- 第2页：目录（罗马数字页码）
- 第3页开始：正文（阿拉伯数字页码）

## 诊断命令

```bash
# 1. 检查配置文件是否存在
ls -lh ~/.config/doom/org-latex-config.el

# 2. 检查生成的 .tex 文件使用的文档类
head -5 ~/.config/doom/latex-test.tex

# 3. 检查是否包含自定义命令
grep -c "makecover" ~/.config/doom/latex-test.tex
# 应该返回 > 0，当前返回 0

# 4. 对比文件大小
wc -l ~/.config/doom/org-latex-config.el  # 应该是 892 行
wc -l ~/.config/doom/latex-test.tex       # 当前只有 140 行
```

## 总结

**问题**：封面没有生成

**原因**：Org-mode 导出器使用了默认的 "article" 类，而不是自定义的类

**证据**：
1. 生成的 .tex 文件使用 `\documentclass[11pt]{article}`（默认）
2. 文件中不包含任何自定义 LaTeX 代码
3. 文件大小只有 140 行（应该包含 800+ 行的前导代码）

**解决**：确保 `org-latex-config.el` 在导出前被正确加载

**优先级**：
1. 首先检查配置是否加载（方案1、2、3）
2. 如果仍有问题，使用唯一类名（方案4）
3. 检查 Doom Emacs 配置顺序（方案5）

---

## 问题已解决 ✓

### 修复过程

**步骤 1：验证配置加载**
- 确认 `config.el` 中已有加载机制（第186-197行）
- 验证自定义类已注册到 `org-latex-classes`

**步骤 2：修复字体配置错误**
- **问题**：配置中使用了不存在的字体名称（如 `Noto Serif CJK SC Bold`）
- **修复**：简化字体配置，让 XeLaTeX 自动检测粗体样式
- **位置**：`org-latex-config.el` 第137-140行

```latex
% 修复前（错误）
\setCJKmainfont{Noto Serif CJK SC}[
  BoldFont={Noto Serif CJK SC Bold},  % ← 字体不存在
  ...
]

% 修复后（正确）
\setCJKmainfont{Noto Serif CJK SC}  % ← 自动检测
```

**步骤 3：重新导出和编译**
- 重新加载配置：`(load-file "org-latex-config.el")`
- 重新导出：生成 911 行的 .tex 文件（包含完整自定义代码）
- 编译成功：生成 5 页 PDF

### 验证结果

✅ **PDF 成功生成**
- 文件：`latex-test.pdf`
- 页数：5 页
- 大小：80KB

✅ **封面已生成**
- 使用蓝色渐变背景（因为没有 cover.jpg/png/pdf）
- 底部黑色半透明方框
- 白色标题、作者、日期

✅ **文档结构正确**
- 第 1 页：封面（无页码）
- 第 2 页：目录（罗马数字页码）
- 第 3-5 页：正文（阿拉伯数字页码）

✅ **TikZ 代码正常工作**
```latex
\begin{tikzpicture}[remember picture,overlay]
  \shade[top color=blue!30,bottom color=blue!60] ...
  \fill[black,opacity=0.85] ...
\end{tikzpicture}
```

### 如何添加自定义封面图片

如果想使用自定义封面图片而不是渐变背景：

1. 将图片放在 `.org` 文件同目录
2. 命名为 `cover.jpg`、`cover.png` 或 `cover.pdf`
3. 重新导出和编译

优先级：`cover.jpg` > `cover.png` > `cover.pdf` > 渐变背景

### 最终状态

🎉 **封面生成机制完全正常工作**

- 配置文件：正确加载 ✓
- 字体配置：已修复 ✓
- LaTeX 编译：成功 ✓
- 封面显示：正常 ✓
