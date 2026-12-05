#!/bin/sh
# luci-theme-bootstrap-hx21 — kaldırma (ROUTER üzerinde çalıştırın)
#
# Kullanım:
#   wget -qO- https://raw.githubusercontent.com/ulas/hx21/main/uninstall.sh | sh
#   ya da internet olmadan:  sh /usr/share/bootstrap-hx21/uninstall.sh
#
# Yaptıkları:
#   1) Bu tema aktifse Bootstrap'a (yoksa mevcut ilk temaya) döner
#   2) Yalnız bu temaya ait dosyaları siler (luci-theme-hx21'e ve paylaşılan
#      resources klasörüne dokunmaz)
#   3) Kurulumda eklenen Türkçe dil paketlerini kaldırır ve önceki LuCI
#      dilini geri yükler (yalnız install.sh'in kendi kurduklarını; önceden
#      kurulu Türkçe paketlere dokunmaz). Atlamak için: KEEP_TR=1
#   4) LuCI önbelleğini temizler

ROOT="${ROOT:-}"
NAME="bootstrap-hx21"
UCI_NAME="BootstrapHX21"
KEEP_TR="${KEEP_TR:-0}"
STATE="$ROOT/usr/share/$NAME/i18n.state"
FALLBACK="/luci-static/bootstrap"

echo "==> luci-theme-bootstrap-hx21 kaldırılıyor"

# 1) Aktif tema buysa başka temaya geç
cur="$(uci -q get luci.main.mediaurlbase 2>/dev/null || true)"
if [ "$cur" = "/luci-static/$NAME" ]; then
	if [ -d "$ROOT/www/luci-static/bootstrap" ]; then
		fb="$FALLBACK"
	else
		alt="$(uci -q show luci 2>/dev/null | sed -n 's/^luci\.themes\.\([^=]*\)=.*/\1/p' | grep -v "^$UCI_NAME\$" | head -1)"
		fb="$( [ -n "$alt" ] && uci -q get "luci.themes.$alt" 2>/dev/null || echo "$FALLBACK")"
	fi
	uci set luci.main.mediaurlbase="$fb"
	echo "    aktif tema -> $fb"
else
	echo "    aktif tema bu değil ($cur), dokunulmadı"
fi
uci -q delete "luci.themes.$UCI_NAME" 2>/dev/null || true
uci commit luci 2>/dev/null || true

# 2) Türkçe dil paketleri ve dil ayarı (durum dosyası silinmeden önce)
if [ "$KEEP_TR" != 1 ] && [ -f "$STATE" ]; then
	PREV_LANG=""; PKGS=""
	. "$STATE"

	echo "==> Türkçe dil ayarı geri alınıyor"
	cur_lang="$(uci -q get luci.main.lang 2>/dev/null || true)"
	if [ "$cur_lang" = tr ]; then
		uci set luci.main.lang="${PREV_LANG:-auto}"
		uci commit luci 2>/dev/null || true
		echo "    LuCI dili -> ${PREV_LANG:-auto}"
	else
		echo "    dil sonradan değiştirilmiş ($cur_lang), dokunulmadı"
	fi

	if [ -n "$PKGS" ]; then
		if command -v apk >/dev/null 2>&1; then
			for p in $PKGS; do apk info 2>/dev/null | grep -qx "$p" && apk del "$p" >/dev/null 2>&1 && echo "    - $p"; done
		elif command -v opkg >/dev/null 2>&1; then
			for p in $PKGS; do opkg list-installed 2>/dev/null | cut -d' ' -f1 | grep -qx "$p" && opkg remove "$p" >/dev/null 2>&1 && echo "    - $p"; done
		else
			echo "    UYARI: apk/opkg yok; elle kaldırın: $PKGS"
		fi
	else
		echo "    kaldırılacak paket yok (Türkçe paketler kurulumdan önce de vardı)"
	fi
elif [ "$KEEP_TR" = 1 ]; then
	echo "    Türkçe dil paketleri korunuyor (KEEP_TR=1)"
fi

# 3) Dosyalar
rm -rf "$ROOT/www/luci-static/$NAME" \
       "$ROOT/www/luci-static/resources/view/$NAME" \
       "$ROOT/usr/share/ucode/luci/template/themes/$NAME" \
       "$ROOT/usr/share/$NAME"
rm -f  "$ROOT/www/luci-static/resources/menu-$NAME.js" \
       "$ROOT/etc/uci-defaults/30_luci-theme-$NAME"
echo "    dosyalar silindi"

# 4) Önbellek
rm -f "$ROOT"/tmp/luci-indexcache* 2>/dev/null || true
rm -rf "$ROOT/tmp/luci-modulecache" 2>/dev/null || true

echo "==> Tamamlandı. Tarayıcıda Ctrl+Shift+R yapın."
echo "    (Paketle kurduysanız bunun yerine: apk del luci-theme-bootstrap-hx21)"
