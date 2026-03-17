#!/bin/bash
# ImmortalWrt 编译脚本 for TP-LINK WAR1200L
# 此脚本需要在 Debian/Ubuntu 或 WSL2 环境下运行

set -e

echo "=========================================="
echo "ImmortalWrt 编译脚本 - TP-LINK WAR1200L"
echo "=========================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查是否在 Linux 环境
check_linux() {
    if [[ "$OSTYPE" != "linux-gnu"* ]] && [[ "$OSTYPE" != "darwin"* ]]; then
        echo -e "${RED}错误: 此脚本需要在 Linux 或 macOS 环境下运行${NC}"
        echo "当前环境: $OSTYPE"
        echo ""
        echo "解决方案:"
        echo "1. 在 Windows 上安装 WSL2 (推荐)"
        echo "2. 使用 Docker 容器"
        echo "3. 使用虚拟机"
        exit 1
    fi
}

# 安装依赖
install_dependencies() {
    echo -e "${YELLOW}[1/6] 安装编译依赖...${NC}"
    
    if command -v apt-get &> /dev/null; then
        sudo apt-get update
        sudo apt-get install -y \
            ack antlr3 asciidoc autoconf automake autopoint binutils bison \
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
    else
        echo -e "${RED}错误: 未检测到 apt-get，请手动安装依赖${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}依赖安装完成${NC}"
}

# 克隆源码
clone_source() {
    echo -e "${YELLOW}[2/6] 克隆 ImmortalWrt 源码...${NC}"
    
    if [ -d "immortalwrt" ]; then
        echo "源码目录已存在，更新中..."
        cd immortalwrt
        git pull
        cd ..
    else
        # 使用浅克隆节省时间和空间
        git clone -b openwrt-23.05 --single-branch --filter=blob:none \
            https://github.com/immortalwrt/immortalwrt.git
    fi
    
    echo -e "${GREEN}源码克隆完成${NC}"
}

# 更新 feeds
update_feeds() {
    echo -e "${YELLOW}[3/6] 更新软件包 feeds...${NC}"
    
    cd immortalwrt
    ./scripts/feeds update -a
    ./scripts/feeds install -a
    
    echo -e "${GREEN}Feeds 更新完成${NC}"
}

# 配置编译选项
configure_build() {
    echo -e "${YELLOW}[4/6] 配置编译选项...${NC}"
    
    # 复制配置文件
    cp ../war1200l.config .config
    
    # 如果需要手动配置，取消下面一行的注释
    # make menuconfig
    
    # 验证配置
    make defconfig
    
    echo -e "${GREEN}配置完成${NC}"
}

# 下载依赖包
download_packages() {
    echo -e "${YELLOW}[5/6] 下载依赖包...${NC}"
    
    make download -j$(nproc)
    
    echo -e "${GREEN}依赖包下载完成${NC}"
}

# 开始编译
start_build() {
    echo -e "${YELLOW}[6/6] 开始编译固件...${NC}"
    echo "编译过程可能需要 1-3 小时，请耐心等待..."
    echo ""
    
    # 使用所有 CPU 核心编译
    make -j$(nproc) V=s
    
    echo -e "${GREEN}编译完成！${NC}"
}

# 显示输出信息
show_output() {
    echo ""
    echo "=========================================="
    echo -e "${GREEN}编译成功！${NC}"
    echo "=========================================="
    echo ""
    echo "固件输出路径:"
    echo "  bin/targets/ramips/mt7621/"
    echo ""
    echo "WAR1200L 适用的固件文件:"
    ls -lh bin/targets/ramips/mt7621/*war1200l* 2>/dev/null || echo "  (请检查 bin/targets/ramips/mt7621/ 目录)"
    echo ""
    echo "刷机说明:"
    echo "1. 通过 TFTP 或 Breed 恢复模式刷入"
    echo "2. 默认 IP: 192.168.1.1"
    echo "3. 默认用户名: root，密码: 空"
    echo ""
}

# 主函数
main() {
    check_linux
    install_dependencies
    clone_source
    update_feeds
    configure_build
    download_packages
    start_build
    show_output
}

# 运行主函数
main
