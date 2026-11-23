-- Miri colmado: soporte de base de datos para /intranet y /extranet
-- Es aditivo: no borra datos ni políticas existentes.

-- 1) Roles ---------------------------------------------------------------
alter table public.profiles
  add column if not exists role text not null default 'customer',
  add column if not exists phone text;

alter table public.profiles
  drop constraint if exists profiles_role_check;
alter table public.profiles
  add constraint profiles_role_check check (role in ('customer', 'staff', 'admin'));

-- Un usuario NO puede cambiar su propio rol: solo puede editar estas columnas.
-- (Antes tenía UPDATE sobre toda la fila; con la columna role nueva eso sería escalada de privilegios.)
revoke all on public.profiles from anon;
revoke insert, update, delete on public.profiles from authenticated;
grant update (full_name, phone) on public.profiles to authenticated;

-- 2) Función auxiliar ----------------------------------------------------
create or replace function public.is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role in ('staff', 'admin')
  );
$$;
revoke execute on function public.is_staff() from public, anon;
grant execute on function public.is_staff() to authenticated;

-- 3) Políticas para el personal -----------------------------------------
drop policy if exists "Staff can read staff profiles" on public.profiles;
create policy "Staff can read staff profiles" on public.profiles
  for select to authenticated
  using (public.is_staff() and role in ('staff', 'admin'));

drop policy if exists "Staff can read all products" on public.products;
create policy "Staff can read all products" on public.products
  for select to authenticated using (public.is_staff());

drop policy if exists "Staff can insert products" on public.products;
create policy "Staff can insert products" on public.products
  for insert to authenticated with check (public.is_staff());

drop policy if exists "Staff can update products" on public.products;
create policy "Staff can update products" on public.products
  for update to authenticated using (public.is_staff()) with check (public.is_staff());

drop policy if exists "Staff can insert categories" on public.categories;
create policy "Staff can insert categories" on public.categories
  for insert to authenticated with check (public.is_staff());

drop policy if exists "Staff can update categories" on public.categories;
create policy "Staff can update categories" on public.categories
  for update to authenticated using (public.is_staff()) with check (public.is_staff());

-- 4) Tareas del equipo ---------------------------------------------------
create table if not exists public.tasks (
  id bigint generated always as identity primary key,
  title text not null check (char_length(title) between 3 and 150),
  description text check (char_length(description) <= 1000),
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'done')),
  due_date date,
  assigned_to uuid references public.profiles (id) on delete set null,
  created_by uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null default now()
);
create index if not exists tasks_assigned_to_idx on public.tasks (assigned_to);
create index if not exists tasks_status_idx on public.tasks (status);

alter table public.tasks enable row level security;
revoke all on public.tasks from anon;

drop policy if exists "Staff manage tasks" on public.tasks;
create policy "Staff manage tasks" on public.tasks
  for all to authenticated
  using (public.is_staff()) with check (public.is_staff());

-- 5) Pedidos confiables --------------------------------------------------
-- El cliente no debe decidir el precio ni el total de su pedido.
create or replace function public.set_order_item_price()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  p record;
begin
  select id, name, price into p
  from public.products
  where id = new.product_id and is_available is distinct from false;

  if not found then
    raise exception 'Producto no disponible';
  end if;

  new.product_name := p.name;
  new.unit_price := p.price;
  return new;
end;
$$;

create or replace function public.recalc_order_total()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  oid bigint := coalesce(new.order_id, old.order_id);
begin
  update public.orders
  set total = coalesce((select sum(subtotal) from public.order_items where order_id = oid), 0)
  where id = oid;
  return null;
end;
$$;

revoke execute on function public.set_order_item_price() from public, anon, authenticated;
revoke execute on function public.recalc_order_total() from public, anon, authenticated;

drop trigger if exists order_items_set_price on public.order_items;
create trigger order_items_set_price
  before insert on public.order_items
  for each row execute function public.set_order_item_price();

drop trigger if exists order_items_recalc_total on public.order_items;
create trigger order_items_recalc_total
  after insert or update or delete on public.order_items
  for each row execute function public.recalc_order_total();

create index if not exists orders_user_id_idx on public.orders (user_id);
create index if not exists order_items_order_id_idx on public.order_items (order_id);

-- 6) Avisos del advisor de seguridad ------------------------------------
-- El trigger de registro no necesita ser invocable por la API.
revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- 7) Primer administrador (ejecutar a mano, una sola vez) ---------------
-- update public.profiles set role = 'admin' where email = 'correo-del-dueno@ejemplo.com';
