# UU加速器 OpenWrt/ImmortalWrt 集成指南

## 简介

网易UU加速器路由器插件，支持游戏加速功能。

## 软件包信息

| 项目 | 说明 |
|------|------|
| 包名 | `luci-app-uugamebooster` |
| 依赖 | `uugamebooster` (核心程序) |
| 大小 | ~2-3MB |
| 官网 | https://uu.163.com/router/ |

## 配置添加

在 `.config` 文件中添加：

```
CONFIG_PACKAGE_luci-app-uugamebooster=y
CONFIG_PACKAGE_uugamebooster=y
```

## 使用说明

### 1. 首次使用

1. 刷入固件后，访问 LuCI 界面
2. 进入 **服务 → UU加速器**
3. 点击 **下载核心程序**（首次需要下载）
4. 使用网易UU手机APP扫码绑定

### 2. 手机APP绑定

1. 下载网易UU加速器APP
2. 选择 **主机游戏加速 → 路由器加速**
3. 扫描路由器上的二维码
4. 完成绑定

### 3. 加速设备

- 支持设备：PS5/PS4/Xbox/Switch/PC
- 自动识别局域网内的游戏设备
- 在APP中选择设备开启加速

## 16MB 闪存注意事项

⚠️ **空间警告**：

UU加速器核心程序 (~2MB) + 米家 (~1MB) + 基础系统 (~8MB) = **~11-12MB**

剩余空间约 **3-4MB**，建议：
- 不安装其他大型插件
- 如需更多功能，考虑外接USB存储

## 常见问题

### Q: 下载核心程序失败？
A: 检查网络连接，或手动下载后上传

### Q: 绑定后无法加速？
A: 确保路由器WAN口已联网，且UU账号有剩余时长

### Q: 支持哪些游戏？
A: 支持UU加速器支持的所有主机/PC游戏

## 替代方案

如果空间不足，可考虑：
- **PC版UU加速器**：安装在电脑上，非路由器
- **其他加速器**：如迅游、奇游等（需检查OpenWrt支持）
- **游戏路由模式**：使用原版固件的路由器加速功能

## 参考链接

- [UU路由器加速官网](https://uu.163.com/router/)
- [OpenWrt UU插件源码](https://github.com/BCYDTZ/luci-app-uugamebooster)
