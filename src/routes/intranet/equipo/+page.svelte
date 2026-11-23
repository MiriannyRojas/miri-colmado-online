<script>
	import { onMount } from 'svelte';
	import { auth } from '$lib/auth.svelte.js';
	import { supabase } from '$lib/supabase.js';
	import { formatDate } from '$lib/format.js';

	let team = $state([]);
	let loading = $state(true);
	let error = $state('');
	let message = $state('');
	let isError = $state(false);
	let email = $state('');
	let busy = $state(false);

	let isAdmin = $derived(auth.profile?.role === 'admin');

	function notify(text, err = false) {
		message = text;
		isError = err;
	}

	async function load() {
		const { data, error: err } = await supabase
			.from('profiles')
			.select('id, full_name, email, phone, role, created_at')
			.in('role', ['staff', 'admin'])
			.order('full_name');
		if (err) error = err.message;
		else team = data ?? [];
		loading = false;
	}

	async function setStaff(targetEmail, makeStaff) {
		busy = true;
		const { error: err } = await supabase.rpc('set_staff_role', {
			p_email: targetEmail,
			p_staff: makeStaff
		});
		busy = false;
		if (err) return notify(err.message, true);
		notify(makeStaff ? `${targetEmail} ahora es empleado.` : `${targetEmail} ya no tiene acceso a la intranet.`);
		await load();
	}

	async function addEmployee(event) {
		event.preventDefault();
		await setStaff(email.trim(), true);
		if (!isError) email = '';
	}

	async function removeEmployee(person) {
		if (!confirm(`¿Quitar el acceso a la intranet a ${person.full_name || person.email}?`)) return;
		await setStaff(person.email, false);
	}

	onMount(load);
</script>

<div class="page-head">
	<div>
		<h1>Equipo</h1>
		<p>Directorio del personal de Miri.</p>
	</div>
</div>

{#if message}<p class="notice" class:error={isError} role="status">{message}</p>{/if}

{#if isAdmin}
	<form class="panel" onsubmit={addEmployee}>
		<h2>Agregar empleado</h2>
		<p>
			La persona primero debe crear su cuenta en la tienda (queda como cliente). Escribe aquí el
			correo con el que se registró para darle acceso a la intranet.
		</p>
		<div class="form-grid">
			<div class="field">
				<label for="emp-email">Correo del empleado</label>
				<input id="emp-email" type="email" bind:value={email} required placeholder="empleado@ejemplo.com" />
			</div>
			<div><button class="btn primary" disabled={busy}>{busy ? 'Guardando...' : 'Dar acceso'}</button></div>
		</div>
	</form>
{/if}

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
				<thead>
					<tr><th>Nombre</th><th>Correo</th><th>Teléfono</th><th>Rol</th><th>Desde</th>{#if isAdmin}<th></th>{/if}</tr>
				</thead>
				<tbody>
					{#each team as person (person.id)}
						<tr>
							<td><strong>{person.full_name || '—'}</strong></td>
							<td>{person.email}</td>
							<td>{person.phone || '—'}</td>
							<td><span class="badge">{person.role === 'admin' ? 'Administrador' : 'Empleado'}</span></td>
							<td>{formatDate(person.created_at)}</td>
							{#if isAdmin}
								<td>
									{#if person.role === 'staff'}
										<button class="btn danger" disabled={busy} onclick={() => removeEmployee(person)}>Quitar acceso</button>
									{/if}
								</td>
							{/if}
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{/if}
</div>
