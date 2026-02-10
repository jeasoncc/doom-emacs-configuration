# Doom Emacs PDF 导出配置使用说明

## 配置概述

你的 Doom Emacs 配置文件（`~/.config/doom/config.el`）已经包含了完整的 PDF 导出美化配置。

## 功能特性

### ✅ 1. 美化封面
- **蓝色渐变背景**：默认使用蓝色渐变作为封面背景
- **底部黑色方框**：宽度 100%，高度为页面的 1/5，从底部开始
- **标题/作者/日期**：白色文字显示在黑色方框中
- **支持自定义背景图片**：可以替换为你自己的图片

### ✅ 2. 标题编号规则
| 标题级别 | Org 语法 | 是否编号 | 是否有下划线 | 编号格式 |
|---------|---------|---------|------------|---------|
| 一级    | `*`     | ❌ 否   | ✅ 是      | -       |
| 二级    | `**`    | ❌ 否   | ❌ 否      | -       |
| 三级    | `***`   | ✅ 是   | ❌ 否      | 1, 2, 3 |
| 四级    | `****`  | ✅ 是   | ❌ 否      | 1.1, 1.2 |
| 五级    | `*****` | ✅ 是   | ❌ 否      | 1.1.1   |

### ✅ 3. 表格美化
- 使用 **booktabs** 样式，专业美观
- **表头和内容列宽一致**
- 行高设置为 1.5 倍，易于阅读
- 支持斑马纹效果（奇偶行不同颜色）

### ✅ 4. 图片限制
- 自动限制图片高度不超过页面的 **75%**
- 保持图片宽高比
- 避免图片跨页问题

### ✅ 5. 目录美化
- 清晰的层级结构
- 一级标题：粗体大字
- 二级标题：正常大小
- 三级标题：小字体
- 美观的点线连接

## 使用方法

### 基本使用

在你的 `.org` 文件开头添加以下配置：

```org
#+TITLE: 你的文档标题
#+AUTHOR: 你的名字
#+DATE: 2026-02-10
#+OPTIONS: toc:t num:nil
```

然后按 `C-c C-e l p` 导出为 PDF。

### 使用自定义背景图片

如果你想使用自己的背景图片作为封面，在文档中添加以下 LaTeX 头部命令：

```org
#+LATEX_HEADER: \renewcommand{\makecover}[3]{\begin{titlepage}\AddToShipoutPictureBG*{\includegraphics[width=\paperwidth,height=\paperheight]{/path/to/your/image.jpg}}\AddToShipoutPictureBG*{\AtPageLowerLeft{\begin{tikzpicture}\fill[black,opacity=0.8] (0,0) rectangle (\paperwidth,0.2\paperheight);\end{tikzpicture}}}\null\vfill\begin{center}\color{white}{\Huge\bfseries #1\par}\vspace{1cm}{\Large #2\par}\vspace{0.5cm}{\large \today\par}\end{center}\vspace{0.1\paperheight}\end{titlepage}\clearpage}
```

将 `/path/to/your/image.jpg` 替换为你的图片路径。

**背景图片建议**：
- 分辨率：至少 1920x1080
- 格式：JPG 或 PNG
- 内容：避免过于复杂的图案，确保底部文字清晰可读

## 示例文档

参考测试文档：`~/.config/doom/test-pdf-export.org`

### 标题示例

```org
* 第一章：概述          ← 无编号，有下划线

** 1.1 背景            ← 无编号，无下划线

*** 具体背景一          ← 编号为 1
*** 具体背景二          ← 编号为 2

**** 详细说明          ← 编号为 2.1

***** 更详细的说明      ← 编号为 2.1.1
```

### 表格示例

```org
#+CAPTION: 表格标题
| 列1 | 列2 | 列3 |
|-----+-----+-----|
| A   | B   | C   |
| D   | E   | F   |
```

### 图片示例

```org
#+CAPTION: 图片标题
#+ATTR_LATEX: :width 0.8\linewidth
[[./image.png]]
```

## 导出步骤

1. 打开你的 `.org` 文件
2. 按 `C-c C-e` 打开导出菜单
3. 按 `l` 选择 LaTeX 导出
4. 按 `p` 导出为 PDF
5. 等待编译完成（可能需要几秒到几十秒）
6. PDF 文件会生成在同一目录下

## 自定义配置

### 修改封面颜色

编辑 `~/.config/doom/config.el`，找到：

```latex
\fill[top color=blue!30, bottom color=blue!60]
```

修改颜色值：
- 红色渐变：`top color=red!30, bottom color=red!60`
- 绿色渐变：`top color=green!30, bottom color=green!60`
- 紫色渐变：`top color=purple!30, bottom color=purple!60`

### 修改页边距

找到：

```latex
\geometry{top=0.8in,bottom=0.8in,left=0.8in,right=0.8in}
```

根据需要调整数值。

### 修改图片最大高度

找到：

```latex
\setkeys{Gin}{width=\linewidth,height=0.75\textheight,keepaspectratio}
```

将 `0.75` 改为其他值：
- `0.5` = 50% 页面高度
- `0.8` = 80% 页面高度
- `0.9` = 90% 页面高度

### 修改表格行高

找到：

```latex
\renewcommand{\arraystretch}{1.5}
```

调整数值：
- `1.0` = 正常行高
- `1.5` = 1.5 倍行高（当前设置）
- `2.0` = 2 倍行高

## 常见问题

### Q1: 导出时报错 "xelatex not found"

**解决方法**：确保已安装 TeX Live

```bash
# Arch Linux
sudo pacman -S texlive-core texlive-latexextra texlive-langchinese

# Ubuntu/Debian
sudo apt-get install texlive-full
```

### Q2: 中文显示为方框

**解决方法**：安装中文字体支持

```bash
# Arch Linux
sudo pacman -S texlive-langchinese

# Ubuntu
sudo apt-get install texlive-lang-chinese
```

### Q3: 封面背景图片不显示

**检查**：
1. 图片路径是否正确（使用绝对路径）
2. 图片格式是否支持（推荐 JPG 或 PNG）
3. 图片文件是否存在

### Q4: 表格超出页面宽度

**解决方法**：
1. 减少列数
2. 使用缩写
3. 在表格前添加 `#+ATTR_LATEX: :font \small`

### Q5: 如何不显示目录？

在文档开头设置：

```org
#+OPTIONS: toc:nil
```

### Q6: 如何让所有标题都有编号？

在文档开头设置：

```org
#+OPTIONS: num:t
```

但这会让所有标题都有编号，不符合当前的 1-2 级无编号的设计。

### Q7: 编译时间太长

**原因**：使用了 minted 代码高亮，需要 `-shell-escape` 选项

**解决方法**：这是正常的，第一次编译会慢一些，后续编译会快很多。

## 重新加载配置

修改配置文件后，需要重新加载：

1. 在 Emacs 中按 `SPC h r r`（或 `M-x doom/reload`）
2. 或者重启 Emacs

## 测试配置

使用提供的测试文档验证配置：

```bash
# 在 Emacs 中打开测试文档
emacs ~/.config/doom/test-pdf-export.org

# 按 C-c C-e l p 导出 PDF
```

## 技术支持

如果遇到问题：

1. 检查 `*Messages*` 缓冲区的错误信息（`SPC b m`）
2. 查看生成的 `.tex` 文件是否正确
3. 手动运行 xelatex 命令查看详细错误：
   ```bash
   cd /path/to/your/org/file
   xelatex -shell-escape your-document.tex
   ```

## 配置文件位置

- **主配置文件**：`~/.config/doom/config.el`
- **测试文档**：`~/.config/doom/test-pdf-export.org`
- **使用说明**：`~/.config/doom/PDF导出配置使用说明.md`

## 更新日志

- **2026-02-10**：完成所有功能配置
  - 美化封面（支持背景图片）
  - 自定义标题编号（1-2 级无编号，3 级起有编号）
  - 一级标题下划线，二级标题无下划线
  - 美化表格样式
  - 限制图片高度
  - 美化目录样式
