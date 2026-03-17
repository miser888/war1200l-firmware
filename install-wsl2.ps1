# WSL2 安装脚本
# 右键以管理员身份运行

Write-Host "========================================" -ForegroundColor Green
Write-Host "  WSL2 安装脚本" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# 检查管理员权限
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "错误: 请以管理员身份运行此脚本!" -ForegroundColor Red
    Write-Host "右键点击脚本 → 使用 PowerShell 运行(管理员)" -ForegroundColor Yellow
    pause
    exit 1
}

# 检查 Windows 版本
$osInfo = Get-ComputerInfo
Write-Host "系统信息:" -ForegroundColor Cyan
Write-Host "  Windows 版本: $($osInfo.WindowsVersion)" -ForegroundColor Gray
Write-Host "  OS 版本: $($osInfo.OsVersion)" -ForegroundColor Gray
Write-Host ""

# 启用 WSL
Write-Host "[1/5] 启用 Windows Subsystem for Linux..." -ForegroundColor Yellow
$dismOutput = dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ WSL 已启用" -ForegroundColor Green
} else {
    Write-Host "  ✗ 启用失败: $dismOutput" -ForegroundColor Red
}

# 启用虚拟机平台
Write-Host "[2/5] 启用虚拟机平台..." -ForegroundColor Yellow
$dismOutput = dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ 虚拟机平台已启用" -ForegroundColor Green
} else {
    Write-Host "  ✗ 启用失败: $dismOutput" -ForegroundColor Red
}

# 下载 WSL2 内核更新
Write-Host "[3/5] 下载 WSL2 Linux 内核更新包..." -ForegroundColor Yellow
$wslUrl = "https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi"
$wslInstaller = "$env:TEMP\wsl_update_x64.msi"

try {
    Invoke-WebRequest -Uri $wslUrl -OutFile $wslInstaller -UseBasicParsing
    Write-Host "  ✓ 下载完成" -ForegroundColor Green
    
    Write-Host "  正在安装内核更新包..." -ForegroundColor Yellow
    $installOutput = Start-Process -FilePath "msiexec.exe" -ArgumentList "/i", $wslInstaller, "/quiet", "/norestart" -Wait -PassThru
    if ($installOutput.ExitCode -eq 0) {
        Write-Host "  ✓ 内核更新包安装完成" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ 安装可能已完成，退出码: $($installOutput.ExitCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ✗ 下载失败: $_" -ForegroundColor Red
    Write-Host "  请手动下载安装: https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi" -ForegroundColor Yellow
}

# 设置默认版本
Write-Host "[4/5] 设置 WSL 默认版本为 2..." -ForegroundColor Yellow
try {
    $wslOutput = wsl --set-default-version 2 2>&1
    Write-Host "  ✓ 默认版本已设置为 WSL2" -ForegroundColor Green
} catch {
    Write-Host "  ⚠ 设置默认版本时出错，可能已设置" -ForegroundColor Yellow
}

# 安装 Ubuntu
Write-Host "[5/5] 安装 Ubuntu 22.04 LTS..." -ForegroundColor Yellow
Write-Host "  这可能需要几分钟，请耐心等待..." -ForegroundColor Gray
try {
    wsl --install -d Ubuntu-22.04
    Write-Host "  ✓ Ubuntu 22.04 安装完成" -ForegroundColor Green
} catch {
    Write-Host "  ⚠ 安装过程中断或已安装" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  WSL2 安装完成!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "重要: 请重启电脑以完成安装" -ForegroundColor Red -BackgroundColor Black
Write-Host ""
Write-Host "重启后操作:" -ForegroundColor Cyan
Write-Host "1. 首次启动 Ubuntu 时会要求设置用户名和密码" -ForegroundColor White
Write-Host "2. 打开 Ubuntu 终端，运行:" -ForegroundColor White
Write-Host ""
Write-Host "   cd /mnt/c/Users/Administrator/.qclaw/workspace/firmware" -ForegroundColor Yellow
Write-Host "   chmod +x build-war1200l-mihome.sh" -ForegroundColor Yellow
Write-Host "   ./build-war1200l-mihome.sh" -ForegroundColor Yellow
Write-Host ""
Write-Host "3. 等待 30-60 分钟，固件将生成在:" -ForegroundColor White
Write-Host "   immortalwrt/bin/targets/ramips/mt7621/" -ForegroundColor Gray
Write-Host ""

pause
