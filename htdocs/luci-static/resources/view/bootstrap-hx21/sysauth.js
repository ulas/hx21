'use strict';
'require ui';
'require view';

/* Based on view/bootstrap/sysauth.js (Apache-2.0, The LuCI Team) — hx21 login card */

function icon(name) {
	return E('span', {
		'class': 'lc',
		'aria-hidden': 'true',
		'style': '--lc:url("%s/icons/%s.svg")'.format(L.env.media, name)
	});
}

return view.extend({
	render() {
		const form = document.querySelector('form');
		const btn = document.querySelector('button');
		const host = (document.title || '').split(' | ')[0];

		const dlg = ui.showModal(
			_('Authorization Required'),
			Array.from(document.querySelectorAll('section > *')),
			'login'
		);

		/* Brand block above the title: router icon + hostname */
		const title = dlg.querySelector('h4');
		if (title) {
			dlg.insertBefore(E('div', { 'class': 'hx21-login-brand' }, [
				E('div', { 'class': 'hx21-login-mark' }, [ icon('router') ]),
				E('div', { 'class': 'hx21-login-host' }, [ host ])
			]), title);
			title.insertBefore(icon('lock-keyhole'), title.firstChild);
		}

		btn.insertBefore(icon('log-in'), btn.firstChild);

		form.addEventListener('keypress', (ev) => {
			if (ev.key === 'Enter')
				btn.click();
		});

		btn.addEventListener('click', () => {
			dlg.querySelectorAll('*').forEach((node) => {
				node.style.display = 'none';
			});
			dlg.appendChild(E('div', {
				class: 'spinning'
			}, _('Logging in…')));

			form.submit();
		});

		document.querySelector('input[type="password"]').focus();

		return '';
	},

	addFooter() {},

});
