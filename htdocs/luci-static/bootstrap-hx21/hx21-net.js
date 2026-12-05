/*
 * luci-theme-bootstrap-hx21 — ağ ikonları ve kanal analizi renkleri
 *
 * 1) LuCI'nin ortak ikonlarını (/luci-static/resources/icons/*.svg) bu temanın
 *    net/ klasöründeki Lucide karşılıklarına yönlendirir. Ortak dosyalara
 *    dokunulmaz; tema değişince LuCI'nin kendi ikonları geri gelir.
 * 2) Kanal analizinde BSSID'den rastgele türetilen renkleri hx21 paletine
 *    çevirir: ilk çizilen (yerel arayüz) ilk renk, komşular sırayla.
 */
(function () {
	'use strict';

	var self = document.currentScript;
	if (!self || !self.src)
		return;

	var BASE = self.src.replace(/[^\/]*(\?.*)?$/, '') + 'net/';

	var ICONS = {};
	('alias alias_disabled bridge bridge_disabled ethernet ethernet_disabled loading ' +
	 'port_down port_pse_down port_pse_up port_up signal-000-000 signal-000-025 ' +
	 'signal-025-050 signal-050-075 signal-075-100 signal-none switch switch_disabled ' +
	 'tunnel tunnel_disabled vlan vlan_disabled vrf vrf_disabled wifi wifi_disabled ' +
	 'wireguard wireguard_disabled').split(' ').forEach(function (n) { ICONS[n] = true; });

	var ICON_RE = /\/luci-static\/resources\/icons\/([A-Za-z0-9_-]+)\.svg(?:[?#].*)?$/;

	function fixImg(img) {
		var src = img.getAttribute('src');
		var m = src && ICON_RE.exec(src);

		if (m && ICONS[m[1]])
			img.setAttribute('src', BASE + m[1] + '.svg');
	}

	/* ---- kanal analizi ------------------------------------------------ */

	/* [çizgi/nokta (beyazda ≥3:1), etiket metni (beyazda ≥4.5:1)] */
	var PALETTE = [
		[ '#497362', '#497362' ],  /* 5.37 / 5.37 — yerel arayüz */
		[ '#8E7651', '#856E49' ],  /* 4.32 / 4.86 */
		[ '#6D9886', '#557F6E' ],  /* 3.24 / 4.52 */
		[ '#9A825D', '#8B734E' ],  /* 3.67 / 4.51 */
		[ '#6A6A6A', '#6A6A6A' ],  /* 5.41 / 5.41 */
		[ '#2A5E4B', '#2A5E4B' ]   /* 7.50 / 7.50 */
	];
	var assigned = {};
	var next = 0;

	function paletteFor(color) {
		color = color.toLowerCase();

		if (!(color in assigned))
			assigned[color] = PALETTE[next++ % PALETTE.length];

		return assigned[color];
	}

	function isChannelPage() {
		return document.body && document.body.getAttribute('data-page') === 'admin-status-channel_analysis';
	}

	var HEX = /#([0-9a-f]{6})\b/i;

	function recolor(el) {
		if (el.getAttribute('data-hx21'))
			return;

		var style = el.getAttribute('style') || '';
		var tag = el.tagName.toLowerCase();
		var m, c;

		if (tag === 'polyline' && (m = /stroke:\s*(#[0-9a-f]{6})/i.exec(style))) {
			c = paletteFor(m[1])[0];
			el.setAttribute('style', 'fill:' + c + ';fill-opacity:.2;stroke:' + c + ';stroke-width:1.25');
		}
		else if (tag === 'text' && /text-shadow/.test(style) && (m = /fill:\s*(#[0-9a-f]{6})/i.exec(style))) {
			c = paletteFor(m[1])[1];
			el.setAttribute('style', 'fill:' + c + ';font-size:12px;font-weight:600;' +
				'font-family:"Montserrat Variable",Montserrat,sans-serif;' +
				'paint-order:stroke;stroke:#fff;stroke-width:3px;stroke-linejoin:round');
		}
		else if (tag === 'span' && (m = /^color:\s*(#[0-9a-f]{6})/i.exec(style)) && /^⬤/.test(el.textContent)) {
			c = paletteFor(m[1])[0];
			el.setAttribute('style', 'color:' + c);
		}
		else {
			return;
		}

		el.setAttribute('data-hx21', '1');
	}

	/* ---- tarama ------------------------------------------------------- */

	function scan(root) {
		if (root.nodeType !== 1)
			return;

		if (root.tagName === 'IMG')
			fixImg(root);
		else if (root.getElementsByTagName)
			Array.prototype.forEach.call(root.getElementsByTagName('img'), fixImg);

		if (isChannelPage()) {
			var sel = 'polyline[style], text[style], span[style]';

			if (root.matches && root.matches(sel))
				recolor(root);

			if (root.querySelectorAll)
				Array.prototype.forEach.call(root.querySelectorAll(sel), recolor);
		}
	}

	new MutationObserver(function (records) {
		for (var i = 0; i < records.length; i++) {
			var r = records[i];

			if (r.type === 'attributes')
				fixImg(r.target);
			else
				for (var j = 0; j < r.addedNodes.length; j++)
					scan(r.addedNodes[j]);
		}
	}).observe(document.documentElement, {
		childList: true,
		subtree: true,
		attributes: true,
		attributeFilter: [ 'src' ]
	});

	document.addEventListener('DOMContentLoaded', function () { scan(document.documentElement); });
})();
