'use strict';
'require baseclass';
'require ui';

/*
 * luci-theme-bootstrap-hx21 menu
 * Based on menu-bootstrap.js (Apache-2.0, The LuCI Team) — adds Lucide icons.
 * Icons: Lucide (ISC), served from <media>/icons/<name>.svg and drawn with a
 * CSS mask so they always take the surrounding text colour.
 */

/* First-level sections (admin/<name>) */
const SECTION_ICONS = {
	status: 'activity',
	system: 'settings',
	network: 'network',
	services: 'layers',
	vpn: 'shield',
	nas: 'hard-drive',
	control: 'sliders-horizontal',
	statistics: 'chart-bar',
	docker: 'container',
	modem: 'radio',
	logout: 'log-out'
};

/* Second-level pages, keyed by node name; "<section>/<name>" wins when present */
const PAGE_ICONS = {
	/* Status */
	overview: 'layout-dashboard',
	routes: 'route',
	'status/routes': 'route',
	nftables: 'brick-wall-fire',
	iptables: 'brick-wall-fire',
	syslog: 'scroll-text',
	logs: 'scroll-text',
	dmesg: 'square-terminal',
	processes: 'cpu',
	realtime: 'trending-up',
	channel_analysis: 'radio',
	wireguard: 'shield',
	nlbw: 'gauge',
	'status/firewall': 'brick-wall-fire',

	/* System */
	system: 'settings',
	admin: 'key-round',
	opkg: 'package',
	package: 'package',
	'package-manager': 'package',
	startup: 'power',
	crontab: 'calendar-clock',
	mounts: 'hard-drive',
	fstab: 'hard-drive',
	leds: 'lightbulb',
	flash: 'hard-drive-download',
	attendedsysupgrade: 'hard-drive-upload',
	reboot: 'rotate-cw',
	commands: 'terminal',
	ttyd: 'square-terminal',
	terminal: 'square-terminal',
	filemanager: 'folder-open',
	diskman: 'database',
	acl: 'users',
	repokeys: 'key-round',
	uhttpd: 'globe',

	/* Network */
	network: 'ethernet-port',
	'network/network': 'ethernet-port',
	wireless: 'wifi',
	dhcp: 'server',
	dns: 'globe',
	hosts: 'list-tree',
	'network/routes': 'route',
	diagnostics: 'stethoscope',
	firewall: 'brick-wall-fire',
	switch: 'split',
	sqm: 'gauge',
	mwan3: 'waypoints',
	ddns: 'cloud',
	upnp: 'plug-zap',
	wol: 'power',

	/* Services / misc */
	adblock: 'shield-check',
	'https-dns-proxy': 'shield-check',
	banip: 'shield-check',
	samba4: 'folder-open',
	ksmbd: 'folder-open',
	openvpn: 'shield',
	zerotier: 'waypoints',
	tailscale: 'waypoints',
	statistics: 'chart-line',
	ocserv: 'shield'
};

const DEFAULT_SECTION_ICON = 'layout-grid';
const DEFAULT_PAGE_ICON = 'circle-small';

function iconUrl(name) {
	return '%s/icons/%s.svg'.format(L.env.media, name);
}

function icon(name, extraClass) {
	return E('span', {
		'class': 'lc' + (extraClass ? ' ' + extraClass : ''),
		'aria-hidden': 'true',
		'style': '--lc:url("%s")'.format(iconUrl(name))
	});
}

function sectionIcon(node) {
	return SECTION_ICONS[node.name] || DEFAULT_SECTION_ICON;
}

function pageIcon(section, node) {
	return PAGE_ICONS[section + '/' + node.name] || PAGE_ICONS[node.name] || DEFAULT_PAGE_ICON;
}

return baseclass.extend({
	__init__() {
		ui.menu.load().then((tree) => this.render(tree));
	},

	render(tree) {
		let node = tree;
		let url = '';

		this.renderModeMenu(tree);

		if (L.env.dispatchpath.length >= 3) {
			for (var i = 0; i < 3 && node; i++) {
				node = node.children[L.env.dispatchpath[i]];
				url = url + (url ? '/' : '') + L.env.dispatchpath[i];
			}

			if (node)
				this.renderTabMenu(node, url);
		}
	},

	renderTabMenu(tree, url, level) {
		const container = document.querySelector('#tabmenu');
		const ul = E('ul', { 'class': 'tabs' });
		const children = ui.menu.getChildren(tree);
		let activeNode = null;

		children.forEach(child => {
			const isActive = (L.env.dispatchpath[3 + (level || 0)] == child.name);
			const activeClass = isActive ? ' active' : '';
			const className = 'tabmenu-item-%s %s'.format(child.name, activeClass);

			ul.appendChild(E('li', { 'class': className }, [
				E('a', { 'href': L.url(url, child.name) }, [ _(child.title) ] )]));

			if (isActive)
				activeNode = child;
		});

		if (ul.children.length == 0)
			return E([]);

		container.appendChild(ul);
		container.style.display = '';

		if (activeNode)
			this.renderTabMenu(activeNode, url + '/' + activeNode.name, (level || 0) + 1);

		return ul;
	},

	renderMainMenu(tree, url, level, section) {
		const ul = level ? E('ul', { 'class': 'dropdown-menu' }) : document.querySelector('#topmenu');
		const children = ui.menu.getChildren(tree);

		if (children.length == 0 || level > 1)
			return E([]);

		children.forEach(child => {
			const submenu = this.renderMainMenu(child, url + '/' + child.name, (level || 0) + 1, child.name);
			const hasSub = !level && submenu.firstElementChild;
			const linkurl = hasSub ? '#' : L.url(url, child.name);

			const isActive = level
				? (L.env.dispatchpath[1] == section && L.env.dispatchpath[2] == child.name)
				: (L.env.dispatchpath[1] == child.name);

			const content = [
				icon(level ? pageIcon(section, child) : sectionIcon(child)),
				E('span', { 'class': 'lc-label' }, [ _(child.title) ])
			];

			if (hasSub)
				content.push(icon('chevron-down', 'lc-caret'));

			const li = E('li', {
				'class': [ hasSub ? 'dropdown' : '', isActive ? 'active' : '' ].join(' ').trim(),
				'data-name': child.name
			}, [
				E('a', { 'class': hasSub ? 'menu' : '', 'href': linkurl }, content),
				submenu
			]);

			ul.appendChild(li);
		});

		ul.style.display = '';

		return ul;
	},

	renderModeMenu(tree) {
		const ul = document.querySelector('#modemenu');
		const children = ui.menu.getChildren(tree);

		children.forEach((child, index) => {
			const isActive = L.env.requestpath.length
				? child.name === L.env.requestpath[0]
				: index === 0;

			ul.appendChild(E('li', { 'class': isActive ? 'active' : '' }, [
				E('a', { 'href': L.url(child.name) }, [ _(child.title) ])
			]));

			if (isActive)
				this.renderMainMenu(child, child.name);
		});

		if (ul.children.length > 1)
			ul.style.display = '';
	}
});
