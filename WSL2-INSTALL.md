# WSL2 安装与编译完整指南

## 第一步：检查系统要求

- Windows 10 版本 1903 或更高（内部版本 18362.1049+）
- 或 Windows 11
- BIOS 中启用虚拟化（Intel VT-x / AMD-V）

## 第二步：启用 WSL2 (管理员 PowerShell)

以**管理员身份**运行 PowerShell，依次执行：

```powershell
# 1. 启用 WSL
wsl --install

# 如果提示 wsl 不是命令，使用以下方式：
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart

# 2. 下载 WSL2 Linux 内核更新包
# 访问 https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi
# 下载并安装

# 3. 设置 WSL 默认版本为 2
wsl --set-default-version 2
```

## 第三步：安装 Ubuntu 22.04

```powershell
# 查看可用发行版
wsl --list --online

# 安装 Ubuntu 22.04
wsl --install -d Ubuntu-22.04

# 如果已安装其他版本，设置为默认
wsl --set-default Ubuntu-22.04
```

安装过程中会提示设置用户名和密码。

## 第四步：配置 Ubuntu 环境

启动 Ubuntu 终端，执行：

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装编译依赖
sudo apt install -y \
    build-essential clang flex bison g++ gawk \
    gcc-multilib g++-multilib gettext git libncurses5-dev \
    libssl-dev python3-distutils rsync unzip zlib1g-dev \
    file wget

# 验证安装
gcc --version
git --version
```

## 第五步：开始编译

```bash
# 进入 Windows 工作目录
cd /mnt/c/Users/Administrator/.qclaw/workspace/firmware

# 运行编译脚本
chmod +x build-war1200l-mihome.sh
./build-war1200l-mihome.sh
```

## 一键安装脚本

保存为 `install-wsl2.ps1`，右键以管理员运行：

```powershell
# install-wsl2.ps1
Write-Host "=== WSL2 安装脚本 ===" -ForegroundColor Green

# 检查管理员权限
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "请以管理员身份运行此脚本!" -ForegroundColor Red
    exit 1
}

# 启用 WSL
Write-Host "[1/5] 启用 WSL..." -ForegroundColor Yellow
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart

# 启用虚拟机平台
Write-Host "[2/5] 启用虚拟机平台..." -ForegroundColor Yellow
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart

# 下载 WSL2 内核更新
Write-Host "[3/5] 下载 WSL2 内核更新包..." -ForegroundColor Yellow
$wslUrl = "https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi"
$wslInstaller = "$env:TEMP\wsl_update_x64.msi"
Invoke-WebRequest -Uri $wslUrl -OutFile $wslInstaller
Write-Host "正在安装 WSL2 内核更新包..."
Start-Process -FilePath "msiexec.exe" -ArgumentList "/i", $wslInstaller, "/quiet", "/norestart" -Wait

# 设置默认版本
Write-Host "[4/5] 设置 WSL 默认版本为 2..." -ForegroundColor Yellow
wsl --set-default-version 2

# 安装 Ubuntu
Write-Host "[5/5] 安装 Ubuntu 22.04..." -ForegroundColor Yellow
wsl --install -d Ubuntu-22.04

Write-Host "=== 安装完成 ===" -ForegroundColor Green
Write-Host "请重启电脑，然后运行 Ubuntu 完成设置" -ForegroundColor Yellow
Write-Host "重启后，在 Ubuntu 中运行:"
Write-Host "  cd /mnt/c/Users/Administrator/.qclaw/workspace/firmware"
Write-Host "  ./build-war1200l-mihome.sh"
```

## 常见问题

### Q: 提示 "虚拟化未启用"
A: 进入 BIOS → 启用 Intel VT-x 或 AMD-V → 保存重启

### Q: WSL 安装失败
A: 确保 Windows 版本足够新，运行 Windows Update

### Q: Ubuntu 无法启动
A: 以管理员运行 `wsl --shutdown` 后重试

### Q: 编译时内存不足
A: 创建 `.wslconfig` 文件增加内存：
```
# C:\Users\你的用户名\.wslconfig
[wsl2]
memory=4GB
processors=4
```

## 编译完成后

固件位置：
```
\\wsl$\Ubuntu-22.04\home\你的用户名\immortalwrt\bin\targets\ramips\mt7621\
```

或在 Windows 中访问：
```
C:\Users\Administrator\.qclaw\workspace\firmware\immortalwrt\bin\targets\ramips\mt7621\
```
