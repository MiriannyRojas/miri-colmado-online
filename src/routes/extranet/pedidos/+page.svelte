<script>
	import { onMount } from 'svelte';
	import { supabase } from '$lib/supabase.js';
	import { formatPrice, formatDate, ORDER_STATUS } from '$lib/format.js';

	let orders = $state([]);
	let loading = $state(true);
	let error = $state('');

	onMount(async () => {
		const { data, error: err } = await supabase
			.from('orders')
			.select('id, status, total, created_at, delivery_address, notes, order_items(id, product_name, quantity, unit_price, subtotal)')
			.order('created_at', { ascending: false });
		if (err) error = err.message;
		else orders = data ?? [];
		loading = false;
	});
</script>

<div class="page-head">
	<div>
		<h1>Mis pedidos</h1>
		<p>Historial y estado de tus pedidos.</p>
	</div>
</div>

{#if error}
	<p class="notice error">{error}</p>
{:else if loading}
	<p class="loading">Cargando...</p>
{:else if orders.length === 0}
	<div class="panel"><p class="empty">Todavía no tienes pedidos.</p></div>
{:else}
	{#each orders as order (order.id)}
		<div class="panel">
			<div class="page-head" style="margin-bottom: 10px">
				<div>
					<h2 style="margin: 0">Pedido #{order.id}</h2>
					<p>{formatDate(order.created_at)}</p>
				</div>
				<div>
					<span class="badge" class:bad={order.status === 'cancelled'}>
						{ORDER_STATUS[order.status] ?? order.status}
					</span>
					<strong style="margin-left: 10px">{formatPrice(order.total)}</strong>
				</div>
			</div>
			<div class="table-wrap">
				<table>
					<thead><tr><th>Producto</th><th>Cant.</th><th>Precio</th><th>Subtotal</th></tr></thead>
					<tbody>
						{#each order.order_items as item (item.id)}
							<tr>
								<td>{item.product_name}</td>
								<td>{item.quantity}</td>
								<td>{formatPrice(item.unit_price)}</td>
								<td>{formatPrice(item.subtotal)}</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
			{#if order.delivery_address}<p>📍 {order.delivery_address}</p>{/if}
			{#if order.notes}<p>📝 {order.notes}</p>{/if}
		</div>
	{/each}
{/if}
