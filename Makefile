# SPDX-License-Identifier: MIT

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-fancontrol
PKG_VERSION:=1.0
PKG_RELEASE:=2

LUCI_TITLE:=LuCI fan control and hardware monitor for Cyber 3588 AIB
LUCI_DEPENDS:=+luci-base +luci-compat +smartmontools
LUCI_PKGARCH:=all

PKG_LICENSE:=MIT
PKG_MAINTAINER:=YUQI

# LuCI copies root/ with cp -pR.  Windows worktrees do not preserve the
# executable bit, so set it explicitly in the staging directory.
define Build/Prepare/$(PKG_NAME)
	chmod 0755 \
		$(PKG_BUILD_DIR)/root/etc/init.d/fancontrol \
		$(PKG_BUILD_DIR)/root/etc/uci-defaults/99-fancontrol \
		$(PKG_BUILD_DIR)/root/usr/bin/fan_control \
		$(PKG_BUILD_DIR)/root/usr/bin/sensors_monitor \
		$(PKG_BUILD_DIR)/root/usr/bin/set_fan_speed
endef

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
