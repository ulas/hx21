#
# luci-theme-bootstrap-hx21 — LuCI Bootstrap with the hx21 palette and Lucide icons
# Based on luci-theme-bootstrap (Apache-2.0, The LuCI Team)
#

include $(TOPDIR)/rules.mk

LUCI_TITLE:=Bootstrap theme with hx21 palette and Lucide icons
LUCI_DEPENDS:=+luci-base
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0 ISC
PKG_MAINTAINER:=Sekonic <https://github.com/ulas>

define Package/luci-theme-bootstrap-hx21/postrm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	uci -q delete luci.themes.BootstrapHX21
	[ "$$(uci -q get luci.main.mediaurlbase)" = "/luci-static/bootstrap-hx21" ] && \
		uci set luci.main.mediaurlbase=/luci-static/bootstrap
	uci commit luci
}
endef

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
