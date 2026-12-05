#!/bin/sh
# luci-theme-bootstrap-hx21 — GitHub'dan kurulum (ROUTER üzerinde çalıştırın)
#
# Derleme gerektirmez: tema saf CSS/JS/ucode olduğundan depo arşivini indirip
# dosyaları yerine kopyalar, temayı etkinleştirir, LuCI önbelleğini temizler.
#
# Tek satırda (router SSH içinde):
#   wget -qO- https://raw.githubusercontent.com/ulas/hx21/main/install.sh | sh
#
# Seçenekler (ortam değişkeni ya da argüman):
#   sh install.sh [kullanıcı/depo] [dal|etiket]
#   REPO=ulas/hx21 REF=v1.0.0 sh install.sh     # belirli bir sürümü kur
#   ACTIVATE=0 sh install.sh                     # kur ama aktif temayı değiştirme
#   LANG_TR=0 sh install.sh                      # Türkçe dil paketlerini kurma
#
# Türkçe: luci-i18n-base-tr ve kurulu her luci-app-X için luci-i18n-X-tr
# (depoda varsa) kurulur, LuCI dili "tr" yapılır. Önceki dil ve bu betiğin
# kurduğu paketler /usr/share/bootstrap-hx21/i18n.state dosyasına yazılır;
# uninstall.sh yalnız bunları geri alır.
set -eu

REPO="${1:-${REPO:-ulas/hx21}}"
REF="${2:-${REF:-${BRANCH:-main}}}"
ACTIVATE="${ACTIVATE:-1}"
LANG_TR="${LANG_TR:-1}"
ROOT="${ROOT:-}"                     # test için: sahte kök dizin

NAME="bootstrap-hx21"                # /luci-static/<NAME>, themes/<NAME>
UCI_NAME="BootstrapHX21"             # luci.themes.<UCI_NAME>
MEDIA="/luci-static/$NAME"

case "$REPO" in */*) : ;; *) echo "HATA: REPO 'kullanıcı/depo' biçiminde olmalı (örn. ulas/hx21)"; exit 1 ;; esac

command -v uci >/dev/null 2>&1 || { echo "HATA: uci bulunamadı — bu betik OpenWrt router üzerinde çalışır."; exit 1; }
[ -d "$ROOT/usr/share/ucode/luci" ] || [ -n "$ROOT" ] || {
	echo "HATA: /usr/share/ucode/luci yok. Bu tema ucode tabanlı LuCI ister (OpenWrt 23.05+)."
	exit 1
}

TMP="/tmp/$NAME.$$"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT INT TERM

fetch() { # $1 url  $2 çıktı
	if command -v uclient-fetch >/dev/null 2>&1; then
		uclient-fetch -q -O "$2" "$1" 2>/dev/null && return 0
	fi
	if command -v wget >/dev/null 2>&1; then
		wget -q -O "$2" "$1" 2>/dev/null && return 0
	fi
	if command -v curl >/dev/null 2>&1; then
		curl -fsSL "$1" -o "$2" && return 0
	fi
	return 1
}

SRC=""

# Yerel mod: betik açılmış bir arşivin/klonun içinden çalıştırıldıysa indirme yapma.
# `wget ... | sh` ile çalışınca $0 bir dosya olmaz, bu kontrol sessizce atlanır.
SELF_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd || true)"
if [ -n "$SELF_DIR" ] && [ -d "$SELF_DIR/htdocs/luci-static/$NAME" ] && [ "${FORCE_DOWNLOAD:-0}" != 1 ]; then
	SRC="$SELF_DIR"
	echo "==> Yerel kaynak kullanılıyor (indirme yok): $SRC"
fi

# GitHub: REF'i önce dal, sonra etiket olarak dene (istenen sürüm yoksa başka sürüme düşmez).
if [ -z "$SRC" ]; then
	tries="heads/$REF tags/$REF"
	for r in $tries; do
		URL="https://codeload.github.com/$REPO/tar.gz/refs/$r"
		echo "==> İndiriliyor: $URL"
		rm -rf "$TMP/x"; mkdir -p "$TMP/x"
		if fetch "$URL" "$TMP/src.tgz" && tar xzf "$TMP/src.tgz" -C "$TMP/x" 2>/dev/null; then
			d="$(find "$TMP/x" -mindepth 1 -maxdepth 1 -type d | head -1)"
			if [ -n "$d" ] && [ -d "$d/htdocs/luci-static/$NAME" ]; then
				SRC="$d"; REF="${r#*/}"; break
			fi
		fi
	done
fi

if [ -z "$SRC" ]; then
	echo "HATA: $REPO deposundan tema indirilemedi."
	echo "  - İnternet ve saat doğru mu? (TLS için: date; ntpd çalışıyor mu)"
	echo "  - HTTPS desteği: apk add libustream-mbedtls  (25.x) / opkg install libustream-mbedtls (24.x ve öncesi)"
	echo "  - Depo/dal doğru mu?  https://github.com/$REPO/tree/$REF/htdocs/luci-static/$NAME"
	exit 1
fi
echo "==> Kaynak: $REPO@$REF"

echo "==> Dosyalar yerleştiriliyor"
W="$ROOT/www/luci-static"
T="$ROOT/usr/share/ucode/luci/template/themes/$NAME"
mkdir -p "$W/$NAME" "$W/resources/view/$NAME" "$T"
# eski sürümden kalan ikonlar/dosyalar karışmasın
rm -rf "$W/$NAME"/* "$T"/*
cp -rf "$SRC/htdocs/luci-static/$NAME/." "$W/$NAME/"
cp -f  "$SRC/htdocs/luci-static/resources/menu-$NAME.js" "$W/resources/"
cp -rf "$SRC/htdocs/luci-static/resources/view/$NAME/." "$W/resources/view/$NAME/"
cp -rf "$SRC/ucode/template/themes/$NAME/." "$T/"
find "$W/$NAME" "$W/resources/view/$NAME" "$T" -type d -exec chmod 755 {} + 2>/dev/null || true
find "$W/$NAME" "$W/resources/view/$NAME" "$T" -type f -exec chmod 644 {} + 2>/dev/null || true
chmod 644 "$W/resources/menu-$NAME.js"

# Kaldırma betiğini de router'a bırak (internet olmadan kaldırılabilsin)
mkdir -p "$ROOT/usr/share/$NAME"
cp -f "$SRC/uninstall.sh" "$ROOT/usr/share/$NAME/uninstall.sh" 2>/dev/null && chmod 755 "$ROOT/usr/share/$NAME/uninstall.sh" || true
echo "$REPO@$REF $(date +%Y-%m-%d)" > "$ROOT/usr/share/$NAME/VERSION"

# ------------------------------------------------------------------
# Türkçe dil paketleri + varsayılan dil
# ------------------------------------------------------------------
STATE="$ROOT/usr/share/$NAME/i18n.state"

pm_detect() {
	if command -v apk >/dev/null 2>&1; then echo apk
	elif command -v opkg >/dev/null 2>&1; then echo opkg
	else echo none; fi
}

pm_installed() { # kurulu paket adları, satır başına bir
	case "$PM" in
		apk)  apk info 2>/dev/null ;;
		opkg) opkg list-installed 2>/dev/null | cut -d' ' -f1 ;;
	esac
}

pm_add() {
	case "$PM" in
		apk)  apk add "$1" >/dev/null 2>&1 ;;
		opkg) opkg install "$1" >/dev/null 2>&1 ;;
	esac
}

if [ "$LANG_TR" = 1 ]; then
	echo "==> Türkçe dil paketleri"
	PM="$(pm_detect)"

	if [ "$PM" = none ]; then
		echo "    UYARI: apk/opkg bulunamadı, dil paketleri atlandı"
	else
		echo "    paket listesi güncelleniyor ($PM update)"
		$PM update >/dev/null 2>&1 || echo "    UYARI: $PM update başarısız, mevcut liste ile devam"

		INSTALLED="$(pm_installed)"
		is_installed() { printf '%s\n' "$INSTALLED" | grep -qx "$1"; }

		# İstenen paketler: temel + kurulu her luci-app-X için luci-i18n-X-tr
		WANT="luci-i18n-base-tr"
		for app in $(printf '%s\n' "$INSTALLED" | sed -n 's/^luci-app-\(.*\)$/\1/p'); do
			WANT="$WANT luci-i18n-$app-tr"
		done

		# Önceki durum (güncellemede ilk kurulumun bilgisi korunur)
		PREV_LANG=""; PKGS=""; HAVE_STATE=0
		if [ -f "$STATE" ]; then . "$STATE"; HAVE_STATE=1; fi
		[ "$HAVE_STATE" = 1 ] || PREV_LANG="$(uci -q get luci.main.lang 2>/dev/null || echo auto)"

		added=0; skipped=0
		for p in $WANT; do
			if is_installed "$p"; then
				continue                         # zaten vardı: bizim değil, dokunma
			elif pm_add "$p"; then
				PKGS="$PKGS $p"; added=$((added + 1))
				echo "    + $p"
			else
				skipped=$((skipped + 1))         # depoda Türkçesi yok
			fi
		done
		[ "$skipped" -gt 0 ] && echo "    ($skipped uygulamanın Türkçe paketi depoda yok, atlandı)"
		[ "$added" -eq 0 ] && echo "    yeni paket yok (zaten kurulu)"

		mkdir -p "$(dirname "$STATE")"
		{
			echo "# bootstrap-hx21 tarafından yazıldı — uninstall.sh bunu geri alır"
			echo "PREV_LANG='$PREV_LANG'"
			echo "PKGS='$(echo $PKGS)'"
		} > "$STATE"

		uci set luci.main.lang=tr
		echo "    LuCI dili -> tr (önceki: $PREV_LANG)"
	fi
fi

echo "==> Tema kaydediliyor"
uci set "luci.themes.$UCI_NAME=$MEDIA"
if [ "$ACTIVATE" = 1 ]; then
	uci set "luci.main.mediaurlbase=$MEDIA"
	echo "    aktif tema -> $MEDIA"
fi
uci commit luci

echo "==> LuCI önbelleği temizleniyor"
rm -f "$ROOT"/tmp/luci-indexcache* 2>/dev/null || true
rm -rf "$ROOT/tmp/luci-modulecache" 2>/dev/null || true
if [ -z "$ROOT" ]; then
	/etc/init.d/rpcd reload 2>/dev/null || true
fi

echo ""
echo "==> Bitti. Tarayıcıda Ctrl+Shift+R yapın."
echo "    Tema seçimi: System → System → Language and Style → $UCI_NAME"
echo "    Güncelleme: aynı komutu tekrar çalıştırın."
echo "    Kaldırma:   sh /usr/share/$NAME/uninstall.sh"
