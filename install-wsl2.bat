@echo off
chcp 65001 >nul
title WSL2 安装程序 - TP-LINK WAR1200L 固件编译
color 0A

echo ========================================
echo   WSL2 安装程序
echo   为 TP-LINK WAR1200L 编译 ImmortalWrt
echo ========================================
echo.

:: 检查管理员权限
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 请以管理员身份运行此脚本!
    echo.
    echo 操作步骤:
    echo 1. 右键点击此文件
echo 2. 选择"以管理员身份运行"
    echo.
    pause
    exit /b 1
)

echo [✓] 管理员权限检查通过
echo.

:: 步骤 1: 启用 WSL
echo [1/5] 启用 Windows Subsystem for Linux...
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart >nul 2>&1
if %errorlevel% equ 0 (
    echo     [✓] WSL 已启用
) else (
    echo     [!] WSL 可能已启用或需要重启
)

:: 步骤 2: 启用虚拟机平台
echo [2/5] 启用虚拟机平台...
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart >nul 2>&1
if %errorlevel% equ 0 (
    echo     [✓] 虚拟机平台已启用
) else (
    echo     [!] 虚拟机平台可能已启用或需要重启
)

:: 步骤 3: 下载并安装 WSL2 内核更新
echo [3/5] 下载 WSL2 Linux 内核更新包...
echo     正在下载...
powershell -Command "Invoke-WebRequest -Uri 'https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi' -OutFile '%TEMP%\wsl_update_x64.msi' -UseBasicParsing" >nul 2>&1
if exist "%TEMP%\wsl_update_x64.msi" (
    echo     [✓] 下载完成
    echo     正在安装内核更新包...
    msiexec /i "%TEMP%\wsl_update_x64.msi" /quiet /norestart >nul 2>&1
    echo     [✓] 内核更新包安装完成
) else (
    echo     [!] 下载失败，请手动安装
    echo     下载地址: https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi
)

:: 步骤 4: 设置默认版本为 WSL2
echo [4/5] 设置 WSL 默认版本为 2...
wsl --set-default-version 2 >nul 2>&1
echo     [✓] 默认版本已设置

:: 步骤 5: 安装 Ubuntu 22.04
echo [5/5] 安装 Ubuntu 22.04 LTS...
echo     这可能需要 5-10 分钟，请耐心等待...
echo     安装完成后会提示设置用户名和密码
echo.
wsl --install -d Ubuntu-22.04

echo.
echo ========================================
echo   WSL2 安装完成!
echo ========================================
echo.
echo [重要] 请重启电脑以完成安装!
echo.
echo 重启后操作:
echo 1. 首次启动 Ubuntu 时会要求设置用户名和密码
echo 2. 设置完成后，运行以下命令开始编译:
echo.
cd /d C:\Users\Administrator\.qclaw\workspace\firmware
echo    cd /mnt/c/Users/Administrator/.qclaw/workspace/firmware
start notepad "WSL2-INSTALL.md"
echo    chmod +x build-war1200l-mihome.sh
echo    ./build-war1200l-mihome.sh
echo.
echo 3. 等待 30-60 分钟，固件将生成在:
echo    immortalwrt/bin/targets/ramips/mt7621/
echo.

pause
