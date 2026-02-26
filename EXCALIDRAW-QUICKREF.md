# Excalidraw AI - 快速参考

## 🚀 快捷键

| 按键 | 功能 |
|------|------|
| `SPC n e` | 创建并插入图表 |
| `SPC n E` | 从选中文本创建图表 |

## 📝 使用流程

```
1. 打开org文件
2. 按 SPC n e
3. 输入描述："画一个系统架构图"
4. 等待生成
5. 图片自动插入
```

## 💡 示例描述

### 架构图
```
画一个微服务架构，包含API Gateway、用户服务、订单服务、数据库
```

### 流程图
```
用户注册流程：填写信息→验证邮箱→设置密码→完成注册
```

### 思维导图
```
项目规划：中心是"产品开发"，分支包括需求、设计、开发、测试、上线
```

### 时序图
```
登录流程时序图：用户→前端→后端→数据库→返回token
```

## 🔧 命令

- `M-x excalidraw-ai-insert` - 创建并插入
- `M-x excalidraw-ai-create` - 仅创建
- `M-x excalidraw-ai-insert-from-region` - 从选中文本

## 📁 文件位置

- 图片保存：`~/org-roam/images/excalidraw/`
- 配置文件：`~/.config/doom/excalidraw-ai.el`
- 文档：`~/.config/doom/EXCALIDRAW-USAGE.md`

## 🐛 故障排除

### 图片不显示
```
M-x org-toggle-inline-images
```

### 重新加载配置
```
SPC h r r
```

### 测试系统
```bash
~/Projects/tools/excalidraw-mcp/test-setup.sh
```

## 🎨 支持的图表类型

- ✅ 系统架构图
- ✅ 流程图
- ✅ 时序图
- ✅ 思维导图
- ✅ ER图
- ✅ 网络拓扑图
- ✅ UML类图
- ✅ 组织架构图

---
**提示**: 描述越详细，生成的图表越准确！
