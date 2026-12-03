<script>
	import { onMount } from 'svelte';
	import { supabase } from '$lib/supabase.js';

	let state = $state('checking'); // checking | ready | invalid | done
	let password = $state('');
	let confirm = $state('');
	let saving = $state(false);
	let message = $state('');

	onMount(() => {
		// El enlace del correo trae una sesión de recuperación en la URL; supabase-js la detecta solo.
		const {
			data: { subscription }
		} = supabase.auth.onAuthStateChange((event) => {
			if (event === 'PASSWORD_RECOVERY') state = 'ready';
		});

		const timer = setTimeout(() => {
			if (state === 'checking') state = 'invalid';
		}, 4000);

		return () => {
			clearTimeout(timer);
			subscription.unsubscribe();
		};
	});

	async function save(event) {
		event.preventDefault();
		message = '';
		if (password !== confirm) {
			message = 'Las contraseñas no coinciden.';
			return;
		}
		saving = true;
		const { error } = await supabase.auth.updateUser({ password });
		saving = false;
		if (error) {
			message = error.message;
			return;
		}
		await supabase.auth.signOut();
		state = 'done';
	}
</script>

<svelte:head>
	<title>Nueva contraseña | Miri</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<section class="card">
	<div class="logo">M</div>
	<h1>Nueva contraseña</h1>

	{#if state === 'checking'}
		<p class="hint">Verificando el enlace...</p>
	{:else if state === 'invalid'}
		<p class="hint">Este enlace no es válido o ya venció. Pide uno nuevo desde "¿Olvidaste tu contraseña?".</p>
		<a class="btn" href="/extranet">Ir a iniciar sesión</a>
	{:else if state === 'done'}
		<p class="hint ok">Listo, tu contraseña fue cambiada. Ya puedes iniciar sesión.</p>
		<a class="btn" href="/extranet">Iniciar sesión</a>
	{:else}
		<form onsubmit={save}>
			<label for="np">Contraseña nueva</label>
			<input id="np" type="password" bind:value={password} required minlength="6" autocomplete="new-password" />
			<label for="np2">Repite la contraseña</label>
			<input id="np2" type="password" bind:value={confirm} required minlength="6" autocomplete="new-password" />
			<button class="btn primary" disabled={saving}>{saving ? 'Guardando...' : 'Guardar contraseña'}</button>
		</form>
		{#if message}<p class="hint err">{message}</p>{/if}
	{/if}
</section>

<style>
	:global(body) { background: #fffdf8; }
	.card { width: min(420px, 92vw); margin: 10vh auto; padding: 34px 30px; background: white; border: 1px solid #e9eee7; border-radius: 22px; box-shadow: 0 18px 50px #203e2812; text-align: center; color: #23352b; }
	.logo { display: grid; place-items: center; width: 48px; height: 48px; margin: 0 auto 14px; border-radius: 15px; color: white; background: #176b45; font-size: 26px; font-weight: 850; }
	h1 { margin: 0 0 18px; font-size: 24px; color: #1b3527; }
	form { display: grid; gap: 6px; text-align: left; }
	label { font-size: 12px; font-weight: 700; color: #48594e; margin-top: 8px; }
	input { padding: 12px 13px; border: 1px solid #dbe5dc; border-radius: 11px; background: #fffdf8; font: inherit; }
	.btn { display: inline-block; margin-top: 16px; padding: 13px 18px; border: 1px solid #dbe5dc; border-radius: 12px; background: white; color: #176b45; font-weight: 750; cursor: pointer; text-decoration: none; }
	.btn.primary { background: #176b45; border-color: #176b45; color: white; }
	.btn:disabled { opacity: 0.5; cursor: not-allowed; }
	.hint { color: #64746a; line-height: 1.6; }
	.hint.ok { color: #176b45; }
	.hint.err { color: #b3261e; }
</style>
