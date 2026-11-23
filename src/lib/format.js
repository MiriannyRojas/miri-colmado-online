export function formatPrice(value) {
	return new Intl.NumberFormat('es-DO', { style: 'currency', currency: 'DOP' }).format(
		Number(value) || 0
	);
}

export function formatDate(value) {
	if (!value) return '—';
	return new Intl.DateTimeFormat('es-DO', { dateStyle: 'medium' }).format(new Date(value));
}

export const ORDER_STATUS = {
	pending: 'Pendiente',
	confirmed: 'Confirmado',
	preparing: 'Preparando',
	completed: 'Completado',
	cancelled: 'Cancelado'
};

export const TASK_STATUS = {
	pending: 'Pendiente',
	in_progress: 'En progreso',
	done: 'Hecha'
};
