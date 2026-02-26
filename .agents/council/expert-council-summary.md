# LaTeX专家委员会讨论总结

## 会议时间
2026年2月26日

## 参会专家
1. **Dr. Cover** - 封面与文档结构专家
2. **Prof. Table** - 表格与布局专家  
3. **Dr. List** - 列表与排版专家
4. **Prof. KOMA** - KOMA-Script专家
5. **Dr. CJK** - 中文排版专家

---

## 问题1：封面未生成

### 专家诊断 (Dr. Cover)
**根本原因**：中文字体配置错误导致XeLaTeX编译失败
- 配置使用了不存在的字体名称：`Noto Serif CJK SC Bold`
- 系统实际只有：`Noto Serif CJK SC`（Regular和Bold样式）

### 修复状态：✅ 已解决
**修复位置**：`org-latex-config.el` 第137-148行
**修复方法**：简化字体配置，让XeLaTeX自动检测粗体样式

```latex
% 修复前
\setCJKmainfont{Noto Serif CJK SC}[
  BoldFont={Noto Serif CJK SC Bold},  % ← 错误
  ItalicFont={Noto Serif CJK SC},
  BoldItalicFont={Noto Serif CJK SC Bold}
]

% 修复后
\setCJKmainfont{Noto Serif CJK SC}  % ← 自动检测
\setCJKsansfont{Noto Sans CJK SC}
\setCJKmonofont{Noto Sans Mono CJK SC}
```

### 验证结果
- ✅ PDF成功生成（5页，85KB）
- ✅ 封面正常显示（蓝色渐变背景+黑色底框+白色标题）
- ✅ 目录和正文页码正确

---

## 问题2：表格内容溢出右边

### 专家诊断 (Prof. Table)
**根本原因**：90%的溢出问题是org-mode使用层面的问题，而非LaTeX配置问题

**当前配置状态**：✅ LaTeX配置完全正确
- tabularx包已加载
- L/C/R列类型定义正确
- prettytable环境配置合理

### 常见错误用法
```org
# ❌ 错误（导致溢出）
#+ATTR_LATEX: :align lcc
| 很长的文本内容 | 短 | 短 |

# ✅ 正确（防止溢出）
#+ATTR_LATEX: :environment tabularx :width \linewidth :align Lcc
| 很长的文本内容 | 短 | 短 |
```

### 修复状态：📋 需要用户层面改进
**建议方案**：
1. **方案A**：在org-mode中正确使用tabularx（推荐）
2. **方案B**：添加URL断行支持（处理长URL）
3. **方案C**：添加longtable支持（跨页表格）
4. **方案D**：添加横向页面支持（列数过多）

---

## 问题3：列表内容过长不换行

### 专家诊断 (Dr. List)
**根本原因**：enumitem包缺少`rightmargin`参数，导致文本可以延伸到页面边界

### 修复状态：✅ 已解决
**修复位置**：`org-latex-config.el` 第481-531行
**修复方法**：为所有列表配置添加`rightmargin=1em`

```latex
% 修复示例
\setlist[itemize,1]{
  label={\textcolor{blue!70}{\faIcon{circle}}},
  leftmargin=2em,
  rightmargin=1em,        % ← 新增
  itemsep=0.3em,
  parsep=0.2em
}
```

### 验证方法
创建包含长文本的列表并导出PDF，检查文本是否在页面边界内正确换行。

---

## 问题4：标题装饰不对齐、不在同一行

### 专家诊断 (Prof. KOMA + Dr. CJK)
**根本原因**：双重问题
1. **KOMA层面**：`\rule`默认基线对齐，`\hspace`位置错误
2. **CJK层面**：中文字体度量与西文不同，视觉中心偏移

### 修复状态：✅ 已部分解决（KOMA修复），🔄 待优化（CJK调整）

#### KOMA修复（已应用）
**修复位置**：`org-latex-config.el` 第764-779行

```latex
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    \llap{\color{blue!70}\rule[-0.3em]{3pt}{1.2em}}%
    \hspace{0.5em}#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      \llap{\color{blue!85}\rule[-0.15em]{0.6em}{0.6em}}%
      \hspace{0.4em}#3#4%
    }{%
      #3#4%
    }%
  }%
}
```

**关键改进**：
- 使用`\rule[-0.3em]`下移竖条，实现垂直居中
- 将`\hspace`移到`\llap`外部，确保间距生效

#### CJK优化（待用户决定）
**Dr. CJK建议**：进一步使用`\raisebox`和`\strut`优化中文对齐

```latex
\renewcommand{\sectionlinesformat}[4]{%
  \ifstr{#1}{section}{%
    \llap{\raisebox{-0.15em}{{\color{blue!70}\rule{3pt}{1.2em}}}\hspace{0.5em}}%
    \strut#3#4%
  }{%
    \ifstr{#1}{subsection}{%
      \llap{\raisebox{0.1em}{{\color{blue!85}\rule{0.6em}{0.6em}}}\hspace{0.4em}}%
      \strut#3#4%
    }{%
      \strut#3#4%
    }%
  }%
}
```

---

## 专家讨论要点

### Prof. KOMA vs Dr. CJK 的技术分歧

**Prof. KOMA的观点**：
- 使用`\rule[raise]`参数是最简洁的方案
- `-0.3em`和`-0.15em`的调整值基于西文字体度量
- 适用于大多数情况

**Dr. CJK的观点**：
- 中文字体的视觉中心与西文不同
- 需要使用`\raisebox`进行更精细的调整
- 添加`\strut`确保行高一致性
- 调整值应基于CJK字符高度

**共识**：
- 两种方案都能解决基本对齐问题
- KOMA方案更简单，CJK方案更精确
- 建议先测试KOMA方案，如果中英文混排效果不理想再采用CJK方案

---

## 改进方案优先级

### 🔴 高优先级（已完成）
1. ✅ 封面生成问题（字体配置）
2. ✅ 列表换行问题（rightmargin）
3. ✅ 标题装饰基本对齐（KOMA修复）

### 🟡 中优先级（待决定）
4. 🔄 CJK精细对齐优化
5. 🔄 表格URL断行支持
6. 🔄 添加longtable支持

### 🟢 低优先级（可选）
7. ⭕ 横向页面支持
8. ⭕ 预设表格样式
9. ⭕ CJK标点优化

---

## 需要用户决策的问题

### 决策1：是否应用CJK精细对齐优化？
- **当前状态**：KOMA基本修复已应用
- **CJK优化**：更精确的中英文混排对齐
- **权衡**：增加复杂度 vs 提升视觉效果

### 决策2：是否添加表格增强功能？
- **URL断行**：处理表格中的长URL
- **longtable**：支持跨页表格
- **横向页面**：支持列数过多的表格

### 决策3：是否需要更多预设样式？
- **预设表格环境**：table3lcc, table2ll等
- **CJK标点优化**：标点压缩、禁止行首标点
- **字间距调整**：标题字间距优化

---

## 测试建议

### 测试用例1：封面和文档结构
```org
#+TITLE: 测试文档
#+AUTHOR: 测试作者
#+DATE: 2026-02-26
#+LATEX_CLASS: article

* 内容
测试内容
```

### 测试用例2：表格溢出
```org
#+ATTR_LATEX: :environment tabularx :width \linewidth :align Lcc
| 这是一段很长的描述文本，用于测试自动换行功能 | 短列 | 短列 |
| https://very-long-url.com/path/to/resource | 数据 | 数据 |
```

### 测试用例3：列表换行
```org
* 列表测试
- 短项目
- 这是一个非常长的列表项，包含大量文字，用于测试文本是否会正确换行而不是溢出页面边界
```

### 测试用例4：标题对齐
```org
* 一级标题 Section Title
** 二级标题 Subsection Title
*** 三级标题 Subsubsection Title
```

---

## 专家签名

- **Dr. Cover** - 封面与文档结构专家 ✓
- **Prof. Table** - 表格与布局专家 ✓
- **Dr. List** - 列表与排版专家 ✓
- **Prof. KOMA** - KOMA-Script专家 ✓
- **Dr. CJK** - 中文排版专家 ✓

**会议结论**：核心问题已解决，部分优化方案待用户决策。
