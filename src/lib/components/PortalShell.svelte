<script>
	import { page } from '$app/state';
	import { auth, signOut } from '$lib/auth.svelte.js';

	/** @type {{ name: string, accent?: string, links: {href: string, label: string}[], children: import('svelte').Snippet }} */
	let { name, accent = '#176b45', links, children } = $props();

	function isActive(href) {
		const path = page.url.pathname.replace(/\/$/, '');
		return href.split('/').length <= 2 ? path === href : path === href || path.startsWith(href + '/');
	}
</script>

<div class="shell" style:--accent={accent}>
	<aside>
		<a class="brand" href="/">
			<span class="mark">M</span>
			<span><strong>Miri</strong><small>{name}</small></span>
		</a>

		<nav aria-label={name}>
			{#each links as link (link.href)}
				<a href={link.href} class:active={isActive(link.href)}>{link.label}</a>
			{/each}
		</nav>

		<div class="user">
			<span title={auth.user?.email}>{auth.profile?.full_name || auth.user?.email}</span>
			<button onclick={signOut}>Cerrar sesión</button>
		</div>
	</aside>

	<section class="content">
		{@render children()}
	</section>
</div>

<style>
	.shell { display: grid; grid-template-columns: 240px 1fr; min-height: 100vh; background: #fffdf8; color: #23352b; }
	aside { display: flex; flex-direction: column; gap: 22px; padding: 22px 16px; background: #f4f8f1; border-right: 1px solid #e3ebe0; position: sticky; top: 0; height: 100vh; }
	.brand { display: flex; align-items: center; gap: 10px; }
	.mark { display: grid; place-items: center; width: 40px; height: 40px; border-radius: 13px; color: white; background: var(--accent); font-size: 22px; font-weight: 850; }
	.brand strong { display: block; font-size: 20px; letter-spacing: -0.6px; }
	.brand small { display: block; color: #7a887e; font-size: 11px; }
	nav { display: grid; gap: 4px; }
	nav a { padding: 10px 12px; border-radius: 10px; font-size: 14px; color: #48594e; }
	nav a:hover { background: #e8f0e4; }
	nav a.active { background: var(--accent); color: white; font-weight: 700; }
	.user { margin-top: auto; display: grid; gap: 8px; font-size: 12px; color: #64746a; }
	.user span { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
	.user button { padding: 9px; border: 1px solid #dbe5dc; border-radius: 10px; background: white; color: var(--accent); font-weight: 700; cursor: pointer; }
	.content { padding: 30px 4vw 60px; min-width: 0; }

	@media (max-width: 760px) {
		.shell { grid-template-columns: 1fr; }
		aside { position: static; height: auto; flex-direction: row; flex-wrap: wrap; align-items: center; gap: 12px; }
		nav { grid-auto-flow: column; overflow-x: auto; }
		.user { margin-top: 0; margin-left: auto; }
	}
</style>
