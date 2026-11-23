<script>
	import { onMount } from 'svelte';
	import { auth } from '$lib/auth.svelte.js';
	import { supabase } from '$lib/supabase.js';

	let stats = $state({ products: 0, soldOut: 0, low: 0, tasks: 0 });
	let loading = $state(true);
	let error = $state('');

	const count = (query) => query.then(({ count, error: err }) => {
		if (err) throw err;
		return count ?? 0;
	});

	onMount(async () => {
		try {
			const [products, soldOut, low, tasks] = await Promise.all([
				count(supabase.from('products').select('*', { count: 'exact', head: true })),
				count(supabase.from('products').select('*', { count: 'exact', head: true }).eq('stock', 0)),
				count(supabase.from('products').select('*', { count: 'exact', head: true }).gt('stock', 0).lte('stock', 5)),
				count(supabase.from('tasks').select('*', { count: 'exact', head: true }).neq('status', 'done'))
			]);
			stats = { products, soldOut, low, tasks };
		} catch (err) {
			error = err.message;
		}
		loading = false;
	});
</script>

<div class="page-head">
	<div>
		<h1>Resumen</h1>
		<p>Hola, {auth.profile?.full_name || auth.user?.email}. Esto es lo que necesita atención hoy.</p>
	</div>
</div>

{#if error}
	<p class="notice error">{error}</p>
{/if}

<div class="cards">
	<div class="stat"><span>Productos</span><strong>{loading ? '…' : stats.products}</strong></div>
	<div class="stat"><span>Agotados</span><strong>{loading ? '…' : stats.soldOut}</strong></div>
	<div class="stat"><span>Stock bajo (≤ 5)</span><strong>{loading ? '…' : stats.low}</strong></div>
	<div class="stat"><span>Tareas abiertas</span><strong>{loading ? '…' : stats.tasks}</strong></div>
</div>

<div class="panel">
	<h2>Accesos rápidos</h2>
	<p>
		<a class="btn primary" href="/intranet/inventario">Actualizar inventario</a>
		<a class="btn" href="/intranet/tareas">Ver tareas</a>
	</p>
</div>
