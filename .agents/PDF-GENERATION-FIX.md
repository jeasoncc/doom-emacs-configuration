# PDF生成失败修复指南

## 问题原因
字体配置使用了显式的粗体字体名称（如 `Noto Serif CJK SC Bold`），但系统中实际的字体样式名称是 `Bold`，导致XeLaTeX无法找到字体。

## 已修复
✅ 改为自动检测方式，让XeLaTeX自动查找Bold样式

## 下一步操作

### 1. 重新加载Emacs配置

在Emacs中执行以下命令之一：

**方法A：快速重载（推荐）**
```
M-x doom/reload
```

**方法B：重启Emacs**
关闭并重新打开Emacs

### 2. 重新导出PDF

1. 打开你的org文件（UM对接技术方案.org）
2. 按 `C-c C-e l p` 导出为PDF
3. 等待编译完成

### 3. 如果仍然失败

查看错误日志：
```
C-c C-e l l  (导出LaTeX文件)
```

然后在终端手动编译查看详细错误：
```bash
cd /path/to/your/org/file
xelatex -shell-escape UM对接技术方案.tex
```

### 4. 常见问题排查

**问题1：找不到字体**
```bash
# 检查字体是否安装
fc-list | grep -i "noto.*cjk.*sc"
```

**问题2：minted包错误**
```bash
# 检查Pygments是否安装
which pygmentize
```

**问题3：编译超时**
- 第一次编译可能较慢，请耐心等待
- 如果超过5分钟，按 `C-g` 取消，然后重试

## 测试用例

如果你想先测试配置是否正常，可以使用测试文件：

```bash
cd ~/.config/doom
emacs latex-test.org
# 然后按 C-c C-e l p 导出
```

## 配置状态

- ✅ 字体配置：已修复
- ✅ CJK对齐：已优化
- ✅ 表格支持：已增强
- ✅ URL断行：已添加
- ✅ 标点优化：已配置

配置文件：`~/.config/doom/org-latex-config.el` (934行)
