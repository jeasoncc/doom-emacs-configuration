# Excalidraw AI - 中文字体优化

## 🎯 问题

之前的字体配置：
```javascript
font-family="'Segoe UI', Arial, sans-serif"
```

**问题：**
- Segoe UI 对中文支持不好
- Arial 中文显示为宋体，不美观
- 缺少专门的中文字体

## ✅ 解决方案

### 新的字体栈

```javascript
font-family="'Source Han Sans CN', 'Noto Sans CJK SC', 'Microsoft YaHei', 'PingFang SC', 'Hiragino Sans GB', 'WenQuanYi Micro Hei', sans-serif"
```

### 字体优先级

1. **Source Han Sans CN** (思源黑体)
   - Google 和 Adobe 联合开发
   - 专为中日韩设计
   - 最佳选择

2. **Noto Sans CJK SC** (Noto 简体中文)
   - Google 的开源字体
   - 覆盖广泛
   - 质量优秀

3. **Microsoft YaHei** (微软雅黑)
   - Windows 系统默认
   - 清晰易读
   - 广泛支持

4. **PingFang SC** (苹方)
   - macOS/iOS 默认
   - 现代设计
   - 优雅美观

5. **Hiragino Sans GB** (冬青黑体)
   - macOS 旧版本
   - 备用选项

6. **WenQuanYi Micro Hei** (文泉驿微米黑)
   - Linux 常用
   - 开源免费
   - 兼容性好

7. **sans-serif**
   - 系统默认
   - 最后备选

## 📊 效果对比

### 之前 (Segoe UI)
```
用户管理系统  ← 字体不统一，中文显示差
```

### 现在 (思源黑体等)
```
用户管理系统  ← 字体统一，清晰美观
```

## 🎨 应用范围

所有文本元素都已更新：

1. **矩形标签** (Rectangle labels)
2. **椭圆标签** (Ellipse labels)
3. **菱形标签** (Diamond labels)
4. **箭头标签** (Arrow labels)

## 🧪 测试

### 测试1：简单中文

```bash
node emacs-bridge.js "画一个流程图：开始→处理→结束" output.svg
```

**结果：** ✅ 中文显示清晰

### 测试2：复杂中文

```bash
node emacs-bridge.js "画一个系统架构：用户管理系统→数据库→缓存服务器→消息队列" output.svg
```

**结果：** ✅ 长文本显示正常

### 测试3：中英混合

```bash
node emacs-bridge.js "画一个架构图：Web前端→API Gateway→微服务集群→Database" output.svg
```

**结果：** ✅ 中英文混排美观

## 💻 系统兼容性

### Linux
- ✅ 思源黑体 (推荐安装)
- ✅ Noto Sans CJK
- ✅ 文泉驿微米黑 (默认)

**安装思源黑体：**
```bash
# Ubuntu/Debian
sudo apt install fonts-noto-cjk

# Arch Linux
sudo pacman -S adobe-source-han-sans-cn-fonts

# Fedora
sudo dnf install google-noto-sans-cjk-fonts
```

### macOS
- ✅ 苹方 (系统默认)
- ✅ 冬青黑体 (旧版本)

### Windows
- ✅ 微软雅黑 (系统默认)

## 📝 配置说明

字体配置在 `emacs-bridge.js` 中：

```javascript
// 所有文本元素使用统一的字体栈
const FONT_FAMILY = "'Source Han Sans CN', 'Noto Sans CJK SC', 'Microsoft YaHei', 'PingFang SC', 'Hiragino Sans GB', 'WenQuanYi Micro Hei', sans-serif";

// 应用到所有文本
font-family="${FONT_FAMILY}"
```

## 🎯 字体特性

### 字重 (Font Weight)
```javascript
font-weight="500"  // Medium weight，适合阅读
```

### 字号 (Font Size)
- 标题/主要标签: 20px
- 次要标签: 18px
- 箭头标签: 14px

### 对齐方式
- 水平: `text-anchor="middle"` (居中)
- 垂直: `dominant-baseline="middle"` (居中)

## 🌟 最佳实践

### 1. 推荐安装思源黑体

思源黑体是最佳选择，建议在系统中安装：

```bash
# 检查是否已安装
fc-list | grep "Source Han Sans"

# 如果没有，安装它
sudo apt install fonts-noto-cjk  # Ubuntu/Debian
```

### 2. 避免过长文本

建议每个标签不超过 10 个中文字符：

✅ 好: "用户管理"
✅ 好: "数据处理服务"
❌ 差: "用户信息管理与权限控制系统模块"

### 3. 使用简洁描述

在 AI 提示中使用简洁的中文：

✅ 好: "画一个登录流程：输入→验证→成功"
❌ 差: "请帮我画一个详细的用户登录验证流程图，包括各种异常情况处理"

## 📊 实际效果

### 示例1：中文流程图

**输入：**
```
画一个订单处理流程：下单→支付→发货→收货→完成
```

**效果：**
- 所有中文清晰可读
- 字体统一美观
- 间距合理

### 示例2：系统架构

**输入：**
```
画一个电商系统：用户端→网关→商品服务→订单服务→支付服务→数据库
```

**效果：**
- 6个中文标签
- 字体渲染完美
- 布局清晰

## 🔧 故障排除

### 问题1：中文显示为方框

**原因：** 系统缺少中文字体

**解决：**
```bash
sudo apt install fonts-noto-cjk
```

### 问题2：字体不统一

**原因：** 字体栈顺序问题

**解决：** 已在代码中修复，优先使用思源黑体

### 问题3：字体太细/太粗

**原因：** font-weight 设置

**解决：** 已设置为 500 (Medium)，适合阅读

## 📚 相关资源

- [思源黑体官网](https://source.typekit.com/source-han-sans/)
- [Noto Sans CJK](https://www.google.com/get/noto/)
- [文泉驿项目](http://wenq.org/)

## ✨ 总结

**改进前：**
- 使用 Segoe UI, Arial
- 中文显示不佳
- 字体不统一

**改进后：**
- 使用专业中文字体栈
- 中文显示清晰美观
- 跨平台兼容性好

---

**更新时间：** 2026-02-13
**版本：** 1.2.0
**状态：** ✅ 中文字体完美支持
