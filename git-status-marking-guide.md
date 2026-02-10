# Git 提交状态标记系统

## 概述

这个系统为每次 git 提交添加状态标记，帮助追踪提交的质量和稳定性。

## 状态类型

- **[normal]** - 正常提交，功能正常工作，测试通过
- **[abnormal]** - 异常提交，临时修复，需要进一步测试或改进

## 使用方法

### 方法 1：使用辅助脚本（推荐）

```bash
cd ~/.config/doom

# 正常提交
./git-commit-with-status.sh normal "修复了 PDF 导出问题"

# 异常提交（临时修复）
./git-commit-with-status.sh abnormal "临时修复，需要进一步测试"
```

### 方法 2：手动添加状态标记

```bash
git commit -m "[normal] 修复了 PDF 导出问题"
git commit -m "[abnormal] 临时修复，需要进一步测试"
```

### 方法 3：创建 Git 别名

在 `~/.gitconfig` 中添加：

```ini
[alias]
    cn = "!f() { git commit -m \"[normal] $1\"; }; f"
    ca = "!f() { git commit -m \"[abnormal] $1\"; }; f"
```

然后使用：

```bash
git cn "修复了 PDF 导出问题"
git ca "临时修复，需要进一步测试"
```

## Git Hook

已安装 `commit-msg` hook，会自动验证提交信息格式。

如果提交信息不符合格式，会提示错误：

```
错误: 提交信息必须以 [normal] 或 [abnormal] 开头
```

## 查看提交历史

### 查看所有正常提交

```bash
git log --oneline --grep="^\[normal\]"
```

### 查看所有异常提交

```bash
git log --oneline --grep="^\[abnormal\]"
```

### 统计提交状态

```bash
# 统计正常提交数量
git log --oneline --grep="^\[normal\]" | wc -l

# 统计异常提交数量
git log --oneline --grep="^\[abnormal\]" | wc -l
```

## 示例

### 正常工作流程

```bash
# 1. 修改代码
vim config.el

# 2. 测试功能
emacs test.org  # 测试 PDF 导出

# 3. 如果测试通过，标记为 normal
./git-commit-with-status.sh normal "优化了 PDF 导出配置"

# 4. 如果测试失败或是临时修复，标记为 abnormal
./git-commit-with-status.sh abnormal "临时禁用某个功能，需要进一步调试"
```

### 查看最近的提交状态

```bash
git log --oneline -10
```

输出示例：
```
a1b2c3d [normal] 优化了 PDF 导出配置
e4f5g6h [abnormal] 临时禁用某个功能
i7j8k9l [normal] 修复了 ob-bun 问题
```

## 禁用 Hook（如果需要）

如果需要临时禁用验证：

```bash
# 方法 1：使用 --no-verify
git commit --no-verify -m "不带状态标记的提交"

# 方法 2：删除 hook
rm ~/.config/doom/.git/hooks/commit-msg
```

## 最佳实践

1. **[normal]** 用于：
   - 功能正常工作
   - 测试通过
   - 代码审查通过
   - 可以安全部署

2. **[abnormal]** 用于：
   - 临时修复
   - 实验性更改
   - 需要进一步测试
   - 已知有问题但暂时可用

3. **定期审查**：
   - 定期查看 abnormal 提交
   - 将临时修复转换为正式解决方案
   - 清理或修复异常提交

## 迁移现有提交

如果想为现有提交添加状态标记，可以使用 `git rebase -i` 重写历史（谨慎使用）：

```bash
# 交互式 rebase 最近 5 个提交
git rebase -i HEAD~5

# 在编辑器中，将 pick 改为 reword
# 然后为每个提交添加 [normal] 或 [abnormal] 前缀
```

**注意**：只在本地分支上重写历史，不要重写已推送的提交。
