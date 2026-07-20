# luci-app-fancontrol

基于 `install_fan_control.sh` 拆分而来的 OpenWrt LuCI 风扇控制与硬件监控插件，适用于 Cyber 3588 AIB。

## 功能

- 支持 DTS 内核温控与 raw PWM 脚本接管两种控制方式
- raw 模式支持 PID 自动温控与手动调速
- 显示 CPU、Wi-Fi、存储设备、5G 模块与风扇状态
- LuCI 页面路径：`状态 -> 硬件监控`

默认使用 `control_backend=dts`，由内核 `pwm_fan` 驱动和 DTS thermal trip 管理风扇转速。切换到 raw 模式后，插件会卸载 `pwm_fan` 并由脚本直接控制 PWM。

## 编译

将本目录复制到 OpenWrt 或 ImmortalWrt 源码树：

```sh
cp -r /path/to/luci-app-fancontrol package/luci-app-fancontrol
chmod +x package/luci-app-fancontrol/root/etc/init.d/fancontrol
chmod +x package/luci-app-fancontrol/root/etc/uci-defaults/99-fancontrol
chmod +x package/luci-app-fancontrol/root/usr/bin/fan_control
chmod +x package/luci-app-fancontrol/root/usr/bin/sensors_monitor
chmod +x package/luci-app-fancontrol/root/usr/bin/set_fan_speed
make menuconfig
make package/luci-app-fancontrol/compile V=s
```

在 `menuconfig` 中选择：

```text
LuCI -> Applications -> luci-app-fancontrol
```

## 依赖

插件依赖：

- `luci-base`
- `luci-compat`
- `smartmontools`

5G 模块温度读取为可选功能。当系统存在 `/usr/libexec/rpcd/modem_ctrl` 时会自动读取。

## 直接安装

将整个目录复制到路由器，例如 `/tmp/luci-app-fancontrol`，执行：

```sh
sh /tmp/luci-app-fancontrol/install-router.sh
```

安装完成后打开 LuCI 的 `状态 -> 硬件监控`。

## 配置

配置文件位于：

```text
/etc/fan_config
```

常用命令：

```sh
/etc/init.d/fancontrol restart
/etc/init.d/fancontrol status
```
