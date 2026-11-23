<script>
	import { onMount } from 'svelte';
	import '$lib/portal.css';
	import { auth, initAuth } from '$lib/auth.svelte.js';
	import LoginCard from '$lib/components/LoginCard.svelte';
	import PortalShell from '$lib/components/PortalShell.svelte';

	let { children } = $props();

	const links = [
		{ href: '/extranet', label: 'Inicio' },
		{ href: '/extranet/pedidos', label: 'Mis pedidos' },
		{ href: '/extranet/perfil', label: 'Mi perfil' }
	];

	onMount(initAuth);
</script>

<svelte:head>
	<title>Extranet | Miri</title>
	<meta name="robots" content="noindex" />
</svelte:head>

{#if !auth.ready}
	<p class="loading">Cargando...</p>
{:else if !auth.user}
	<LoginCard
		title="Extranet de clientes"
		subtitle="Consulta tus pedidos y administra tu cuenta de Miri."
		allowRegister
	/>
{:else}
	<PortalShell name="Extranet" links={links}>
		{@render children()}
	</PortalShell>
{/if}
