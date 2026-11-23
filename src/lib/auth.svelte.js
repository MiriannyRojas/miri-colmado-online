import { supabase } from './supabase.js';

/** Estado de sesión compartido por /intranet y /extranet. */
export const auth = $state({
	ready: false,
	user: null,
	profile: null
});

let started = false;

async function fetchProfile(userId) {
	const { data, error } = await supabase
		.from('profiles')
		.select('id, full_name, email, phone, role')
		.eq('id', userId)
		.maybeSingle();
	if (error) console.warn('No se pudo cargar el perfil:', error.message);
	return data ?? null;
}

export function initAuth() {
	if (started) return;
	started = true;

	supabase.auth.onAuthStateChange((_event, session) => {
		// No hacer consultas dentro del callback: se difiere para evitar bloqueos de supabase-js.
		setTimeout(async () => {
			auth.user = session?.user ?? null;
			auth.profile = session?.user ? await fetchProfile(session.user.id) : null;
			auth.ready = true;
		}, 0);
	});
}

export async function refreshProfile() {
	if (auth.user) auth.profile = await fetchProfile(auth.user.id);
}

export function isStaff() {
	return auth.profile?.role === 'staff' || auth.profile?.role === 'admin';
}

export async function signOut() {
	await supabase.auth.signOut();
}
