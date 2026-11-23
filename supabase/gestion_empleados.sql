-- Miri colmado: un administrador puede dar o quitar acceso de empleado (intranet).
-- Todo el que se registra desde la tienda queda como 'customer' (valor por defecto de profiles.role).
-- Solo un administrador puede convertir a un cliente en 'staff', y solo mediante esta función.

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'admin'
  );
$$;
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

create or replace function public.set_staff_role(p_email text, p_staff boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  target record;
begin
  if not public.is_admin() then
    raise exception 'Solo un administrador puede gestionar empleados';
  end if;

  select id, role into target
  from public.profiles
  where lower(email) = lower(trim(p_email));

  if not found then
    raise exception 'No existe una cuenta con ese correo. La persona debe registrarse primero en la tienda.';
  end if;

  if target.role = 'admin' then
    raise exception 'No se puede cambiar el rol de un administrador';
  end if;

  update public.profiles
  set role = case when p_staff then 'staff' else 'customer' end
  where id = target.id;
end;
$$;
revoke execute on function public.set_staff_role(text, boolean) from public, anon;
grant execute on function public.set_staff_role(text, boolean) to authenticated;
