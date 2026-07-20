# SPDX-License-Identifier: MIT

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-fancontrol
PKG_VERSION:=3.0.0
PKG_RELEASE:=1

LUCI_TITLE:=LuCI fan control and hardware monitor for Cyber 3588 AIB
LUCI_DEPENDS:=+luci-base +luci-compat +smartmontools
LUCI_PKGARCH:=all

PKG_LICENSE:=MIT
PKG_MAINTAINER:=YUQI

define Package/$(PKG_NAME)/conffiles
/etc/fan_config
endef

define Package/$(PKG_NAME)/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	chmod 0755 /etc/init.d/fancontrol /usr/bin/fan_control /usr/bin/sensors_monitor /usr/bin/set_fan_speed 2>/dev/null
	/etc/init.d/fancontrol enable >/dev/null 2>&1 || true
	/etc/init.d/fancontrol start >/dev/null 2>&1 || true
}
exit 0
endef

ifneq ($(wildcard ../../luci.mk),)
include ../../luci.mk
else
include $(TOPDIR)/feeds/luci/luci.mk
endif

# call BuildPackage - OpenWrt buildroot signature
