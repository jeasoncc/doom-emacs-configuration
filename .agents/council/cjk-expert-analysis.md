# 中文排版对齐问题分析 - Dr. CJK

## 问题诊断

通过分析 `org-latex-config.el` 文件，我发现了标题装饰与中文文字不在同一行的根本原因：

### 1. ctex 包配置（第82-96行）
```latex
\usepackage[UTF8,scheme=chinese]{ctex}
```
配置本身是正确的，但缺少关键的基线对齐设置。

### 2. 中文字体设置（第138-148行）
```latex
\setCJKmainfont{Noto Serif CJK SC}[
  BoldFont={Noto Serif CJK SC Bold},
  ...
]
```
字体配置正确，但 CJK 字体的度量特性与西文字体不同：
- **字体高度**：CJK 字符通常占据整个 em-box，而西文字符只占据部分
- **基线位置**：CJK 字体的基线位置与西文字体不同
- **深度（depth）**：CJK 字符的深度通常为零或很小

### 3. 标题装饰代码问题（第764-777行）
```latex
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    \llap{{\color{blue!70}\rule{3pt}{1.2em}}\hspace{0.5em}}#3#4%
  }{...}
}
```

**关键问题**：
- `\rule{3pt}{1.2em}` 使用 `em` 单位，其高度基于当前字体的 em-box
- `\llap` 将装饰放在左侧，但没有考虑 CJK 字体的基线差异
- 装饰的垂直位置默认从基线开始，但 CJK 字符的视觉中心与西文不同

## 根本原因

### CJK 字体度量特性

1. **em-box 占用**：
   - 西文字体：字符高度约为 0.7-0.8em，有明显的 ascender 和 descender
   - CJK 字体：字符几乎占满整个 em-box（接近 1em）

2. **基线位置**：
   - 西文：基线在字符底部约 20-25% 处
   - CJK：基线通常在字符底部约 10-15% 处

3. **视觉中心**：
   - 西文大写字母的视觉中心约在基线上方 0.35em
   - CJK 字符的视觉中心约在基线上方 0.45-0.5em

### 中英文混排的影响

当标题中包含中英文混排时：
```
■ Section Title 中文标题
```
- 方块装饰 `\rule` 从基线开始向上延伸 1.2em
- 英文字符的视觉中心较低
- 中文字符的视觉中心较高
- 导致装饰看起来偏下

## 解决方案

### 方案一：使用 \raisebox 调整装饰位置（推荐）

```latex
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    % 一级标题：左侧蓝色竖条，使用 raisebox 调整垂直位置
    \llap{\raisebox{-0.15em}{{\color{blue!70}\rule{3pt}{1.2em}}}\hspace{0.5em}}#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      % 二级标题：蓝色方块，调整到视觉中心
      \llap{\raisebox{0.1em}{{\color{blue!85}\rule{0.6em}{0.6em}}}\hspace{0.4em}}#3#4%
    }{%
      % 三级及以下：无装饰
      #3#4%
    }%
  }%
}
```

**说明**：
- `\raisebox{-0.15em}` 将竖条向下移动 0.15em，使其与 CJK 字符的视觉中心对齐
- `\raisebox{0.1em}` 将方块向上移动 0.1em，补偿 CJK 字符的基线差异

### 方案二：使用 \strut 确保一致的基线

```latex
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    \llap{{\color{blue!70}\rule[-0.2em]{3pt}{1.2em}}\hspace{0.5em}}\strut#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      \llap{{\color{blue!85}\rule[0.05em]{0.6em}{0.6em}}\hspace{0.4em}}\strut#3#4%
    }{%
      \strut#3#4%
    }%
  }%
}
```

**说明**：
- `\rule[-0.2em]{3pt}{1.2em}` 使用可选参数调整规则的垂直位置
- `\strut` 确保每行有一致的高度和深度

### 方案三：针对 CJK 优化的装饰尺寸

```latex
% 在 ctex 包加载后添加
\ctexset{
  section/format = \sffamily\bfseries\huge\color{black!90}\CJKsetecglue{},
}

% 使用 CJK 字符高度作为参考
\newlength{\cjkcharheight}
\settoheight{\cjkcharheight}{中}

\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    % 使用 CJK 字符高度的 80% 作为装饰高度
    \llap{\raisebox{0.1\cjkcharheight}{{\color{blue!70}\rule{3pt}{0.8\cjkcharheight}}}\hspace{0.5em}}#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      \llap{\raisebox{0.15\cjkcharheight}{{\color{blue!85}\rule{0.5\cjkcharheight}{0.5\cjkcharheight}}}\hspace{0.4em}}#3#4%
    }{%
      #3#4%
    }%
  }%
}
```

### 完整修复代码（推荐使用）

将以下代码替换 `org-latex-config.el` 中的第763-777行：

```latex
% 统一的章节装饰格式（CJK 优化版本）
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    % 一级标题：左侧蓝色竖条
    % raisebox 向下调整 0.15em 以匹配 CJK 字符的视觉中心
    \llap{\raisebox{-0.15em}{{\color{blue!70}\rule{3pt}{1.2em}}}\hspace{0.5em}}%
    \strut#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      % 二级标题：蓝色方块
      % raisebox 向上调整 0.1em 以匹配基线
      \llap{\raisebox{0.1em}{{\color{blue!85}\rule{0.6em}{0.6em}}}\hspace{0.4em}}%
      \strut#3#4%
    }{%
      % 三级及以下：无装饰
      \strut#3#4%
    }%
  }%
}
```

## 中文排版建议

### 1. 字体度量优化

在 ctex 配置中添加：

```latex
\ctexset{
  % 禁用中英文间的自动空格（如果需要更紧凑的排版）
  % autoindent = false,
  
  % 优化标点压缩
  punct = quanjiao,
  
  % 设置中文字体的缩放因子（如果需要调整中英文大小比例）
  % fontset = none,
  % CJKecglue = {\hskip 0.15em plus 0.05em minus 0.05em},
}
```

### 2. 行距和段落优化

当前配置使用 `\linespread{1.3}`，这对中文来说是合适的。但可以进一步优化：

```latex
% 中文文档行距优化（更精确的控制）
\usepackage{setspace}
\setstretch{1.3}

% 或者使用 KOMA-Script 的方式
\KOMAoptions{DIV=12}  % 调整版面分割
```

### 3. 标题与正文的视觉层次

对于中文排版，建议：

```latex
% 一级标题：使用更大的字号和更明显的装饰
\setkomafont{section}{%
  \sffamily\bfseries\Huge\color{black!90}%
  \addfontfeatures{LetterSpace=2.0}%  % 增加字间距（需要 fontspec）
}

% 二级标题：适中的字号
\setkomafont{subsection}{%
  \sffamily\bfseries\LARGE\color{blue!85}%
}

% 三级标题：与正文区分但不过于突出
\setkomafont{subsubsection}{%
  \sffamily\mdseries\Large\color{blue!60}%
}
```

### 4. 中文标点优化

```latex
% 在 ctex 包加载后添加
\xeCJKsetup{
  % 标点压缩
  PunctStyle = quanjiao,
  
  % 禁止在行首的标点
  CheckSingle = true,
  
  % 中英文间距
  CJKecglue = {\hskip 0.15em plus 0.05em minus 0.05em},
}
```

### 5. 测试用例

创建一个测试文件来验证对齐效果：

```org
#+TITLE: 中文排版测试
#+AUTHOR: Dr. CJK

* 一级标题 Section Title
这是正文内容。This is body text.

** 二级标题 Subsection Title  
更多内容。More content.

*** 三级标题 Subsubsection Title
详细说明。Detailed explanation.
```

### 6. 最佳实践总结

1. **始终使用 XeLaTeX**：对中文支持最好
2. **显式配置字体变体**：确保粗体、斜体正常工作
3. **使用 \strut**：确保行高一致性
4. **调整装饰位置**：使用 \raisebox 补偿 CJK 基线差异
5. **测试混排效果**：确保中英文混排时视觉效果良好
6. **注意标点处理**：使用 xeCJK 的标点压缩功能

## 实施步骤

1. 备份当前配置文件
2. 替换 `\sectionlinesformat` 定义（第763-777行）
3. 在 ctex 配置后添加 xeCJK 优化设置
4. 重新编译测试文档
5. 根据实际效果微调 \raisebox 的参数

## 参数调优指南

如果默认的 `-0.15em` 和 `0.1em` 不够理想，可以按以下方式调整：

- **装饰偏上**：增大负值（如 `-0.2em`）
- **装饰偏下**：减小负值或使用正值（如 `-0.1em` 或 `0em`）
- **方块偏上**：减小正值（如 `0.05em`）
- **方块偏下**：增大正值（如 `0.15em`）

建议每次调整 0.05em，直到视觉效果满意为止。
