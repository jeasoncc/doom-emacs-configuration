# Excalidraw AI Integration for Doom Emacs

AI驱动的Excalidraw图表生成，完美集成到Doom Emacs和org-roam。

## 功能特性

- 🤖 **AI生成** - 用自然语言描述，自动生成手绘风格图表
- 📝 **无缝集成** - 直接插入到org-mode文件
- 🎨 **手绘风格** - 使用Excalidraw的手绘美学
- 💾 **自动保存** - 图表保存到org-roam/images/excalidraw/
- ⚡ **快捷键** - 快速创建和插入

## 安装

已经完成！配置文件已更新：
- `~/.config/doom/excalidraw-ai.el` - 核心功能
- `~/.config/doom/config.el` - 配置和快捷键
- `~/Projects/tools/excalidraw-mcp/emacs-bridge.js` - MCP桥接

## 使用方法

### 方法1：快捷键（推荐）

在org-mode文件中：

1. **创建并插入图表**
   ```
   SPC n e
   ```
   输入描述，例如："画一个系统架构图，展示前端→API→数据库"

2. **从选中文本创建**
   ```
   选中文本 → SPC n E
   ```

### 方法2：命令

- `M-x excalidraw-ai-insert` - 创建并插入图表
- `M-x excalidraw-ai-create` - 仅创建图表（不插入）
- `M-x excalidraw-ai-insert-from-region` - 从选中文本创建

### 方法3：Yasnippet

输入 `excalidraw` 然后按 `TAB`，会展开为：
```org
#+begin_comment
Excalidraw diagram: [描述]
#+end_comment

[[file:./images/excalidraw/excalidraw-20260213-120000.svg]]
```

## 示例

### 示例1：系统架构图

```
SPC n e
描述：画一个微服务架构，包含API Gateway、用户服务、订单服务和数据库
```

生成的图表会自动插入：
```org
[[file:./images/excalidraw/excalidraw-20260213-120530.svg]]
```

### 示例2：流程图

```
SPC n e
描述：用户登录流程：输入账号密码→验证→成功/失败→跳转
```

### 示例3：思维导图

```
SPC n e
描述：项目规划思维导图，中心是"新产品开发"，分支包括需求分析、技术选型、开发、测试、上线
```

## 配置选项

在 `config.el` 中可以自定义：

```elisp
;; 修改输出目录
(setq excalidraw-ai-output-dir
      (expand-file-name "~/Documents/diagrams/"))

;; 修改图片格式（svg 或 png）
(setq excalidraw-ai-image-format "png")

;; 修改桥接脚本路径
(setq excalidraw-ai-bridge-path
      (expand-file-name "~/path/to/emacs-bridge.js"))
```

## 快捷键列表

| 快捷键 | 功能 |
|--------|------|
| `SPC n e` | 创建并插入Excalidraw图表 |
| `SPC n E` | 从选中文本创建图表 |

## 工作流程

1. 在org文件中按 `SPC n e`
2. 输入图表描述（中文或英文）
3. 等待几秒，图表自动生成
4. 图片链接自动插入到光标位置
5. 按 `C-c C-x C-v` 或 `M-x org-toggle-inline-images` 显示图片

## 目录结构

```
~/org-roam/
├── images/
│   └── excalidraw/
│       ├── excalidraw-20260213-120530.svg
│       ├── excalidraw-20260213-121045.svg
│       └── ...
└── your-notes.org
```

## 故障排除

### 图表生成失败

1. 检查MCP服务器是否运行：
   ```bash
   opencode mcp list
   ```
   应该显示 `✓ excalidraw [connected]`

2. 测试桥接脚本：
   ```bash
   cd ~/Projects/tools/excalidraw-mcp
   node emacs-bridge.js "test" /tmp/test.svg
   ```

3. 检查Node.js版本：
   ```bash
   node --version  # 需要 >= 18.0.0
   ```

### 图片不显示

在org文件中运行：
```
M-x org-toggle-inline-images
```

或者在config.el中添加：
```elisp
(setq org-startup-with-inline-images t)
```

### 权限问题

确保脚本可执行：
```bash
chmod +x ~/Projects/tools/excalidraw-mcp/emacs-bridge.js
```

## 高级用法

### 批量生成

创建一个org文件，列出所有需要的图表：

```org
* 项目文档图表

** 系统架构
#+begin_src emacs-lisp
(excalidraw-ai-insert "完整的系统架构图")
#+end_src

** 数据流程
#+begin_src emacs-lisp
(excalidraw-ai-insert "数据处理流程图")
#+end_src
```

执行每个代码块即可批量生成。

### 与org-roam集成

在org-roam笔记中使用：

```org
* 项目设计 :project:

这是我们的系统架构：

[[file:./images/excalidraw/excalidraw-20260213-120530.svg]]

** 技术栈
- 前端：React
- 后端：Node.js
- 数据库：PostgreSQL
```

## 更新

重新加载配置：
```
SPC h r r  (doom/reload)
```

或重启Emacs。

## 反馈

如有问题或建议，请在OpenCode中告诉我！

---

**享受AI驱动的图表创作！** 🎨✨
