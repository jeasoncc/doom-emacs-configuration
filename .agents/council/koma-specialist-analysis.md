# KOMA-Script Specialist Analysis

## 当前实现审查

### 标题格式命令

**位置**: org-latex-config.el:695-723

当前使用了 `\RedeclareSectionCommand` 来配置间距：

```latex
\RedeclareSectionCommand[
  beforeskip=2.5em,
  afterskip=1em,
  runin=false
]{section}
```

这部分使用**正确**，符合 KOMA-Script 规范。

### 装饰实现

**关键问题识别**：

#### 1. `\sectionlinesformat` 的作用域问题 (行702-704)

```latex
\renewcommand{\sectionlinesformat}[4]{%
  \hspace*{-1em}{\color{blue!70}\rule{3pt}{1.2em}}\hspace{0.5em}#3#4%
}
```

**问题**：`\sectionlinesformat` 是一个**全局格式化命令**，默认应用于：
- `\section`
- `\subsection` 
- `\subsubsection`

当前实现会导致**所有三个级别**都显示左侧竖条装饰，而不仅仅是 section。

#### 2. `\subsectionformat` 被覆盖 (行714-716)

```latex
\renewcommand{\subsectionformat}{%
  {\color{blue!85}\rule{0.6em}{0.6em}}\hspace{0.4em}%
}
```

**问题**：由于 `\sectionlinesformat` 已经控制了格式，`\subsectionformat` 的定义**不会生效**。`\subsectionformat` 只在默认的 `\sectionlinesformat` 实现中被调用。

### 编号控制

**位置**: org-latex-config.el:677, 687-691

```latex
\setcounter{secnumdepth}{5}  % 行677：所有级别都编号

\renewcommand{\thesection}{}        % 行687：清空section编号显示
\renewcommand{\thesubsection}{}     % 行688：清空subsection编号显示
\renewcommand{\thesubsubsection}{\arabic{subsubsection}}  % 行689
```

**问题**：这是一种**非标准的混合方法**：
- `secnumdepth=5` 告诉 KOMA-Script 生成所有级别的编号
- `\thesection{}` 等命令隐藏编号的**显示**

这种方法虽然能工作，但会导致：
1. 内部计数器仍在运行（浪费资源）
2. 交叉引用可能出现问题
3. 不符合 KOMA-Script 的设计理念

## 问题识别

### 主要问题

1. **装饰元素应用到所有级别**
   - `\sectionlinesformat` 的全局重定义导致竖条出现在所有标题上
   - `\subsectionformat` 定义被忽略

2. **编号控制方法不规范**
   - 使用 `\thesection{}` 隐藏编号而非禁用编号生成
   - 应该使用 `secnumdepth` 来控制

3. **缺少级别判断逻辑**
   - 需要在 `\sectionlinesformat` 内部判断当前是哪个级别
   - 根据级别应用不同的装饰

## KOMA-Script最佳实践建议

### 1. 使用 `secnumdepth` 控制编号

```latex
% 只有 subsubsection 及以下有编号
% section=1, subsection=2, subsubsection=3
\setcounter{secnumdepth}{2}  % 0=chapter, 1=section, 2=subsection
                              % 设为2表示：section和subsection无编号，subsubsection开始有编号
```

**注意**：对于 scrartcl 文档类：
- `secnumdepth=-1`: 所有标题无编号
- `secnumdepth=0`: section 无编号，subsection 及以下无编号
- `secnumdepth=1`: section 有编号，subsection 无编号
- `secnumdepth=2`: section 和 subsection 有编号，subsubsection 无编号
- `secnumdepth=3`: 到 subsubsection 都有编号

**用户需求**：section、subsection、subsubsection 都无编号

**正确设置**：`\setcounter{secnumdepth}{2}` 然后清空 `\thesubsubsection`

或者更简单：`\setcounter{secnumdepth}{-1}` 禁用所有编号

### 2. 在 `\sectionlinesformat` 内部判断级别

```latex
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    % 一级标题：左侧竖条
    \hspace*{-1em}{\color{blue!70}\rule{3pt}{1.2em}}\hspace{0.5em}#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      % 二级标题：方块
      {\color{blue!85}\rule{0.6em}{0.6em}}\hspace{0.4em}#3#4%
    }{%
      % 三级及以下：无装饰
      #3#4%
    }%
  }%
}
```

需要 `etoolbox` 包提供 `\ifstr` 命令。

### 3. 或者使用 `\sectionformat` 系列命令

更符合 KOMA-Script 理念的方法：

```latex
% 一级标题装饰
\renewcommand{\sectionformat}{%
  \hspace*{-1em}{\color{blue!70}\rule{3pt}{1.2em}}\hspace{0.5em}%
}

% 二级标题装饰
\renewcommand{\subsectionformat}{%
  {\color{blue!85}\rule{0.6em}{0.6em}}\hspace{0.4em}%
}

% 三级标题：使用默认格式（编号+点+空格）
% 如果不需要编号，则：
\renewcommand{\subsubsectionformat}{}
```

**但是**：这些 `*format` 命令只在默认的 `\sectionlinesformat` 中被调用。如果重定义了 `\sectionlinesformat`，就需要手动调用它们。

## 代码修复

### 方案A：使用 `secnumdepth` + 条件判断（推荐）

```latex
% ---- 标题格式设置（KOMA-Script 原生） ----
% 所有标题都不显示编号
\setcounter{secnumdepth}{-1}
\setcounter{tocdepth}{3}

% ===================================================================
% ===  章节装饰：专家优化的视觉层次系统                              ===
% ===================================================================

% 需要 etoolbox 包来使用 \ifstr
\usepackage{etoolbox}

% 一级标题：无编号，左侧蓝色竖条装饰
\setkomafont{section}{\sffamily\bfseries\huge\color{black!90}}
\RedeclareSectionCommand[
  beforeskip=2.5em,
  afterskip=1em,
  runin=false
]{section}

% 二级标题：无编号，蓝色方块装饰
\setkomafont{subsection}{\sffamily\bfseries\LARGE\color{blue!85}}
\RedeclareSectionCommand[
  beforeskip=1.8em,
  afterskip=0.7em
]{subsection}

% 三级标题：无编号，常规字重
\setkomafont{subsubsection}{\sffamily\mdseries\Large\color{blue!60}}
\RedeclareSectionCommand[
  beforeskip=1.2em,
  afterskip=0.5em
]{subsubsection}

% 统一的装饰格式，根据级别判断
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    % 一级标题：左侧蓝色竖条
    \hspace*{-1em}{\color{blue!70}\rule{3pt}{1.2em}}\hspace{0.5em}#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      % 二级标题：蓝色方块
      {\color{blue!85}\rule{0.6em}{0.6em}}\hspace{0.4em}#3#4%
    }{%
      % 三级及以下：无装饰，只显示标题文本
      #3#4%
    }%
  }%
}
```

### 方案B：分别重定义各级别格式（更灵活）

```latex
% ---- 标题格式设置（KOMA-Script 原生） ----
\setcounter{secnumdepth}{-1}  % 所有标题无编号
\setcounter{tocdepth}{3}

% 需要 xpatch 包
\usepackage{xpatch}

% 一级标题设置
\setkomafont{section}{\sffamily\bfseries\huge\color{black!90}}
\RedeclareSectionCommand[
  beforeskip=2.5em,
  afterskip=1em,
  runin=false
]{section}

% 一级标题专用格式命令
\renewcommand*{\sectionformat}{%
  \hspace*{-1em}{\color{blue!70}\rule{3pt}{1.2em}}\hspace{0.5em}%
}

% 二级标题设置
\setkomafont{subsection}{\sffamily\bfseries\LARGE\color{blue!85}}
\RedeclareSectionCommand[
  beforeskip=1.8em,
  afterskip=0.7em
]{subsection}

% 二级标题专用格式命令
\renewcommand*{\subsectionformat}{%
  {\color{blue!85}\rule{0.6em}{0.6em}}\hspace{0.4em}%
}

% 三级标题设置
\setkomafont{subsubsection}{\sffamily\mdseries\Large\color{blue!60}}
\RedeclareSectionCommand[
  beforeskip=1.2em,
  afterskip=0.5em
]{subsubsection}

% 三级标题无装饰
\renewcommand*{\subsubsectionformat}{}

% 保持默认的 \sectionlinesformat，让它调用各级别的 *format 命令
% 或者明确定义：
\renewcommand{\sectionlinesformat}[4]{%
  #3#4%  % #3是编号部分（已通过*format命令处理），#4是标题文本
}
```

### 关键差异说明

**方案A**：
- 在 `\sectionlinesformat` 内部用条件判断处理所有级别
- 需要 `etoolbox` 包
- 更集中，所有装饰逻辑在一处

**方案B**：
- 使用各级别的 `*format` 命令
- 需要确保 `\sectionlinesformat` 调用 `#3`（包含装饰）
- 更模块化，符合 KOMA-Script 设计

### 推荐：方案A

原因：
1. 更直观，装饰逻辑集中
2. 不依赖 `\sectionlinesformat` 的默认实现
3. 更容易调试和维护

### 需要修改的具体行

**删除**：
- 行687-691（`\renewcommand{\thesection}{}` 等）

**修改**：
- 行677：`\setcounter{secnumdepth}{-1}` （从5改为-1）
- 行702-704：替换为方案A的条件判断版本
- 行714-716：删除（`\subsectionformat` 定义）

**添加**：
- 在导言区添加 `\usepackage{etoolbox}`（如果尚未加载）
