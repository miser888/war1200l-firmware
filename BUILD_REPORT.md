# ImmortalWrt 编译任务报告 - TP-LINK WAR1200L

## 任务概述

为 TP-LINK WAR1200L (MT7621A) 编译 ImmortalWrt 固件，适配 16MB 闪存限制，包含 LuCI 中文界面和基础网络功能。

---

## 硬件规格

| 项目 | 规格 |
|------|------|
| 型号 | TP-LINK WAR1200L |
| SoC | MediaTek MT7621A (双核 880MHz) |
| 内存 | 128MB DDR3 |
| 闪存 | **16MB SPI NOR** (关键限制) |
| 2.4G WiFi | MT7603E |
| 5G WiFi | MT7612E |
| 网口 | 1x WAN + 4x LAN (千兆) |

---

## 环境检查结果

### 当前系统
- **平台**: Windows 10 x64
- **WSL**: 未安装 ❌
- **Docker**: 未安装 ❌
- **必要工具**: make/gcc/g++ 缺失 ❌

### 结论
**当前 Windows 环境无法直接编译 ImmortalWrt**。根据官方要求，编译需要 GNU/Linux 系统（大小写敏感文件系统）。

---

## 解决方案

### 推荐方案: WSL2 (Windows Subsystem for Linux)

```powershell
# 以管理员身份运行 PowerShell
wsl --install -d Ubuntu-22.04
# 重启电脑后，在 Ubuntu 终端中执行编译
```

### 其他方案
1. **Docker**: 使用 `immortalwrt/imagebuilder` 镜像
2. **虚拟机**: VMware/VirtualBox + Ubuntu 22.04
3. **云服务器**: 阿里云/腾讯云等 (推荐 2核4G+)

---

## 已生成的文件

工作目录: `C:\Users\Administrator\.qclaw\workspace\firmware`

| 文件 | 说明 |
|------|------|
| `war1200l.config` | 预配置文件（适配 16MB 闪存） |
| `build.sh` | 自动化编译脚本 |
| `README.md` | 完整编译指南 |
| `MENUCONFIG_GUIDE.md` | 手动配置指南 |
| `ImmortalWrt-Build-Guide.md` | 详细技术文档 |

---

## 快速开始 (WSL2)

安装 WSL2 后，在 Ubuntu 终端执行：

```bash
# 1. 安装依赖
sudo apt update
sudo apt install -y ack antlr3 asciidoc autoconf automake autopoint binutils bison \
    build-essential bzip2 ccache clang cmake cpio curl device-tree-compiler \
    ecj fastjar flex gawk gettext gcc-multilib g++-multilib git gnutls-dev \
    gperf haveged help2man intltool lib32gcc-s1 libc6-dev-i386 libelf-dev \
    libglib2.0-dev libgmp3-dev libltdl-dev libmpc-dev libmpfr-dev \
    libncurses-dev libpython3-dev libreadline-dev libssl-dev libtool \
    libyaml-dev libz-dev lld llvm lrzsz mkisofs msmtp nano ninja-build \
    p7zip p7zip-full patch pkgconf python3 python3-pip python3-ply \
    python3-docutils python3-pyelftools qemu-utils re2c rsync scons \
    squashfs-tools subversion swig texinfo uglifyjs upx-ucl unzip vim \
    wget xmlto xxd zlib1g-dev zstd

# 2. 复制配置文件
cp /mnt/c/Users/Administrator/.qclaw/workspace/firmware/war1200l.config ~/war1200l.config
cp /mnt/c/Users/Administrator/.qclaw/workspace/firmware/build.sh ~/build.sh
chmod +x ~/build.sh

# 3. 运行编译
~/build.sh
```

---

## 配置文件亮点 (war1200l.config)

### 目标平台
```
CONFIG_TARGET_ramips=y
CONFIG_TARGET_ramips_mt7621=y
CONFIG_TARGET_ramips_mt7621_DEVICE_tplink_war1200l=y
```

### 16MB 闪存优化
- 启用 SquashFS 压缩 (`CONFIG_TARGET_ROOTFS_SQUASHFS=y`)
- 使用 sstrip 减小体积 (`CONFIG_USE_SSTRIP=y`)
- 移除调试信息 (`CONFIG_DEBUG=n`)
- 编译优化 `-Os` 级别

### 包含的功能
✅ LuCI Web 界面 (中文)  
✅ PPPoE 拨号  
✅ DHCP 服务器  
✅ 防火墙 (nftables)  
✅ 2.4G/5G WiFi (MT7603/MT76x2 驱动)  
✅ 基础网络工具 (curl, wget, htop, nano)

---

## 编译输出

编译完成后，固件位于：
```
immortalwrt/bin/targets/ramips/mt7621/
├── immortalwrt-ramips-mt7621-tplink_war1200l-squashfs-factory.bin
└── immortalwrt-ramips-mt7621-tplink_war1200l-squashfs-sysupgrade.bin
```

---

## 刷机方法

### Breed 恢复模式 (推荐)
1. 先刷入 Breed 不死引导
2. 断电，按住 Reset 上电
3. 访问 http://192.168.1.1 进入 Breed
4. 选择固件更新 → 上传 factory.bin

### 默认配置
- **管理 IP**: 192.168.1.1
- **用户名**: root
- **密码**: (空，首次登录需设置)

---

## 注意事项

⚠️ **16MB 闪存限制**
- 固件大小需控制在 12MB 以内
- 避免安装 Docker、Samba 等大体积软件
- 如需更多功能，建议使用 Extroot 扩展存储

⚠️ **刷机风险**
- 建议先刷 Breed 不死引导
- 备份原厂固件和 EEPROM
- 准备好 TTL 线以备救砖

---

## 后续步骤

1. **安装 WSL2** (参考 README.md)
2. **在 Ubuntu 中运行编译脚本**
3. **获取固件并刷入路由器**

如需进一步协助，请提供 WSL2 安装后的 Ubuntu 终端访问权限。
