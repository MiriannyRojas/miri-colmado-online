<script>
	import { auth, refreshProfile } from '$lib/auth.svelte.js';
	import { supabase } from '$lib/supabase.js';

	let fullName = $state(auth.profile?.full_name ?? '');
	let phone = $state(auth.profile?.phone ?? '');
	let saving = $state(false);
	let message = $state('');
	let isError = $state(false);

	async function save(event) {
		event.preventDefault();
		saving = true;
		message = '';
		isError = false;

		const { error } = await supabase
			.from('profiles')
			.update({ full_name: fullName.trim(), phone: phone.trim() || null })
			.eq('id', auth.user.id);

		if (error) {
			isError = true;
			message = error.message;
		} else {
			await refreshProfile();
			message = 'Perfil actualizado.';
		}
		saving = false;
	}
</script>

<div class="page-head">
	<div>
		<h1>Mi perfil</h1>
		<p>{auth.user?.email}</p>
	</div>
</div>

<form class="panel" onsubmit={save}>
	<div class="form-grid">
		<div class="field">
			<label for="pf-name">Nombre completo</label>
			<input id="pf-name" bind:value={fullName} required minlength="2" />
		</div>
		<div class="field">
			<label for="pf-phone">Teléfono</label>
			<input id="pf-phone" type="tel" bind:value={phone} autocomplete="tel" />
		</div>
	</div>
	<p style="margin-top: 16px">
		<button class="btn primary" disabled={saving}>{saving ? 'Guardando...' : 'Guardar cambios'}</button>
	</p>
	{#if message}<p class="notice" class:error={isError}>{message}</p>{/if}
</form>
