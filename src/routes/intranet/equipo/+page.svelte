<script>
	import { onMount } from 'svelte';
	import { auth } from '$lib/auth.svelte.js';
	import { supabase } from '$lib/supabase.js';
	import { formatDate } from '$lib/format.js';

	let people = $state([]);
	let loading = $state(true);
	let error = $state('');
	let message = $state('');
	let isError = $state(false);
	let email = $state('');
	let role = $state('staff');
	let busy = $state(false);

	let isAdmin = $derived(auth.profile?.role === 'admin');
	let team = $derived(people.filter((p) => p.role === 'staff' || p.role === 'admin'));
	let suppliers = $derived(people.filter((p) => p.role === 'supplier'));

	const ROLE_LABEL = { admin: 'Administrador', staff: 'Empleado', supplier: 'Proveedor' };

	function notify(text, err = false) {
		message = text;
		isError = err;
	}

	async function load() {
		const { data, error: err } = await supabase
			.from('profiles')
			.select('id, full_name, email, phone, role, created_at')
			.in('role', ['staff', 'admin', 'supplier'])
			.order('full_name');
		if (err) error = err.message;
		else people = data ?? [];
		loading = false;
	}

	async function setRole(targetEmail, newRole) {
		busy = true;
		const { error: err } = await supabase.rpc('set_user_role', {
			p_email: targetEmail,
			p_role: newRole
		});
		busy = false;
		if (err) {
			notify(err.message, true);
			return false;
		}
		notify(
			newRole === 'customer'
				? `${targetEmail} volvió a ser cliente.`
				: `${targetEmail} ahora es ${newRole === 'staff' ? 'empleado' : 'proveedor'}.`
		);
		await load();
		return true;
	}

	async function addPerson(event) {
		event.preventDefault();
		if (await setRole(email.trim(), role)) email = '';
	}

	async function removePerson(person) {
		if (!confirm(`¿Quitar el rol de ${ROLE_LABEL[person.role].toLowerCase()} a ${person.full_name || person.email}? Pasará a ser cliente.`)) return;
		await setRole(person.email, 'customer');
	}
</script>

<div class="page-head">
	<div>
		<h1>Equipo y proveedores</h1>
		<p>Quién tiene acceso a la intranet y quiénes son proveedores.</p>
	</div>
</div>

{#if message}<p class="notice" class:error={isError} role="status">{message}</p>{/if}

{#if isAdmin}
	<form class="panel" onsubmit={addPerson}>
		<h2>Asignar rol</h2>
		<p>
			La persona primero debe crear su cuenta en la tienda (queda como cliente). Escribe el correo con
			el que se registró. Los <strong>empleados</strong> acceden a la intranet; los
			<strong>proveedores</strong> solo a la extranet y no ven la intranet.
		</p>
		<div class="form-grid">
			<div class="field">
				<label for="emp-email">Correo</label>
				<input id="emp-email" type="email" bind:value={email} required placeholder="persona@ejemplo.com" />
			</div>
			<div class="field">
				<label for="emp-role">Rol</label>
				<select id="emp-role" bind:value={role}>
					<option value="staff">Empleado (con intranet)</option>
					<option value="supplier">Proveedor (sin intranet)</option>
				</select>
			</div>
			<div><button class="btn primary" disabled={busy}>{busy ? 'Guardando...' : 'Asignar rol'}</button></div>
		</div>
	</form>
{/if}

{#snippet table(list, title, emptyText)}
	<div class="panel">
		<h2>{title} ({list.length})</h2>
		{#if loading}
			<p class="loading">Cargando...</p>
		{:else if list.length === 0}
			<p class="empty">{emptyText}</p>
		{:else}
			<div class="table-wrap">
				<table>
					<thead>
						<tr><th>Nombre</th><th>Correo</th><th>Teléfono</th><th>Rol</th><th>Desde</th>{#if isAdmin}<th></th>{/if}</tr>
					</thead>
					<tbody>
						{#each list as person (person.id)}
							<tr>
								<td><strong>{person.full_name || '—'}</strong></td>
								<td>{person.email}</td>
								<td>{person.phone || '—'}</td>
								<td><span class="badge">{ROLE_LABEL[person.role]}</span></td>
								<td>{formatDate(person.created_at)}</td>
								{#if isAdmin}
									<td>
										{#if person.role !== 'admin'}
											<button class="btn danger" disabled={busy} onclick={() => removePerson(person)}>Quitar rol</button>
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
{/snippet}

{#if error}
	<p class="notice error">{error}</p>
{:else}
	{@render table(team, 'Equipo', 'No hay personal registrado.')}
	{@render table(suppliers, 'Proveedores', 'Todavía no hay proveedores.')}
{/if}

<svelte:head>
	<title>Equipo | Intranet Miri</title>
</svelte:head>

