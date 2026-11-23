<script>
	import { onMount } from 'svelte';
	import { supabase } from '$lib/supabase.js';
	import { formatPrice } from '$lib/format.js';

	let products = $state([]);
	let categories = $state([]);
	let loading = $state(true);
	let message = $state('');
	let isError = $state(false);
	let search = $state('');
	let savingId = $state(null);

	// Formulario de producto nuevo
	let draft = $state({ name: '', category_id: '', price: '', stock: 0, description: '', image_url: '' });
	let newCategory = $state('');

	let visible = $derived(
		products.filter((p) => p.name.toLowerCase().includes(search.toLowerCase().trim()))
	);

	function notify(text, error = false) {
		message = text;
		isError = error;
	}

	async function load() {
		loading = true;
		const [p, c] = await Promise.all([
			supabase.from('products').select('*').order('name'),
			supabase.from('categories').select('*').order('name')
		]);
		if (p.error || c.error) notify((p.error || c.error).message, true);
		products = p.data ?? [];
		categories = c.data ?? [];
		loading = false;
	}

	async function saveProduct(product) {
		savingId = product.id;
		const { error } = await supabase
			.from('products')
			.update({
				price: Number(product.price),
				stock: Math.max(0, Math.floor(Number(product.stock))),
				is_available: product.is_available
			})
			.eq('id', product.id);
		savingId = null;
		if (error) notify(`No se pudo guardar "${product.name}": ${error.message}`, true);
		else notify(`"${product.name}" actualizado.`);
	}

	async function addProduct(event) {
		event.preventDefault();
		const { error } = await supabase.from('products').insert({
			name: draft.name.trim(),
			category_id: draft.category_id ? Number(draft.category_id) : null,
			price: Number(draft.price),
			stock: Math.max(0, Math.floor(Number(draft.stock))),
			description: draft.description.trim() || null,
			image_url: draft.image_url.trim() || null
		});
		if (error) return notify(error.message, true);
		draft = { name: '', category_id: '', price: '', stock: 0, description: '', image_url: '' };
		notify('Producto agregado.');
		load();
	}

	async function addCategory(event) {
		event.preventDefault();
		const { error } = await supabase.from('categories').insert({ name: newCategory.trim() });
		if (error) return notify(error.message, true);
		newCategory = '';
		notify('Categoría agregada.');
		load();
	}

	onMount(load);
</script>

<div class="page-head">
	<div>
		<h1>Inventario</h1>
		<p>Precios, existencias y disponibilidad de los productos de la tienda.</p>
	</div>
	<input type="search" placeholder="Buscar producto..." bind:value={search} aria-label="Buscar producto" />
</div>

{#if message}<p class="notice" class:error={isError} role="status">{message}</p>{/if}

<div class="panel">
	<h2>Productos ({visible.length})</h2>
	{#if loading}
		<p class="loading">Cargando...</p>
	{:else if visible.length === 0}
		<p class="empty">No hay productos.</p>
	{:else}
		<div class="table-wrap">
			<table>
				<thead>
					<tr><th>Producto</th><th>Precio (RD$)</th><th>Stock</th><th>Visible</th><th></th></tr>
				</thead>
				<tbody>
					{#each visible as product (product.id)}
						<tr>
							<td>
								<strong>{product.name}</strong><br />
								<small>{categories.find((c) => c.id === product.category_id)?.name ?? 'Sin categoría'} · {formatPrice(product.price)}</small>
							</td>
							<td><input type="number" min="0" step="0.01" bind:value={product.price} aria-label="Precio de {product.name}" /></td>
							<td>
								<input type="number" min="0" step="1" bind:value={product.stock} aria-label="Stock de {product.name}" />
								{#if Number(product.stock) === 0}<span class="badge bad">Agotado</span>
								{:else if Number(product.stock) <= 5}<span class="badge warn">Bajo</span>{/if}
							</td>
							<td><input type="checkbox" bind:checked={product.is_available} aria-label="Visible en la tienda: {product.name}" /></td>
							<td>
								<button class="btn primary" disabled={savingId === product.id} onclick={() => saveProduct(product)}>
									{savingId === product.id ? '...' : 'Guardar'}
								</button>
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{/if}
</div>

<form class="panel" onsubmit={addProduct}>
	<h2>Agregar producto</h2>
	<div class="form-grid">
		<div class="field"><label for="p-name">Nombre</label><input id="p-name" bind:value={draft.name} required minlength="2" /></div>
		<div class="field">
			<label for="p-cat">Categoría</label>
			<select id="p-cat" bind:value={draft.category_id}>
				<option value="">Sin categoría</option>
				{#each categories as c (c.id)}<option value={c.id}>{c.name}</option>{/each}
			</select>
		</div>
		<div class="field"><label for="p-price">Precio (RD$)</label><input id="p-price" type="number" min="0" step="0.01" bind:value={draft.price} required /></div>
		<div class="field"><label for="p-stock">Stock inicial</label><input id="p-stock" type="number" min="0" step="1" bind:value={draft.stock} required /></div>
		<div class="field wide"><label for="p-desc">Descripción</label><input id="p-desc" bind:value={draft.description} /></div>
		<div class="field wide"><label for="p-img">URL de imagen</label><input id="p-img" type="url" bind:value={draft.image_url} placeholder="https://..." /></div>
	</div>
	<p><button class="btn primary">Agregar producto</button></p>
</form>

<form class="panel" onsubmit={addCategory}>
	<h2>Nueva categoría</h2>
	<div class="form-grid">
		<div class="field"><label for="c-name">Nombre</label><input id="c-name" bind:value={newCategory} required minlength="2" /></div>
		<div><button class="btn primary">Agregar categoría</button></div>
	</div>
</form>
