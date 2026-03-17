# ImmortalWrt 编译指南 - TP-LINK WAR1200L

## 硬件信息

| 项目 | 规格 |
|------|------|
| 型号 | TP-LINK WAR1200L |
| SoC | MediaTek MT7621A (双核 880MHz) |
| 内存 | 128MB DDR3 |
| 闪存 | 16MB SPI NOR |
| 2.4G WiFi | MT7603E |
| 5G WiFi | MT7612E |
| 网口 | 1x WAN + 4x LAN (千兆) |

## 编译步骤

### 1. 安装依赖 (Ubuntu/Debian)

```bash
sudo apt update
sudo apt install -y \
    build-essential clang flex bison g++ gawk \
    gcc-multilib g++-multilib gettext git libncurses5-dev \
    libssl-dev python3-distutils rsync unzip zlib1g-dev \
    file wget
```

### 2. 克隆源码

```bash
git clone https://github.com/immortalwrt/immortalwrt.git
cd immortalwrt
./scripts/feeds update -a
./scripts/feeds install -a
```

### 3. 配置目标

```bash
make menuconfig
```

选择：
- Target System: `MediaTek Ralink MIPS`
- Subtarget: `MT7621 based boards`
- Target Profile: `Multi-Device`

### 4. 基础配置 (.config 关键项)

```
CONFIG_TARGET_ramips=y
CONFIG_TARGET_ramips_mt7621=y
CONFIG_TARGET_ramips_mt7621_DEVICE_tplink_war1200l=y

# 基础系统
CONFIG_PACKAGE_dnsmasq=y
CONFIG_PACKAGE_firewall4=y
CONFIG_PACKAGE_kmod-nft-offload=y
CONFIG_PACKAGE_odhcp6c=y
CONFIG_PACKAGE_odhcpd-ipv6only=y
CONFIG_PACKAGE_ppp=y
CONFIG_PACKAGE_ppp-mod-pppoe=y

# LuCI 中文
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-i18n-base-zh-cn=y
CONFIG_PACKAGE_luci-i18n-firewall-zh-cn=y
CONFIG_PACKAGE_luci-i18n-network-zh-cn=y
CONFIG_PACKAGE_luci-theme-bootstrap=y

# WiFi 驱动
CONFIG_PACKAGE_kmod-mt7603=y
CONFIG_PACKAGE_kmod-mt76x2=y
CONFIG_PACKAGE_wpad-basic-mbedtls=y

# 实用工具
CONFIG_PACKAGE_curl=y
CONFIG_PACKAGE_wget-ssl=y
CONFIG_PACKAGE_htop=y
CONFIG_PACKAGE_vim=y
```

### 5. 开始编译

```bash
make download -j8
make -j$(nproc) V=s
```

## 输出固件

编译完成后，固件位于：
```
bin/targets/ramips/mt7621/
├── immortalwrt-ramips-mt7621-tplink_war1200l-squashfs-sysupgrade.bin
└── immortalwrt-ramips-mt7621-tplink_war1200l-initramfs-kernel.bin
```

## 刷机方法

### 1. Breed 引导 (推荐)

1. 先刷入 Breed 不死引导
2. 断电，按住 Reset 上电
3. 访问 192.168.1.1 进入 Breed
4. 选择固件更新 → 选择 sysupgrade 文件

### 2. TFTP 刷机

```bash
# 设置电脑 IP 为 192.168.0.66
# 将固件重命名为 tp_recovery.bin
# 路由器上电时按住 Reset 进入 TFTP 模式
```

### 3. 原厂 Web 升级 (可能不支持)

部分 TP-LINK 机型可通过原厂界面刷入第三方固件。

## 注意事项

⚠️ **16MB 闪存限制**：
- 不要安装过多插件
- 避免 Docker、Samba 等大体积软件
- 固件大小控制在 12MB 以内

⚠️ **首次刷机风险**：
- 建议先刷 Breed 不死引导
- 备份原厂固件和 EEPROM
- 准备好 TTL 线以备救砖

## 米家/智能家居支持

```
# 小米 MiIO 协议支持
CONFIG_PACKAGE_luci-app-mihome=y
CONFIG_PACKAGE_micli=y                    # 小米命令行工具

# 或者使用 OpenMiIO 网关
CONFIG_PACKAGE_openmiio-agent=y

# HomeKit 支持 (让米家设备接入苹果家庭)
CONFIG_PACKAGE_luci-app-homebridge=y
# 或者使用 Home Assistant Core (较大，16MB可能装不下)
# CONFIG_PACKAGE_homeassistant=y

# MQTT 代理 (智能家居中枢)
CONFIG_PACKAGE_mosquitto-ssl=y
CONFIG_PACKAGE_luci-app-mosquitto=y
```

### 米家方案对比

| 方案 | 体积 | 功能 | 推荐度 |
|------|------|------|--------|
| **luci-app-mihome** | 小 | 基础控制 | ⭐⭐⭐⭐⭐ |
| **OpenMiIO** | 小 | 网关功能 | ⭐⭐⭐⭐ |
| **Home Assistant** | 大 | 全功能 | ⭐⭐ (16MB不够) |

### 米家使用方式

**方式1：路由器作为米家控制中心**
- 安装 luci-app-mihome
- 在 LuCI 界面配置小米账号
- 局域网内自动发现米家设备

**方式2：路由器作为 Zigbee/蓝牙网关**
- 需要 USB 接入小米网关硬件
- 安装 openmiio-agent
- 实现本地设备接入

**方式3：HomeKit 桥接**
- 米家设备通过路由器接入苹果 HomeKit
- iPhone/Siri 控制

## 常用插件 (按需添加)

```
# 科学上网
CONFIG_PACKAGE_luci-app-passwall=y
CONFIG_PACKAGE_luci-app-openclash=y

# 广告过滤
CONFIG_PACKAGE_luci-app-adguardhome=y

# 网络加速
CONFIG_PACKAGE_luci-app-turboacc=y

# DDNS
CONFIG_PACKAGE_luci-app-ddns=y

# 文件共享 (慎用，占空间)
# CONFIG_PACKAGE_luci-app-samba4=y
```

## 故障排查

### 编译失败
```bash
# 清理后重新编译
make clean
make dirclean
make -j1 V=s  # 单线程查看详细错误
```

### 固件太大
```bash
# 检查固件大小
ls -lh bin/targets/ramips/mt7621/*.bin

# 如果超过 16MB，需要删减软件包
make menuconfig
# 取消不必要的包
```

## 参考链接

- [ImmortalWrt 官方](https://github.com/immortalwrt/immortalwrt)
- [OpenWrt Wiki - MT7621](https://openwrt.org/toh/mediatek/mt7621)
- [WAR1200L 硬件信息](https://openwrt.org/toh/tp-link/war1200l)
