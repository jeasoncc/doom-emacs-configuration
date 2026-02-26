# PlantUML AI 调试指南

## 重新加载配置

在Emacs中执行以下命令：

```
M-x eval-buffer
```

或者：

```
M-x load-file RET ~/.config/doom/plantuml-ai.el RET
```

## 测试步骤

1. 打开一个org文档
2. 按 `SPC n p`
3. 观察minibuffer底部的消息

## 预期的消息流程

1. "正在分析整个文档内容并生成PlantUML..."
2. "正在调用AI API..."
3. "AI响应成功，正在生成PlantUML..."
4. "提取的PlantUML代码长度: XXX"
5. "PlantUML代码生成成功，正在插入..."
6. "PlantUML代码已插入，按 C-c C-c 执行生成图片"

## 如果出错

查看 `*Messages*` buffer：
```
M-x view-echo-area-messages
```

或者按 `SPC h e` 查看消息历史。

## 手动测试API

在终端运行：
```bash
curl -X POST http://localhost:9881/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer kiro-claude-api-2026" \
  -d '{"model":"claude-sonnet-4.5","messages":[{"role":"user","content":"生成一个简单的PlantUML时序图，只返回代码"}]}'
```
