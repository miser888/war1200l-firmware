# 手动配置指南 (make menuconfig)

如果不想使用预配置文件，可以手动通过 menuconfig 配置：

## 步骤

```bash
cd immortalwrt
make menuconfig
```

## 目标平台选择

```
Target System (x) MediaTek Ralink MIPS
Subtarget (x) MT7621 based boards
Target Profile (x) TP-LINK WAR1200L
```

## 基础软件包选择

### LuCI 界面
```
LuCI -> Collections -> <*> luci
LuCI -> Collections -> <*> luci-ssl-openssl
```

### LuCI 中文语言包
```
LuCI -> Modules -> Translations -> <*> Chinese (zh-cn)
```

### 基础网络
```
Network -> <*> firewall4
Network -> <*> ppp
Network -> <*> ppp-mod-pppoe
```

### 无线驱动
```
Kernel modules -> Wireless Drivers -> <*> kmod-mt7603
Kernel modules -> Wireless Drivers -> <*> kmod-mt76x2
```

### 系统工具
```
Utilities -> <*> htop
Utilities -> Editors -> <*> nano
```

## 保存配置

按 `Esc` 退出，选择 `Yes` 保存为 `.config`

然后执行：
```bash
make defconfig  # 验证配置
make download   # 下载依赖
make -j$(nproc) # 开始编译
```
