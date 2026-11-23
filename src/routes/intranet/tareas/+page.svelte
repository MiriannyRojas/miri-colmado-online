<script>
	import { onMount } from 'svelte';
	import { supabase } from '$lib/supabase.js';
	import { formatDate, TASK_STATUS } from '$lib/format.js';

	let tasks = $state([]);
	let team = $state([]);
	let loading = $state(true);
	let message = $state('');
	let isError = $state(false);
	let draft = $state({ title: '', description: '', assigned_to: '', due_date: '' });

	const columns = ['pending', 'in_progress', 'done'];
	const nextStatus = { pending: 'in_progress', in_progress: 'done' };

	let byStatus = $derived(
		Object.fromEntries(columns.map((s) => [s, tasks.filter((t) => t.status === s)]))
	);

	function notify(text, error = false) {
		message = text;
		isError = error;
	}

	function whoIs(id) {
		const person = team.find((m) => m.id === id);
		return person ? person.full_name || person.email : 'Sin asignar';
	}

	async function load() {
		loading = true;
		const [t, m] = await Promise.all([
			supabase.from('tasks').select('*').order('due_date', { ascending: true, nullsFirst: false }),
			supabase.from('profiles').select('id, full_name, email').in('role', ['staff', 'admin']).order('full_name')
		]);
		if (t.error || m.error) notify((t.error || m.error).message, true);
		tasks = t.data ?? [];
		team = m.data ?? [];
		loading = false;
	}

	async function addTask(event) {
		event.preventDefault();
		const { error } = await supabase.from('tasks').insert({
			title: draft.title.trim(),
			description: draft.description.trim() || null,
			assigned_to: draft.assigned_to || null,
			due_date: draft.due_date || null
		});
		if (error) return notify(error.message, true);
		draft = { title: '', description: '', assigned_to: '', due_date: '' };
		notify('Tarea creada.');
		load();
	}

	async function setStatus(task, status) {
		const { error } = await supabase.from('tasks').update({ status }).eq('id', task.id);
		if (error) return notify(error.message, true);
		task.status = status;
	}

	async function removeTask(task) {
		if (!confirm(`¿Eliminar la tarea "${task.title}"?`)) return;
		const { error } = await supabase.from('tasks').delete().eq('id', task.id);
		if (error) return notify(error.message, true);
		tasks = tasks.filter((t) => t.id !== task.id);
	}

	onMount(load);
</script>

<div class="page-head">
	<div>
		<h1>Tareas</h1>
		<p>Reparto de trabajo del equipo.</p>
	</div>
</div>

{#if message}<p class="notice" class:error={isError} role="status">{message}</p>{/if}

<form class="panel" onsubmit={addTask}>
	<h2>Nueva tarea</h2>
	<div class="form-grid">
		<div class="field"><label for="t-title">Título</label><input id="t-title" bind:value={draft.title} required minlength="3" maxlength="150" /></div>
		<div class="field">
			<label for="t-who">Asignar a</label>
			<select id="t-who" bind:value={draft.assigned_to}>
				<option value="">Sin asignar</option>
				{#each team as m (m.id)}<option value={m.id}>{m.full_name || m.email}</option>{/each}
			</select>
		</div>
		<div class="field"><label for="t-due">Fecha límite</label><input id="t-due" type="date" bind:value={draft.due_date} /></div>
		<div class="field wide"><label for="t-desc">Detalle</label><input id="t-desc" bind:value={draft.description} maxlength="1000" /></div>
	</div>
	<p><button class="btn primary">Crear tarea</button></p>
</form>

{#if loading}
	<p class="loading">Cargando...</p>
{:else}
	<div class="board">
		{#each columns as status (status)}
			<section class="column">
				<h2>{TASK_STATUS[status]} <span class="badge">{byStatus[status].length}</span></h2>
				{#each byStatus[status] as task (task.id)}
					<article class="task">
						<strong>{task.title}</strong>
						{#if task.description}<p>{task.description}</p>{/if}
						<small>👤 {whoIs(task.assigned_to)}{#if task.due_date} · 📅 {formatDate(task.due_date)}{/if}</small>
						<div class="actions">
							{#if nextStatus[status]}
								<button class="btn primary" onclick={() => setStatus(task, nextStatus[status])}>
									→ {TASK_STATUS[nextStatus[status]]}
								</button>
							{/if}
							{#if status !== 'pending'}
								<button class="btn" onclick={() => setStatus(task, columns[columns.indexOf(status) - 1])}>←</button>
							{/if}
							<button class="btn danger" onclick={() => removeTask(task)}>Eliminar</button>
						</div>
					</article>
				{:else}
					<p class="empty">Sin tareas</p>
				{/each}
			</section>
		{/each}
	</div>
{/if}

<style>
	.board { display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 16px; align-items: start; }
	.column { padding: 14px; background: #f4f8f1; border-radius: 16px; }
	.column h2 { margin: 0 0 12px; font-size: 15px; display: flex; gap: 8px; align-items: center; }
	.task { display: grid; gap: 6px; padding: 14px; margin-bottom: 10px; background: white; border: 1px solid #e9eee7; border-radius: 12px; }
	.task p { margin: 0; color: #64746a; font-size: 13px; }
	.task small { color: #748176; }
	.actions { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 4px; }
</style>
