# ImmortalWrt Docker 编译方案

由于当前 Windows 环境缺少 WSL/Docker，提供以下编译方案：

## 方案一：安装 WSL2 (推荐)

### 1. 启用 WSL
以管理员身份运行 PowerShell：

```powershell
# 启用 WSL
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart

# 启用虚拟机平台
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart

# 重启电脑
Restart-Computer
```

### 2. 安装 Ubuntu
重启后，以管理员运行 PowerShell：

```powershell
# 安装 Ubuntu-22.04
wsl --install -d Ubuntu-22.04

# 设置 WSL 默认版本为 2
wsl --set-default-version 2
```

### 3. 开始编译
在 Ubuntu 终端中：

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 进入工作目录
cd /mnt/c/Users/Administrator/.qclaw/workspace/firmware

# 运行编译脚本
chmod +x build-war1200l-mihome.sh
./build-war1200l-mihome.sh
```

---

## 方案二：使用 Docker

### 1. 安装 Docker Desktop
下载地址：https://www.docker.com/products/docker-desktop

### 2. 使用编译容器

```powershell
# 创建编译目录
mkdir C:\firmware-build
cd C:\firmware-build

# 运行编译容器
docker run -it --rm `
  -v ${PWD}:/firmware `
  -v C:\Users\Administrator\.qclaw\workspace\firmware\war1200l-mihome.config:/firmware/.config `
  immortalwrt/imagebuilder:mt7621-openwrt-23.05 `
  bash -c "
    cd /firmware &&
    make image PROFILE=tplink_war1200l FILES=files/ PACKAGES='luci luci-i18n-base-zh-cn luci-app-mihome micli mosquitto-ssl luci-app-uugamebooster'
  "
```

---

## 方案三：云服务器编译

使用阿里云/腾讯云轻量服务器：

```bash
# 购买 Ubuntu 22.04 服务器 (2核4G以上)
# SSH 连接后执行：

sudo apt update
sudo apt install -y build-essential clang flex bison g++ gawk gcc-multilib g++-multilib gettext git libncurses5-dev libssl-dev python3-distutils rsync unzip zlib1g-dev file wget

git clone --depth 1 https://github.com/immortalwrt/immortalwrt.git
cd immortalwrt
./scripts/feeds update -a
./scripts/feeds install -a

# 下载配置文件
curl -o .config https://你的配置文件地址/war1200l-mihome.config

make defconfig
make download -j8
make -j$(nproc)

# 下载固件到本地
scp root@服务器IP:/root/immortalwrt/bin/targets/ramips/mt7621/*war1200l*.bin .
```

---

## 方案四：GitHub Actions 自动编译

创建 `.github/workflows/build.yml`：

```yaml
name: Build ImmortalWrt

on:
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-22.04
    steps:
      - name: Checkout
        uses: actions/checkout@v3

      - name: Install dependencies
        run: |
          sudo apt update
          sudo apt install -y build-essential clang flex bison g++ gawk gcc-multilib g++-multilib gettext git libncurses5-dev libssl-dev python3-distutils rsync unzip zlib1g-dev file wget

      - name: Clone source
        run: |
          git clone --depth 1 https://github.com/immortalwrt/immortalwrt.git
          cd immortalwrt
          ./scripts/feeds update -a
          ./scripts/feeds install -a

      - name: Configure
        run: |
          cd immortalwrt
          cp $GITHUB_WORKSPACE/war1200l-mihome.config .config
          make defconfig

      - name: Download
        run: |
          cd immortalwrt
          make download -j8

      - name: Compile
        run: |
          cd immortalwrt
          make -j$(nproc) V=s

      - name: Upload firmware
        uses: actions/upload-artifact@v3
        with:
          name: immortalwrt-war1200l
          path: immortalwrt/bin/targets/ramips/mt7621/*
```

---

## 快速选择

| 方案 | 难度 | 时间 | 推荐度 |
|------|------|------|--------|
| WSL2 | 中 | 1小时 | ⭐⭐⭐⭐⭐ |
| Docker | 低 | 1小时 | ⭐⭐⭐⭐ |
| 云服务器 | 低 | 30分钟 | ⭐⭐⭐⭐ |
| GitHub Actions | 低 | 自动 | ⭐⭐⭐⭐⭐ |

---

## 推荐：GitHub Actions (零成本)

1. 创建 GitHub 账号
2. 新建仓库，上传 `war1200l-mihome.config`
3. 添加 workflow 文件
4. 点击 Actions → Run workflow
5. 等待 30-60 分钟，下载固件

无需本地环境，完全免费！
