# Doom Emacs Configuration with AI-Powered Diagram Tools

[English](#english) | [中文](#chinese)

---

<a name="english"></a>
## English

### 📖 Introduction

This is a comprehensive Doom Emacs configuration that integrates AI-powered diagram generation tools, making it easy to create and manage various types of diagrams directly within Org-mode documents.

### ✨ Features

- **🎨 Excalidraw AI Integration**: Generate hand-drawn style diagrams from natural language descriptions
- **📊 Mermaid AI Integration**: Create flowcharts, sequence diagrams, class diagrams, and more
- **🌳 PlantUML AI Integration**: Generate UML diagrams including mindmaps, WBS, and various UML types
- **⚡ TypeScript/Bun Execution**: Execute TypeScript code blocks directly in Org-mode using Bun
- **📝 LaTeX Support**: Enhanced LaTeX configuration for document generation
- **🔧 Custom Snippets**: Pre-configured snippets for common tasks and diagram types
- **⌨️ Optimized Keybindings**: Intuitive shortcuts for all diagram generation features

### 📋 Prerequisites

Before installation, ensure you have the following installed:

1. **Emacs** (version 27.1 or higher)
2. **Doom Emacs** - [Installation Guide](https://github.com/doomemacs/doomemacs)
3. **Node.js** (version 16 or higher) and npm
4. **Bun** (optional, for TypeScript execution) - [Installation Guide](https://bun.sh)
5. **Git**
6. **Hunspell** (for spell checking)
7. **PlantUML** (optional, for PlantUML diagrams)

### 🚀 Installation

#### 1. Clone this repository

```bash
# Backup your existing Doom configuration (if any)
mv ~/.config/doom ~/.config/doom.backup

# Clone this configuration
git clone git@gitee.com:jeasonchen/doom-emacs-configuration.git ~/.config/doom
```

#### 2. Install Node.js dependencies

```bash
cd ~/.config/doom
npm install
```

#### 3. Sync Doom Emacs

```bash
doom sync
```

#### 4. Restart Emacs

```bash
# If Emacs is running, restart it
# Or run: doom reload
```

### 📚 Usage

#### Excalidraw AI

Generate hand-drawn style diagrams from text descriptions:

- `SPC n e` - Create and insert a new diagram
- `SPC n E` - Create diagram from selected text

**Example:**
1. Press `SPC n e`
2. Enter description: "Draw a microservices architecture with API Gateway, User Service, Order Service, and Database"
3. Wait for generation
4. Diagram is automatically inserted

#### Mermaid AI

Generate various diagram types:

- `SPC n M a` - Auto-detect diagram type
- `SPC n M f` - Generate flowchart
- `SPC n M s` - Generate sequence diagram
- `SPC n M c` - Generate class diagram
- `SPC n M e` - Generate ER diagram
- `SPC n M g` - Generate Gantt chart
- `SPC n M m` - Generate mindmap
- `SPC n M x` - Convert Mermaid to Excalidraw

#### PlantUML AI

Generate UML diagrams:

- `SPC n P a` - Auto-detect diagram type
- `SPC n P m` - Generate mindmap
- `SPC n P w` - Generate WBS diagram
- `SPC n P s` - Generate sequence diagram
- `SPC n P c` - Generate class diagram
- `SPC n P t` - Generate state diagram

#### TypeScript/Bun Execution

Execute TypeScript code in Org-mode:

```org
#+begin_src bun
console.log("Hello from Bun!");
#+end_src
```

Press `C-c C-c` to execute the code block.

### ⚙️ Configuration

#### Main Configuration Files

- `config.el` - Main configuration file
- `init.el` - Doom modules configuration
- `packages.el` - Additional packages
- `plantuml-ai-simple.el` - PlantUML AI integration
- `mermaid-ai.el` - Mermaid AI integration

#### Customization

Edit `config.el` to customize:

- Fonts: Modify `doom-font` and `doom-variable-pitch-font`
- Theme: Change `doom-theme`
- Org directory: Update `org-directory`
- Keybindings: Add or modify in the `map!` sections

### 🔧 Troubleshooting

#### Diagrams not generating

1. Check Node.js installation: `node --version`
2. Verify npm packages: `npm list`
3. Check Emacs messages buffer: `*Messages*`

#### TypeScript execution fails

1. Ensure Bun is installed: `bun --version`
2. Check LSP server: `M-x lsp-describe-session`

#### Font issues

1. Install Nerd Fonts: [Nerd Fonts](https://www.nerdfonts.com/)
2. Update font configuration in `config.el`

### 📄 License

MIT License - see [LICENSE](LICENSE) file for details.

### 🤝 Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

---

<a name="chinese"></a>
## 中文

### 📖 项目介绍

这是一个功能完善的 Doom Emacs 配置，集成了 AI 驱动的图表生成工具，让你可以在 Org-mode 文档中直接创建和管理各种类型的图表。

### ✨ 主要特性

- **🎨 Excalidraw AI 集成**：通过自然语言描述生成手绘风格图表
- **📊 Mermaid AI 集成**：创建流程图、时序图、类图等多种图表
- **🌳 PlantUML AI 集成**：生成 UML 图表，包括思维导图、WBS 和各种 UML 类型
- **⚡ TypeScript/Bun 执行**：在 Org-mode 中直接执行 TypeScript 代码块
- **📝 LaTeX 支持**：增强的 LaTeX 配置，用于文档生成
- **🔧 自定义代码片段**：预配置的常用任务和图表类型片段
- **⌨️ 优化的快捷键**：为所有图表生成功能提供直观的快捷键

### 📋 前置要求

安装前，请确保已安装以下软件：

1. **Emacs**（版本 27.1 或更高）
2. **Doom Emacs** - [安装指南](https://github.com/doomemacs/doomemacs)
3. **Node.js**（版本 16 或更高）和 npm
4. **Bun**（可选，用于 TypeScript 执行）- [安装指南](https://bun.sh)
5. **Git**
6. **Hunspell**（用于拼写检查）
7. **PlantUML**（可选，用于 PlantUML 图表）

### 🚀 安装步骤

#### 1. 克隆此仓库

```bash
# 备份现有的 Doom 配置（如果有）
mv ~/.config/doom ~/.config/doom.backup

# 克隆此配置
git clone git@gitee.com:jeasonchen/doom-emacs-configuration.git ~/.config/doom
```

#### 2. 安装 Node.js 依赖

```bash
cd ~/.config/doom
npm install
```

#### 3. 同步 Doom Emacs

```bash
doom sync
```

#### 4. 重启 Emacs

```bash
# 如果 Emacs 正在运行，请重启
# 或运行：doom reload
```

### 📚 使用说明

#### Excalidraw AI

从文本描述生成手绘风格图表：

- `SPC n e` - 创建并插入新图表
- `SPC n E` - 从选中文本创建图表

**示例：**
1. 按 `SPC n e`
2. 输入描述："画一个微服务架构，包含 API Gateway、用户服务、订单服务和数据库"
3. 等待生成
4. 图表自动插入

#### Mermaid AI

生成各种类型的图表：

- `SPC n M a` - 自动检测图表类型
- `SPC n M f` - 生成流程图
- `SPC n M s` - 生成时序图
- `SPC n M c` - 生成类图
- `SPC n M e` - 生成 ER 图
- `SPC n M g` - 生成甘特图
- `SPC n M m` - 生成思维导图
- `SPC n M x` - 将 Mermaid 转换为 Excalidraw

#### PlantUML AI

生成 UML 图表：

- `SPC n P a` - 自动检测图表类型
- `SPC n P m` - 生成思维导图
- `SPC n P w` - 生成 WBS 图
- `SPC n P s` - 生成时序图
- `SPC n P c` - 生成类图
- `SPC n P t` - 生成状态图

#### TypeScript/Bun 执行

在 Org-mode 中执行 TypeScript 代码：

```org
#+begin_src bun
console.log("Hello from Bun!");
#+end_src
```

按 `C-c C-c` 执行代码块。

### ⚙️ 配置说明

#### 主要配置文件

- `config.el` - 主配置文件
- `init.el` - Doom 模块配置
- `packages.el` - 额外的包
- `plantuml-ai-simple.el` - PlantUML AI 集成
- `mermaid-ai.el` - Mermaid AI 集成

#### 自定义配置

编辑 `config.el` 来自定义：

- 字体：修改 `doom-font` 和 `doom-variable-pitch-font`
- 主题：更改 `doom-theme`
- Org 目录：更新 `org-directory`
- 快捷键：在 `map!` 部分添加或修改

### 🔧 故障排除

#### 图表无法生成

1. 检查 Node.js 安装：`node --version`
2. 验证 npm 包：`npm list`
3. 查看 Emacs 消息缓冲区：`*Messages*`

#### TypeScript 执行失败

1. 确保已安装 Bun：`bun --version`
2. 检查 LSP 服务器：`M-x lsp-describe-session`

#### 字体问题

1. 安装 Nerd Fonts：[Nerd Fonts](https://www.nerdfonts.com/)
2. 在 `config.el` 中更新字体配置

### 📄 许可证

MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

### 🤝 贡献

欢迎贡献！请随时提交问题或拉取请求。

---

### 📞 联系方式

- Repository: [Gitee](https://gitee.com/jeasonchen/doom-emacs-configuration)
- Issues: [Report Issues](https://gitee.com/jeasonchen/doom-emacs-configuration/issues)

### 🙏 致谢

感谢以下开源项目：

- [Doom Emacs](https://github.com/doomemacs/doomemacs)
- [Excalidraw](https://excalidraw.com/)
- [Mermaid](https://mermaid.js.org/)
- [PlantUML](https://plantuml.com/)
- [Bun](https://bun.sh/)
