#!/bin/sh

set -eu

BASE_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

install -d /etc/init.d /etc/uci-defaults
install -d /usr/bin
install -d /usr/lib/lua/luci/controller /usr/lib/lua/luci/view
install -d /usr/share/rpcd/acl.d

if [ ! -f /etc/fan_config ]; then
	install -m 0644 "$BASE_DIR/root/etc/fan_config" /etc/fan_config
fi

install -m 0755 "$BASE_DIR/root/etc/init.d/fancontrol" /etc/init.d/fancontrol
install -m 0755 "$BASE_DIR/root/usr/bin/fan_control" /usr/bin/fan_control
install -m 0755 "$BASE_DIR/root/usr/bin/sensors_monitor" /usr/bin/sensors_monitor
install -m 0755 "$BASE_DIR/root/usr/bin/set_fan_speed" /usr/bin/set_fan_speed
install -m 0644 "$BASE_DIR/root/usr/lib/lua/luci/controller/sensors.lua" /usr/lib/lua/luci/controller/sensors.lua
install -m 0644 "$BASE_DIR/root/usr/lib/lua/luci/view/sensors_monitor.htm" /usr/lib/lua/luci/view/sensors_monitor.htm
install -m 0644 "$BASE_DIR/root/usr/share/rpcd/acl.d/luci-app-sensors.json" /usr/share/rpcd/acl.d/luci-app-sensors.json

/etc/init.d/fancontrol enable
/etc/init.d/fancontrol restart
/etc/init.d/rpcd restart >/dev/null 2>&1 || true
/etc/init.d/uhttpd restart >/dev/null 2>&1 || true

echo "Installed. Open LuCI: Status -> Hardware Monitor"
