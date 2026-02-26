# 快速使用指南

## 新增功能速查

### 1. 预设表格样式（最常用）

```org
# 三列表格：描述-数据-数据
#+ATTR_LATEX: :environment table3lcc
| 描述 | 值1 | 值2 |

# 两列表格：对比
#+ATTR_LATEX: :environment table2ll
| 项目A | 项目B |

# 四列表格：ID-描述-状态-优先级
#+ATTR_LATEX: :environment table4clcc
| ID | 描述 | 状态 | 优先级 |
```

### 2. 长URL处理

```org
#+ATTR_LATEX: :environment tabularx :width \linewidth :align Lc
| URL | 说明 |
| \url{https://github.com/very/long/url/path} | 自动断行 |
```

### 3. 跨页表格

```org
#+ATTR_LATEX: :environment longtable :align l|p{10cm}|c
| 序号 | 描述 | 状态 |
| 1 | ... | ✓ |
... (50行数据)
```

### 4. 横向页面（宽表格）

```org
#+LATEX: \begin{landscape}
#+ATTR_LATEX: :environment tabularx :width \linewidth :align LLLLLLLL
| 列1 | 列2 | 列3 | 列4 | 列5 | 列6 | 列7 | 列8 |
#+LATEX: \end{landscape}
```

## 测试命令

```bash
# 1. 重新加载Emacs配置
# 在Emacs中执行: M-x doom/reload

# 2. 测试导出
# 打开latex-test.org，执行: C-c C-e l p

# 3. 检查PDF
evince latex-test.pdf
```

## 问题排查

如果遇到问题：

1. **封面未生成** → 检查字体是否安装
2. **表格溢出** → 确认使用了大写L/C/R列类型
3. **标题装饰错位** → 重新编译PDF
4. **列表不换行** → 检查rightmargin参数

## 文档位置

- 配置文件：`~/.config/doom/org-latex-config.el`
- 专家分析：`~/.config/doom/.agents/council/`
- 实施报告：`~/.config/doom/.agents/council/optimization-implementation-report.md`
