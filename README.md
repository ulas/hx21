# luci-theme-bootstrap-hx21

OpenWrt'nin varsayılan **Bootstrap** LuCI teması — [luci-theme-hx21](https://github.com/ulas/luci-theme-hx21) paleti ve **Lucide** ikonlarıyla.

- Palet: adaçayı `#6D9886` / `#5C8674` / `#2A5E4B`, bej `#D9CAB3`, tan `#AF946A`, mürekkep `#212121`, kırık beyaz `#F6F6F6`
- Font: Montserrat (variable, Türkçe karakterler dahil, router'da yerel — CDN yok)
- Lucide ikonlar: üst menü bölümleri, açılır menü sayfaları, butonlar (Kaydet/Uygula/Sıfırla/Ekle/Sil/Düzenle/Yenile…), uyarılar, giriş ekranı
- Yalnız açık (light) tema, dark mod kapalı
- `cascade.css` / `mobile.css` upstream'den **değiştirilmeden** alındı; tüm stil `hx21.css` katmanında → upstream güncellemesi = iki dosyayı kopyalamak

## Kurulum

Router'a SSH ile bağlanıp tek satır:

```sh
wget -qO- https://raw.githubusercontent.com/ulas/hx21/main/install.sh | sh
```

Betik depoyu indirir, dosyaları yerleştirir, temayı **BootstrapHX21** adıyla kaydedip etkinleştirir, **Türkçe dil paketlerini kurup LuCI dilini Türkçe yapar** ve LuCI önbelleğini temizler. Ardından tarayıcıda **Ctrl+Shift+R**.

**Türkçe dil:** `luci-i18n-base-tr` ile kurulu her `luci-app-X` için depoda varsa `luci-i18n-X-tr` kurulur (OpenWrt 25.x'te `apk`, 24.x ve öncesinde `opkg`), ardından `luci.main.lang=tr` ayarlanır. Önceki dil ve betiğin kurduğu paketler `/usr/share/bootstrap-hx21/i18n.state` dosyasına yazılır; önceden kurulu Türkçe paketler listeye girmez. Güncellemede ilk kurulumun kaydı korunur. Sonradan yeni bir LuCI uygulaması kurarsanız Türkçesi için kurulum komutunu tekrar çalıştırmanız yeterli.

| Seçenek | Örnek | Ne yapar |
|---|---|---|
| `REF` | `… \| REF=v1.0.0 sh` | Belirli bir dal/etiketi kurar (yoksa hata verir, başka sürüme düşmez) |
| `ACTIVATE=0` | `… \| ACTIVATE=0 sh` | Kurar ama aktif temayı değiştirmez |
| `LANG_TR=0` | `… \| LANG_TR=0 sh` | Türkçe dil paketlerini kurmaz, dile dokunmaz |
| `REPO` | `… \| REPO=kullanici/fork sh` | Başka bir depodan (fork) kurar |

**Güncelleme:** aynı komutu tekrar çalıştırın (eski dosyalar temizlenip yenileri yazılır).
Kurulu sürüm: `cat /usr/share/bootstrap-hx21/VERSION`

**Kaldırma:** ayrıntılar için [Kaldırma](#kaldırma) bölümüne bakın.

`wget` HTTPS hatası verirse: `apk add libustream-mbedtls` (OpenWrt 25.x) / `opkg install libustream-mbedtls` (24.x ve öncesi), ve router saatinin doğru olduğundan emin olun.

**Paket olarak:** klasörü OpenWrt SDK'da `package/luci-theme-bootstrap-hx21` altına koyun (luci feed'i kurulu olmalı), `make package/luci-theme-bootstrap-hx21/compile`.

## Kaldırma

### 1. Betikle kaldırma (önerilen)

Kurulum sırasında router'a bir kopya bırakılır, internet gerekmez:

```sh
sh /usr/share/bootstrap-hx21/uninstall.sh
```

Router'da kopya yoksa (örneğin elle silindiyse) GitHub'dan:

```sh
wget -qO- https://raw.githubusercontent.com/ulas/hx21/main/uninstall.sh | sh
```

Ardından tarayıcıda **Ctrl+Shift+R**.

### 2. Paketle kurduysanız

`.ipk`/`.apk` paketi olarak kurduysanız betik yerine paket yöneticisini kullanın. Paketin kaldırma adımı aktif temayı Bootstrap'a döndürür:

```sh
apk del luci-theme-bootstrap-hx21      # OpenWrt 25.x
opkg remove luci-theme-bootstrap-hx21  # OpenWrt 24.x ve öncesi
```

### Betik ne yapar?

1. **Türkçe dili geri alır:** kurulumun kaydettiği önceki dile döner (kayıt yoksa `auto`). Dili kurulumdan sonra elle değiştirdiyseniz dokunmaz. Yalnızca **kurulum betiğinin eklediği** Türkçe paketleri kaldırır; kurulumdan önce de kurulu olanlar kalır. Türkçeyi korumak için: `KEEP_TR=1 sh /usr/share/bootstrap-hx21/uninstall.sh`
2. **Aktif temayı değiştirir:** BootstrapHX21 aktifse Bootstrap'a döner. Bootstrap kurulu değilse kayıtlı ilk temaya geçer. Başka bir tema aktifse ona dokunmaz.
3. **Tema kaydını siler:** `luci.themes.BootstrapHX21`
4. **Yalnız bu temanın dosyalarını siler:**

   | Yol | İçerik |
   |---|---|
   | `/www/luci-static/bootstrap-hx21/` | CSS, fontlar, ikonlar |
   | `/www/luci-static/resources/menu-bootstrap-hx21.js` | Menü (Lucide ikonlu) |
   | `/www/luci-static/resources/view/bootstrap-hx21/` | Giriş ekranı |
   | `/usr/share/ucode/luci/template/themes/bootstrap-hx21/` | Şablonlar |
   | `/usr/share/bootstrap-hx21/` | Kaldırma betiği kopyası, `VERSION`, `i18n.state` |
   | `/etc/uci-defaults/30_luci-theme-bootstrap-hx21` | Varsa |

5. **LuCI önbelleğini temizler:** `/tmp/luci-indexcache*`, `/tmp/luci-modulecache`

**Dokunmadıkları:** [luci-theme-hx21](https://github.com/ulas/luci-theme-hx21) (`/luci-static/hx21`), orijinal Bootstrap ve diğer temalar, paylaşılan `resources/` klasöründeki başka dosyalar, ağ/sistem ayarlarınız.

Betiği iki kez çalıştırmak zararsızdır. Tema zaten kaldırılmışsa yalnızca bilgi verir.

### Kaldırıldığını doğrulama

```sh
uci get luci.main.mediaurlbase       # /luci-static/bootstrap (ya da seçtiğiniz tema) olmalı
uci get luci.main.lang               # kurulumdan önceki dil (çoğunlukla auto)
apk info | grep i18n                 # (24.x: opkg list-installed | grep i18n) yalnız önceden kurulu olanlar
uci -q get luci.themes.BootstrapHX21  # çıktı vermemeli
ls /www/luci-static | grep hx21       # yalnız "hx21" (diğer tema) görünebilir, "bootstrap-hx21" görünmemeli
```

### Elle kaldırma

Betik çalışmazsa aynı adımlar elle:

```sh
cat /usr/share/bootstrap-hx21/i18n.state   # PREV_LANG ve PKGS değerlerini not edin
uci set luci.main.mediaurlbase=/luci-static/bootstrap
uci set luci.main.lang=auto                 # ya da PREV_LANG
uci -q delete luci.themes.BootstrapHX21
uci commit luci
rm -rf /www/luci-static/bootstrap-hx21 \
       /www/luci-static/resources/view/bootstrap-hx21 \
       /usr/share/ucode/luci/template/themes/bootstrap-hx21 \
       /usr/share/bootstrap-hx21
rm -f  /www/luci-static/resources/menu-bootstrap-hx21.js \
       /etc/uci-defaults/30_luci-theme-bootstrap-hx21
rm -f  /tmp/luci-indexcache*; rm -rf /tmp/luci-modulecache
apk del luci-i18n-base-tr luci-i18n-firewall-tr   # PKGS'teki paketler (24.x: opkg remove …)
```

### Sorun giderme

| Belirti | Çözüm |
|---|---|
| Kaldırdıktan sonra LuCI boş sayfa ya da "template not found" hatası veriyor | Aktif tema hâlâ silinen temayı gösteriyor: `uci set luci.main.mediaurlbase=/luci-static/bootstrap && uci commit luci`, ardından önbelleği temizleyin. |
| Bootstrap da kurulu değil | Başka bir temaya geçin (`uci show luci.themes` ile listeleyin) ya da Bootstrap'ı kurun: `apk add luci-theme-bootstrap` / `opkg install luci-theme-bootstrap`. |
| Kaldırdıktan sonra LuCI hâlâ Türkçe | Türkçe paketler kurulumdan önce de kuruluydu ya da `KEEP_TR=1` kullanıldı. Dili değiştirmek için: `uci set luci.main.lang=auto && uci commit luci` |
| Bazı uygulama sayfaları İngilizce kaldı | O uygulamanın Türkçe paketi depoda yok ya da uygulama tema kurulduktan sonra kuruldu. Kurulum komutunu tekrar çalıştırın. |
| Sayfa hâlâ eski görünüyor | Tarayıcı önbelleği: **Ctrl+Shift+R**. Gerekirse `/etc/init.d/rpcd reload`. |
| GitHub'dan indirilen betik çalışmıyor | Router'daki kopyayı kullanın: `sh /usr/share/bootstrap-hx21/uninstall.sh`, ya da yukarıdaki elle kaldırma adımlarını uygulayın. |

## LuCI'nin ortak öğeleri

Bazı renkler ve ikonlar temadan değil, LuCI'nin kendisinden gelir. Tema bunları LuCI dosyalarına **dokunmadan** değiştirir; tema değiştirilince veya kaldırılınca LuCI'nin kendi görünümü geri gelir.

| Öğe | Nereden gelir | Tema ne yapar |
|---|---|---|
| Ağ ikonları (ethernet, port, köprü, wifi, sinyal, VLAN, tünel, WireGuard…) | `/luci-static/resources/icons/*.svg` (tüm temalar için ortak) | `hx21-net.js` sayfadaki `<img>` adreslerini temanın `net/` klasöründeki Lucide karşılıklarına yönlendirir |
| Gerçek zamanlı grafikler (yük, bant genişliği, kablosuz, bağlantılar) | `resources/svg/*.svg` içinde satır içi renkler | `hx21.css` serileri palete çevirir: 1. `#497362`, 2. `#6D9886`, 3. `#8E7651`, diğer `#6A6A6A`; ızgara açık gri, etiketler gölgesiz |
| Kanal analizi | BSSID'den rastgele türetilen renkler | `hx21-net.js` sırayla paletten boyar (yerel arayüz ilk renk); etiketler ≥4.5:1 koyu tonlarda |
| Bölge renkleri | lan `#90f090`, wan `#f09090`, diğerleri rastgele | lan `#C9DDD4`, wan `#D9CAB3`, diğer `#E8E1D5`, bölgesiz `#EFEFEF` |

İkon eşlemesi: ethernet/port → `ethernet-port`, PoE port → `plug-zap`, bridge → `network`, switch → `split`, vlan → `layers`, alias → `link`, tunnel → `waypoints`, vrf → `route`, wireguard → `shield`, wifi → `wifi` / `wifi-off`, sinyal → iki tonlu `signal`, yükleniyor → dönen `loader-circle`. Açık durum `#497362`, kapalı `#9E9E9E`.

İkonları yeniden üretmek: `npm i lucide-static && python3 tools/build-net-icons.py node_modules/lucide-static/icons`

**Buton ikonları:** Kaydet, Ekle, Sil, İndir, Ara, Yukarı/Aşağı her yerde ikonludur. Anlamı bağlama göre değişenler yalnız kendi yerinde ikon alır: kalem yalnız tablo satırındaki Düzenle'de, onay ve sıfırla yalnız sayfa sonundaki Kaydet ve Uygula / Sıfırla'da. Böylece "Refresh Channels" kalem, "Enable DNS lookups" onay ikonu almaz.

## İkon eşlemesi

`htdocs/luci-static/resources/menu-bootstrap-hx21.js` içindeki `SECTION_ICONS` / `PAGE_ICONS`.
Yeni ikon: `lucide-static` paketinden `.svg`'yi `htdocs/luci-static/bootstrap-hx21/icons/` altına koyup eşlemeye ekleyin.
Bilinmeyen sayfalar `circle-small`, bilinmeyen bölümler `layout-grid` alır.

## Lisans

Apache-2.0 (LuCI Bootstrap tabanı) · Lucide ikonları ISC (`LICENSE.lucide`) · Montserrat OFL-1.1

## Renk kontrastı (WCAG 2.1 AA)

Adaçayı `#6D9886` kırık beyaz yazıyla yalnız **3.0:1** verdiği için dolgulu yüzeylerde AA ölçütüne uyan koyu ton kullanılır:

| Yüzey | Zemin | Yazı | Oran |
|---|---|---|---|
| Dolgulu buton / rozet / onay kutusu / giriş ikonu | `#497362` | `#F6F6F6` | 4.97:1 ✓ |
| Dolgulu buton hover | `#3E6857` | `#F6F6F6` | 5.85:1 ✓ |
| Yıkıcı buton | `#212121` | `#F6F6F6` | 14.90:1 ✓ |

`#6D9886` vurgu rengi olarak kalır (kenarlık, aktif çizgi, ikon, ilerleme çubuğu). Tüm çiftler: `python3 tools/contrast-check.py` (grafik, kanal analizi, ağ ikonu ve bölge çiftleri dahil).
Render edilmiş sayfalarda axe-core `color-contrast` denetimi: 0 ihlal.
