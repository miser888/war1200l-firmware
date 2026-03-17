#!/bin/bash
# ImmortalWrt 一键编译脚本 - TP-LINK WAR1200L (米家版)
# 使用方法: ./build-war1200l-mihome.sh

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ImmortalWrt 编译脚本${NC}"
echo -e "${GREEN}  目标: TP-LINK WAR1200L${NC}"
echo -e "${GREEN}  方案: 米家 + 基础网络${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 检查依赖
echo -e "${YELLOW}[1/6] 检查编译依赖...${NC}"
MISSING_PKGS=""
for pkg in build-essential clang flex bison g++ gawk gcc-multilib g++-multilib gettext git libncurses5-dev libssl-dev python3-distutils rsync unzip zlib1g-dev file wget; do
    if ! dpkg -l | grep -q "^ii  $pkg "; then
        MISSING_PKGS="$MISSING_PKGS $pkg"
    fi
done

if [ -n "$MISSING_PKGS" ]; then
    echo -e "${RED}缺少依赖:$MISSING_PKGS${NC}"
    echo "正在安装..."
    sudo apt update
    sudo apt install -y $MISSING_PKGS
else
    echo -e "${GREEN}依赖检查通过${NC}"
fi

# 克隆源码
echo -e "${YELLOW}[2/6] 克隆 ImmortalWrt 源码...${NC}"
if [ ! -d "immortalwrt" ]; then
    git clone --depth 1 https://github.com/immortalwrt/immortalwrt.git
    cd immortalwrt
else
    cd immortalwrt
    echo -e "${YELLOW}源码已存在，更新中...${NC}"
    git pull
fi

# 更新 feeds
echo -e "${YELLOW}[3/6] 更新软件源...${NC}"
./scripts/feeds update -a
./scripts/feeds install -a

# 应用配置
echo -e "${YELLOW}[4/6] 应用配置文件...${NC}"
if [ -f "../war1200l-mihome.config" ]; then
    cp ../war1200l-mihome.config .config
    echo -e "${GREEN}已应用 war1200l-mihome.config${NC}"
else
    echo -e "${RED}配置文件不存在，使用默认配置${NC}"
    make defconfig
fi

# 下载依赖
echo -e "${YELLOW}[5/6] 下载编译依赖...${NC}"
make download -j$(nproc) || make download -j1 V=s

# 开始编译
echo -e "${YELLOW}[6/6] 开始编译固件...${NC}"
echo -e "${YELLOW}编译时间约 30-60 分钟，请耐心等待...${NC}"
echo ""

make -j$(nproc) V=s || {
    echo -e "${RED}编译失败，尝试单线程编译查看错误...${NC}"
    make -j1 V=s
}

# 检查输出
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  编译完成!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

if [ -f "bin/targets/ramips/mt7621/immortalwrt-ramips-mt7621-tplink_war1200l-squashfs-sysupgrade.bin" ]; then
    echo -e "${GREEN}固件生成成功!${NC}"
    echo ""
    echo "固件位置:"
    ls -lh bin/targets/ramips/mt7621/*war1200l*.bin
    echo ""
    echo "文件大小:"
    du -h bin/targets/ramips/mt7621/*war1200l*.bin
else
    echo -e "${RED}未找到生成的固件，请检查编译日志${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}刷机说明:${NC}"
echo "1. 先刷 Breed 不死引导 (推荐)"
echo "2. 通过 Breed 刷入 sysupgrade 固件"
echo "3. 默认 IP: 192.168.1.1"
echo "4. 默认用户: root (无密码)"
echo ""
echo -e "${YELLOW}米家功能:${NC}"
echo "- 访问 LuCI → 服务 → MiHome 配置"
echo "- 或使用命令: micli list 查看设备"
echo ""
