<script>
	import { supabase } from '$lib/supabase.js';

	/** @type {{ title: string, subtitle?: string, allowRegister?: boolean }} */
	let { title, subtitle = '', allowRegister = false } = $props();

	let mode = $state('login');
	let email = $state('');
	let password = $state('');
	let fullName = $state('');
	let loading = $state(false);
	let message = $state('');
	let isError = $state(false);

	async function submit(event) {
		event.preventDefault();
		loading = true;
		message = '';
		isError = false;

		try {
			if (mode === 'forgot') {
				const { error } = await supabase.auth.resetPasswordForEmail(email, {
					redirectTo: `${window.location.origin}/restablecer`
				});
				if (error) throw error;
				message = 'Si ese correo tiene cuenta, te enviamos un enlace para crear una contraseña nueva.';
				return;
			}
			if (mode === 'register') {
				const { data, error } = await supabase.auth.signUp({
					email,
					password,
					options: { data: { full_name: fullName } }
				});
				if (error) throw error;
				if (!data.session) message = 'Revisa tu correo para confirmar tu registro.';
			} else {
				const { error } = await supabase.auth.signInWithPassword({ email, password });
				if (error) throw error;
			}
			password = '';
		} catch (err) {
			isError = true;
			message = err?.message || 'No fue posible completar la operación.';
		} finally {
			loading = false;
		}
	}
</script>

<section class="login-card">
	<div class="logo">M</div>
	<h1>{title}</h1>
	{#if subtitle}<p class="subtitle">{subtitle}</p>{/if}

	<form onsubmit={submit}>
		{#if mode === 'register'}
			<label for="lc-name">Nombre completo</label>
			<input id="lc-name" type="text" bind:value={fullName} required minlength="2" autocomplete="name" />
		{/if}

		<label for="lc-email">Correo electrónico</label>
		<input id="lc-email" type="email" bind:value={email} required autocomplete="email" />

		{#if mode !== 'forgot'}
			<label for="lc-password">Contraseña</label>
			<input
				id="lc-password"
				type="password"
				bind:value={password}
				required
				minlength="6"
				autocomplete={mode === 'login' ? 'current-password' : 'new-password'}
			/>
		{/if}

		<button class="btn primary" disabled={loading}>
			{loading
				? 'Procesando...'
				: mode === 'login'
					? 'Iniciar sesión'
					: mode === 'register'
						? 'Crear cuenta'
						: 'Enviar enlace'}
		</button>
	</form>

	{#if message}
		<p class="msg" class:error={isError} role="status">{message}</p>
	{/if}

	<p class="switch">
		{#if mode === 'forgot'}
			<button type="button" onclick={() => { mode = 'login'; message = ''; }}>← Volver a iniciar sesión</button>
		{:else if mode === 'login'}
			<button type="button" onclick={() => { mode = 'forgot'; message = ''; }}>¿Olvidaste tu contraseña?</button>
		{/if}
	</p>

	{#if allowRegister && mode !== 'forgot'}
		<p class="switch">
			{mode === 'login' ? '¿Todavía no tienes cuenta?' : '¿Ya tienes una cuenta?'}
			<button type="button" onclick={() => { mode = mode === 'login' ? 'register' : 'login'; message = ''; }}>
				{mode === 'login' ? 'Regístrate' : 'Inicia sesión'}
			</button>
		</p>
	{/if}

	<a class="back" href="/">← Volver a la tienda</a>
</section>

<style>
	.login-card {
		width: min(420px, 92vw);
		margin: 8vh auto;
		padding: 34px 30px;
		background: white;
		border: 1px solid #e9eee7;
		border-radius: 22px;
		box-shadow: 0 18px 50px #203e2812;
		text-align: center;
	}
	.logo {
		display: grid;
		place-items: center;
		width: 48px;
		height: 48px;
		margin: 0 auto 14px;
		border-radius: 15px;
		color: white;
		background: #176b45;
		font-size: 26px;
		font-weight: 850;
	}
	h1 { margin: 0; font-size: 24px; color: #1b3527; letter-spacing: -0.5px; }
	.subtitle { margin: 8px 0 0; color: #748176; font-size: 14px; line-height: 1.5; }
	form { display: grid; gap: 6px; margin-top: 22px; text-align: left; }
	label { font-size: 12px; font-weight: 700; color: #48594e; margin-top: 8px; }
	input {
		padding: 12px 13px;
		border: 1px solid #dbe5dc;
		border-radius: 11px;
		background: #fffdf8;
	}
	input:focus { outline: 2px solid #176b4533; border-color: #176b45; }
	.btn {
		margin-top: 16px;
		padding: 13px;
		border: 0;
		border-radius: 12px;
		font-weight: 750;
		cursor: pointer;
	}
	.btn.primary { color: white; background: #176b45; }
	.btn:disabled { opacity: 0.5; cursor: not-allowed; }
	.msg { margin: 14px 0 0; font-size: 13px; color: #176b45; }
	.msg.error { color: #b3261e; }
	.switch { margin: 16px 0 0; font-size: 13px; color: #64746a; }
	.switch button { border: 0; background: none; color: #176b45; font-weight: 750; cursor: pointer; }
	.back { display: inline-block; margin-top: 18px; font-size: 13px; color: #64746a; }
</style>
