# Mermaid to Excalidraw 转换改进说明

## 改进内容

你的 `SPC n M x` 工作流程已经升级，现在使用更智能的 AI 提示来理解 Mermaid 语法。

### 之前的问题

旧版本的 `mermaid-to-excalidraw-bridge.js` 直接把 Mermaid 代码当作普通文本传给 AI，导致：
- AI 无法正确理解 Mermaid 语法
- 生成的图表结构不准确
- 图表质量较差

### 现在的改进

新版本使用专门的转换逻辑：
1. ✅ AI 能正确解析 Mermaid 语法结构
2. ✅ 生成更准确的图表布局
3. ✅ 支持中文字体优化
4. ✅ 更高分辨率输出（2400px 宽度）
5. ✅ 手绘风格的 Excalidraw 效果

## 使用方法

### 在 Org-mode 中使用（保持原有工作流程）

1. 在 Org-mode 文档中创建 Mermaid 代码块：

```org
#+begin_src mermaid
flowchart TD
    A[开始] --> B{判断条件}
    B -->|是| C[执行操作1]
    B -->|否| D[执行操作2]
    C --> E[结束]
    D --> E
#+end_src
```

2. 将光标放在代码块内

3. 按 `SPC n M x`（或 `SPC n m x`）

4. 等待转换完成（约 5-10 秒）

5. 图片会自动插入到代码块下方：

```org
[[file:~/org-roam/images/excalidraw-20260213-224500.png]]
```

## 技术细节

### 文件位置

- **Bridge 脚本**: `~/.config/doom/mermaid-to-excalidraw-bridge.js`
- **转换器**: `~/Projects/tools/excalidraw-mcp/mermaid-converter.js`
- **AI 引擎**: `~/Projects/tools/excalidraw-mcp/emacs-bridge.js`

### 转换流程

```
Mermaid 代码
    ↓
AI 解析 Mermaid 语法
    ↓
生成 Excalidraw 元素
    ↓
渲染为 SVG
    ↓
转换为高分辨率 PNG
    ↓
插入到文档
```

### 配置要求

- ✅ Kiro Gateway 运行在 localhost:9881
- ✅ Node.js 已安装
- ✅ rsvg-convert 已安装（用于 SVG 转 PNG）

## 支持的 Mermaid 图表类型

- ✅ 流程图 (flowchart)
- ✅ 时序图 (sequenceDiagram)
- ✅ 类图 (classDiagram)
- ✅ 状态图 (stateDiagram)
- ✅ 实体关系图 (erDiagram)
- ✅ 甘特图 (gantt)
- ✅ 饼图 (pie)
- ✅ 思维导图 (mindmap)

## 示例对比

### 输入 (Mermaid)

```mermaid
flowchart TD
    A[开始] --> B{判断条件}
    B -->|是| C[执行操作1]
    B -->|否| D[执行操作2]
    C --> E[结束]
    D --> E
```

### 输出特点

- 手绘风格的图形
- 优化的中文字体渲染
- 清晰的箭头和连接线
- 阴影和视觉效果
- 高分辨率（2400px 宽度）

## 故障排除

### 转换失败

1. 检查 Kiro Gateway 是否运行：
   ```bash
   curl http://localhost:9881/health
   ```

2. 检查 Mermaid 语法是否正确

3. 查看 Emacs Messages buffer 中的错误信息

### 图片不显示

1. 确认图片文件已生成：
   ```bash
   ls -lh ~/org-roam/images/excalidraw-*.png
   ```

2. 在 Org-mode 中刷新图片：
   ```
   M-x org-display-inline-images
   ```

### 中文显示问题

脚本已配置中文字体支持，包括：
- Source Han Sans CN
- Noto Sans CJK SC
- Microsoft YaHei
- PingFang SC

## 性能

- 转换时间：约 5-10 秒（取决于图表复杂度）
- 输出文件大小：通常 50-200 KB
- 分辨率：2400px 宽度（高质量）

## 更新日志

### 2026-02-13
- ✅ 改进 AI 提示，正确理解 Mermaid 语法
- ✅ 提高输出分辨率到 2400px
- ✅ 优化中文字体渲染
- ✅ 保持原有工作流程 `SPC n M x` 不变

## 反馈

如有问题或建议，请查看：
- Bridge 脚本日志
- Emacs Messages buffer
- `/tmp/excalidraw-temp.svg`（临时文件）
