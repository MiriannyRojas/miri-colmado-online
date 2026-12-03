-- Miri colmado: rol 'supplier' (proveedor). Entra a la extranet, nunca ve la intranet.
-- El administrador asigna roles con set_user_role (reemplaza a set_staff_role).

alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles
  add constraint profiles_role_check check (role in ('customer', 'supplier', 'staff', 'admin'));

create or replace function public.set_user_role(p_email text, p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  target record;
begin
  if not public.is_admin() then
    raise exception 'Solo un administrador puede gestionar roles';
  end if;

  if p_role not in ('customer', 'supplier', 'staff') then
    raise exception 'Rol no válido';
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

  update public.profiles set role = p_role where id = target.id;
end;
$$;
revoke execute on function public.set_user_role(text, text) from public, anon;
grant execute on function public.set_user_role(text, text) to authenticated;

drop function if exists public.set_staff_role(text, boolean);

drop policy if exists "Staff can read staff profiles" on public.profiles;
drop policy if exists "Staff can read team and supplier profiles" on public.profiles;
create policy "Staff can read team and supplier profiles" on public.profiles
  for select to authenticated
  using (public.is_staff() and role in ('staff', 'admin', 'supplier'));
