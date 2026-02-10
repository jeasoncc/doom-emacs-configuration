# 如何让 AI 持续读取项目指南

## 方法 1：使用 .opencode-instructions.md（推荐）

已创建文件：`~/.config/doom/.opencode-instructions.md`

这个文件包含：
- 项目概述和当前状态
- 文件结构说明
- Git 提交规范
- 配置修改规则
- AI 工作指南
- 禁止操作列表

**AI 会在以下情况读取此文件**：
- 开始新的对话时
- 用户提到项目相关问题时
- 需要了解项目上下文时

## 方法 2：在每次对话开始时提醒 AI

在对话开始时说：
```
请先阅读 .opencode-instructions.md 文件
```

## 方法 3：使用 README.md

创建标准的 README.md：
```bash
cd ~/.config/doom
ln -s .opencode-instructions.md README.md
```

这样 AI 会自动读取 README.md 作为项目上下文。

## 方法 4：使用 Git 提交模板

创建 `.gitmessage` 模板：
```bash
cd ~/.config/doom
cat > .gitmessage << 'EOF'
[normal/abnormal] 

# 提交规范：
# [normal] - 功能正常工作，测试通过
# [abnormal] - 临时修复，需要进一步测试
#
# 请描述：
# - 修改了什么
# - 为什么修改
# - 如何测试
EOF

git config commit.template .gitmessage
```

## 方法 5：使用项目配置文件

创建 `.opencode/config.json`（如果 OpenCode 支持）：
```json
{
  "instructions": ".opencode-instructions.md",
  "context_files": [
    "config.el",
    "org-latex-config.el"
  ],
  "conventions": {
    "commit_format": "[normal|abnormal] message"
  }
}
```

## 当前设置

已完成：
- ✅ 创建了 `.opencode-instructions.md`
- ✅ 包含完整的项目上下文
- ✅ 定义了 AI 工作规范
- ✅ 列出了禁止操作

## 使用建议

1. **每次开始新对话时**：
   ```
   请阅读 .opencode-instructions.md，然后帮我...
   ```

2. **修改配置时**：
   AI 会自动参考指南中的规则

3. **定期更新指南**：
   当项目有重大变化时，更新 `.opencode-instructions.md`

4. **提交指南更新**：
   ```bash
   ./git-commit-with-status.sh normal "更新 AI 助手指南"
   ```

## 与 KIRO 的对比

**KIRO 方式**：
- 可能使用特定的配置文件
- 可能有专门的 context 管理

**OpenCode 方式**：
- 使用标准的 Markdown 文件
- 文件名约定：`.opencode-instructions.md` 或 `README.md`
- 更灵活，可以随时编辑

## 验证 AI 是否读取了指南

在对话中问 AI：
```
你知道这个项目的 Git 提交规范吗？
```

如果 AI 回答提到 `[normal]` 和 `[abnormal]`，说明它读取了指南。

## 故障排除

如果 AI 没有读取指南：
1. 明确要求：`请先阅读 .opencode-instructions.md`
2. 检查文件是否存在：`ls -la ~/.config/doom/.opencode-instructions.md`
3. 在对话中引用指南内容
