<script>
	import { onMount } from 'svelte';
	import { supabase } from '$lib/supabase.js';
	import { formatDate } from '$lib/format.js';

	let team = $state([]);
	let loading = $state(true);
	let error = $state('');

	onMount(async () => {
		const { data, error: err } = await supabase
			.from('profiles')
			.select('id, full_name, email, phone, role, created_at')
			.in('role', ['staff', 'admin'])
			.order('full_name');
		if (err) error = err.message;
		else team = data ?? [];
		loading = false;
	});
</script>

<div class="page-head">
	<div>
		<h1>Equipo</h1>
		<p>Directorio del personal de Miri.</p>
	</div>
</div>

<div class="panel">
	{#if error}
		<p class="notice error">{error}</p>
	{:else if loading}
		<p class="loading">Cargando...</p>
	{:else if team.length === 0}
		<p class="empty">No hay personal registrado.</p>
	{:else}
		<div class="table-wrap">
			<table>
				<thead><tr><th>Nombre</th><th>Correo</th><th>Teléfono</th><th>Rol</th><th>Desde</th></tr></thead>
				<tbody>
					{#each team as person (person.id)}
						<tr>
							<td><strong>{person.full_name || '—'}</strong></td>
							<td>{person.email}</td>
							<td>{person.phone || '—'}</td>
							<td><span class="badge">{person.role === 'admin' ? 'Administrador' : 'Personal'}</span></td>
							<td>{formatDate(person.created_at)}</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{/if}
</div>
<p class="notice">
	Los roles se asignan desde Supabase (tabla <code>profiles</code>, columna <code>role</code>); no se pueden cambiar desde la web por seguridad.
</p>
