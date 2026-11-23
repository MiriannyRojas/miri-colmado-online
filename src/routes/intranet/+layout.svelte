<script>
	import { onMount } from 'svelte';
	import '$lib/portal.css';
	import { auth, initAuth, isStaff, signOut } from '$lib/auth.svelte.js';
	import LoginCard from '$lib/components/LoginCard.svelte';
	import PortalShell from '$lib/components/PortalShell.svelte';

	let { children } = $props();

	const links = [
		{ href: '/intranet', label: 'Resumen' },
		{ href: '/intranet/inventario', label: 'Inventario' },
		{ href: '/intranet/tareas', label: 'Tareas' },
		{ href: '/intranet/equipo', label: 'Equipo' }
	];

	onMount(initAuth);
</script>

<svelte:head>
	<title>Intranet | Miri</title>
	<meta name="robots" content="noindex" />
</svelte:head>

{#if !auth.ready}
	<p class="loading">Cargando...</p>
{:else if !auth.user}
	<LoginCard title="Intranet del personal" subtitle="Acceso solo para empleados de Miri." />
{:else if !isStaff()}
	<div class="denied">
		<h1>Sin acceso</h1>
		<p>
			La cuenta <strong>{auth.user.email}</strong> no tiene permisos de personal. Pide a un
			administrador que te asigne el rol.
		</p>
		<p>
			<a class="btn" href="/extranet">Ir a la extranet</a>
			<button class="btn" onclick={signOut}>Cerrar sesión</button>
		</p>
	</div>
{:else}
	<PortalShell name="Intranet" accent="#1f4d7a" links={links}>
		{@render children()}
	</PortalShell>
{/if}

<style>
	.denied { width: min(460px, 92vw); margin: 12vh auto; padding: 30px; text-align: center; background: white; border: 1px solid #e9eee7; border-radius: 20px; }
	.denied h1 { margin: 0 0 10px; color: #1b3527; }
	.denied p { color: #64746a; line-height: 1.6; }
</style>
