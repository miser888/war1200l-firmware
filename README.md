# TP-LINK WAR1200L ImmortalWrt 固件编译指南

## 环境要求

ImmortalWrt 编译需要 **Linux 环境**，当前 Windows 系统无法直接编译。

### 推荐的解决方案（按优先级排序）：

#### 方案 1: WSL2 (Windows Subsystem for Linux) - 推荐 ⭐

1. **安装 WSL2** (以管理员身份运行 PowerShell):
```powershell
wsl --install -d Ubuntu-22.04
```

2. **重启电脑**，然后打开 Ubuntu 终端

3. **安装依赖并编译**:
```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装编译依赖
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

# 创建工作目录
mkdir -p ~/firmware && cd ~/firmware

# 复制配置文件到 WSL
cp /mnt/c/Users/Administrator/.qclaw/workspace/firmware/war1200l.config ~/firmware/
cp /mnt/c/Users/Administrator/.qclaw/workspace/firmware/build.sh ~/firmware/

# 运行编译脚本
chmod +x build.sh
./build.sh
```

#### 方案 2: Docker 容器

```bash
# 拉取 OpenWrt 编译环境镜像
docker pull immortalwrt/imagebuilder:latest

# 或者使用 Ubuntu 镜像自行配置
docker run -it --name immortalwrt-build \
    -v $(pwd)/firmware:/firmware \
    ubuntu:22.04 bash

# 在容器内安装依赖并编译（同方案1的依赖安装步骤）
```

#### 方案 3: 虚拟机

使用 VMware 或 VirtualBox 安装 Ubuntu 22.04，然后按照方案1的步骤操作。

#### 方案 4: 云服务器

使用阿里云、腾讯云等云服务器（推荐 2核4G 以上配置）进行编译。

---

## 快速编译步骤 (Linux/WSL2)

### 1. 准备环境

```bash
# 克隆源码
git clone -b openwrt-23.05 --single-branch --filter=blob:none \
    https://github.com/immortalwrt/immortalwrt.git
cd immortalwrt

# 更新 feeds
./scripts/feeds update -a
./scripts/feeds install -a
```

### 2. 配置编译选项

```bash
# 复制预配置的文件
cp /path/to/war1200l.config .config

# 或者手动配置
make menuconfig
```

### 3. 下载依赖包

```bash
make download -j$(nproc)
```

### 4. 开始编译

```bash
make -j$(nproc) V=s
```

编译时间：约 1-3 小时（取决于电脑性能）

---

## 固件输出

编译完成后，固件位于：
```
immortalwrt/bin/targets/ramips/mt7621/
```

适用于 WAR1200L 的文件：
- `immortalwrt-ramips-mt7621-tplink_war1200l-squashfs-factory.bin` - 原厂固件刷入
- `immortalwrt-ramips-mt7621-tplink_war1200l-squashfs-sysupgrade.bin` - 升级用

---

## 刷机说明

### 方法 1: Breed 恢复模式 (推荐)

1. 按住复位键，通电开机
2. 等待指示灯闪烁后松开
3. 电脑设置 IP: 192.168.1.2/24
4. 访问 http://192.168.1.1
5. 上传 factory.bin 固件刷入

### 方法 2: TFTP 刷机

1. 设置电脑 IP: 192.168.0.2/24
2. 将固件重命名为 `tp_recovery.bin`
3. 使用 TFTP 服务器软件开启服务
4. 路由器断电，按住复位键通电
5. 等待刷机完成

---

## 默认配置

- **管理 IP**: 192.168.1.1
- **用户名**: root
- **密码**: (空，首次登录需设置)
- **WiFi 名称**: ImmortalWrt / ImmortalWrt_5G
- **WiFi 密码**: (无，需自行设置)

---

## 16MB 闪存优化说明

WAR1200L 只有 16MB 闪存，配置文件已做以下优化：

1. **精简软件包**: 只包含基础网络功能和 LuCI 中文界面
2. **启用压缩**: 使用 SquashFS 压缩文件系统
3. **移除调试信息**: 减小内核体积
4. **优化编译选项**: 使用 -Os 优化级别

如需添加更多功能，建议：
- 使用 Extroot 扩展存储到 USB
- 或选择功能更少的软件包

---

## 常见问题

### Q: 编译失败，提示内存不足？
A: 减少并行编译任务数：`make -j2` 或 `make -j1`

### Q: 固件大小超过 16MB？
A: 检查 `.config` 文件，移除不必要的软件包后重新编译

### Q: 刷机后无法启动？
A: 尝试使用 Breed 恢复模式重新刷机，或检查固件完整性

### Q: WiFi 无法正常工作？
A: 检查是否正确选择了 MT7603 和 MT76x2 驱动

---

## 参考链接

- [ImmortalWrt 官方仓库](https://github.com/immortalwrt/immortalwrt)
- [OpenWrt 编译指南](https://openwrt.org/docs/guide-developer/build-system/install-buildsystem)
- [WSL2 安装指南](https://docs.microsoft.com/zh-cn/windows/wsl/install)
