#!/usr/bin/env python3
"""
LuCI'nin ortak ağ ikonları (/luci-static/resources/icons/*.svg) için
hx21 paletinde Lucide karşılıklarını üretir.

Çıktı: htdocs/luci-static/bootstrap-hx21/net/<aynı dosya adı>.svg
Tema bu dosyaları ortak klasöre YAZMAZ; hx21-net.js sayfadaki <img>
adreslerini bu kopyalara yönlendirir (öbür temalar etkilenmez).

Kullanım:  npm i lucide-static && python3 tools/build-net-icons.py [lucide-static/icons yolu]
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'htdocs', 'luci-static', 'bootstrap-hx21', 'net')
LUCIDE = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'node_modules', 'lucide-static', 'icons')

UP = '#497362'      # adaçayı dolgu — beyazda 5.37:1
DOWN = '#9E9E9E'    # devre dışı gri
TRACK = '#D4D4D4'   # sinyalde boş çubuk

# LuCI adı  →  (Lucide adı, renk)
MAP = {
    'ethernet':           ('ethernet-port', UP),
    'ethernet_disabled':  ('ethernet-port', DOWN),
    'port_up':            ('ethernet-port', UP),
    'port_down':          ('ethernet-port', DOWN),
    'port_pse_up':        ('plug-zap', UP),
    'port_pse_down':      ('plug-zap', DOWN),
    'bridge':             ('network', UP),
    'bridge_disabled':    ('network', DOWN),
    'switch':             ('split', UP),
    'switch_disabled':    ('split', DOWN),
    'vlan':               ('layers', UP),
    'vlan_disabled':      ('layers', DOWN),
    'alias':              ('link', UP),
    'alias_disabled':     ('link', DOWN),
    'tunnel':             ('waypoints', UP),
    'tunnel_disabled':    ('waypoints', DOWN),
    'vrf':                ('route', UP),
    'vrf_disabled':       ('route', DOWN),
    'wireguard':          ('shield', UP),
    'wireguard_disabled': ('shield', DOWN),
    'wifi':               ('wifi', UP),
    'wifi_disabled':      ('wifi-off', DOWN),
}

# Lucide "signal" çubukları; açık çubuk sayısı seviyeye göre
SIGNAL_BARS = ['M2 20h.01', 'M7 20v-4', 'M12 20v-8', 'M17 20V8', 'M22 4v16']
SIGNAL = {
    'signal-none':    0,
    'signal-000-000': 1,
    'signal-000-025': 2,
    'signal-025-050': 3,
    'signal-050-075': 4,
    'signal-075-100': 5,
}

HEAD = ('<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" '
        'fill="none" stroke-linecap="round" stroke-linejoin="round"')


def inner(name):
    with open(os.path.join(LUCIDE, name + '.svg')) as f:
        s = f.read()
    body = re.search(r'<svg[^>]*>(.*)</svg>', s, re.S).group(1)
    return re.sub(r'\s*\n\s*', '', body).replace(' />', '/>')


def write(name, svg):
    with open(os.path.join(OUT, name + '.svg'), 'w') as f:
        f.write(svg + '\n')


def main():
    os.makedirs(OUT, exist_ok=True)

    for luci, (lucide, color) in MAP.items():
        write(luci, f'{HEAD} stroke="{color}" stroke-width="1.75">{inner(lucide)}</svg>')

    for luci, on in SIGNAL.items():
        paths = ''.join(f'<path d="{d}" stroke="{UP if i < on else TRACK}"/>'
                        for i, d in enumerate(SIGNAL_BARS))
        write(luci, f'{HEAD} stroke-width="2.4">{paths}</svg>')

    # Yükleniyor: Lucide loader-circle, kendi kendine döner
    spin = ('<g>' + inner('loader-circle') +
            '<animateTransform attributeName="transform" type="rotate" from="0 12 12" '
            'to="360 12 12" dur="0.9s" repeatCount="indefinite"/></g>')
    write('loading', f'{HEAD} stroke="{UP}" stroke-width="2">{spin}</svg>')

    print('%d ikon yazıldı → %s' % (len(MAP) + len(SIGNAL) + 1, os.path.normpath(OUT)))


if __name__ == '__main__':
    main()
