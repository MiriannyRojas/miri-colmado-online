<script>
	import { onMount } from 'svelte';
	import { auth } from '$lib/auth.svelte.js';
	import { supabase } from '$lib/supabase.js';
	import { formatPrice, formatDate, ORDER_STATUS } from '$lib/format.js';

	let orders = $state([]);
	let loading = $state(true);
	let error = $state('');

	let open = $derived(orders.filter((o) => ['pending', 'confirmed', 'preparing'].includes(o.status)).length);

	onMount(async () => {
		const { data, error: err } = await supabase
			.from('orders')
			.select('id, status, total, created_at')
			.order('created_at', { ascending: false })
			.limit(5);
		if (err) error = err.message;
		else orders = data ?? [];
		loading = false;
	});
</script>

<div class="page-head">
	<div>
		<h1>Hola, {auth.profile?.full_name || 'cliente'} 👋</h1>
		<p>Bienvenido a tu espacio de cliente en Miri.</p>
	</div>
	<a class="btn primary" href="/#productos">Ir a la tienda</a>
</div>

<div class="cards">
	<div class="stat"><span>Pedidos en curso</span><strong>{loading ? '…' : open}</strong></div>
	<div class="stat"><span>Pedidos recientes</span><strong>{loading ? '…' : orders.length}</strong></div>
</div>

<div class="panel">
	<h2>Últimos pedidos</h2>
	{#if error}
		<p class="notice error">{error}</p>
	{:else if loading}
		<p class="loading">Cargando...</p>
	{:else if orders.length === 0}
		<p class="empty">Todavía no tienes pedidos.</p>
	{:else}
		<div class="table-wrap">
			<table>
				<thead><tr><th>Pedido</th><th>Fecha</th><th>Estado</th><th>Total</th></tr></thead>
				<tbody>
					{#each orders as order (order.id)}
						<tr>
							<td>#{order.id}</td>
							<td>{formatDate(order.created_at)}</td>
							<td><span class="badge">{ORDER_STATUS[order.status] ?? order.status}</span></td>
							<td>{formatPrice(order.total)}</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
		<p><a href="/extranet/pedidos">Ver todos →</a></p>
	{/if}
</div>
