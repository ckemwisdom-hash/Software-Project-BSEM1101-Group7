-- ============================================================================
-- FCC RevTrack - Supabase PostgreSQL Schema, Triggers, Views & RLS Policies
-- Freetown City Council Revenue Collection & Tracking System
-- ============================================================================
-- Run this entire script in your Supabase Dashboard -> SQL Editor -> New Query.
-- ============================================================================

-- 1. Extensions
create extension if not exists pgcrypto;

-- 2. Sequences for human-readable Council IDs (P001, B0001, R0001)
create sequence if not exists public.payer_id_seq start 1;
create sequence if not exists public.bill_id_seq start 1;
create sequence if not exists public.receipt_no_seq start 1;

-- 3. Tables

-- Staff profiles linked 1-to-1 with Supabase Auth (auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  email text unique not null,
  full_name text not null,
  role text not null default 'collector' check (role in ('admin', 'collector')),
  phone text,
  ward_assigned integer check (ward_assigned is null or ward_assigned >= 1),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Registered revenue payers (traders, shop owners, property owners)
create table if not exists public.payers (
  id text primary key,
  name text not null check (char_length(trim(name)) >= 3),
  phone text not null check (char_length(trim(phone)) >= 8),
  ward integer not null check (ward >= 1),
  business_name text,
  address text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Revenue bills issued to payers
create table if not exists public.bills (
  id text primary key,
  payer_id text not null references public.payers(id) on delete cascade,
  revenue_type text not null check (
    revenue_type in ('marketDues', 'businessLicence', 'propertyRate')
  ),
  description text not null check (char_length(trim(description)) > 0),
  amount_due numeric(12, 2) not null check (amount_due > 0),
  due_date date not null,
  issued_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Payments recorded against bills (immutable receipt ledger)
create table if not exists public.payments (
  receipt_no text primary key,
  bill_id text not null references public.bills(id) on delete restrict,
  amount numeric(12, 2) not null check (amount > 0),
  payment_method text not null default 'Cash' check (
    payment_method in ('Cash', 'Mobile Money', 'Bank Transfer')
  ),
  paid_at timestamptz not null default now(),
  collector_id uuid references public.profiles(id) on delete set null,
  collector text not null check (char_length(trim(collector)) > 0),
  notes text,
  created_at timestamptz not null default now()
);

-- Helpful indexes
create index if not exists idx_payers_ward on public.payers(ward);
create index if not exists idx_payers_name on public.payers(name);
create index if not exists idx_bills_payer_id on public.bills(payer_id);
create index if not exists idx_bills_due_date on public.bills(due_date);
create index if not exists idx_payments_bill_id on public.payments(bill_id);
create index if not exists idx_payments_paid_at on public.payments(paid_at desc);

-- 4. Functions & Triggers

-- Generic updated_at trigger function
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists trg_payers_updated_at on public.payers;
create trigger trg_payers_updated_at
  before update on public.payers
  for each row execute function public.set_updated_at();

drop trigger if exists trg_bills_updated_at on public.bills;
create trigger trg_bills_updated_at
  before update on public.bills
  for each row execute function public.set_updated_at();

-- Auto-ID generators (P001, B0001, R0001)
create or replace function public.generate_payer_id()
returns trigger
language plpgsql
as $$
begin
  if new.id is null or trim(new.id) = '' then
    new.id := 'P' || lpad(nextval('public.payer_id_seq')::text, 3, '0');
  end if;
  return new;
end;
$$;

drop trigger if exists trg_payers_id on public.payers;
create trigger trg_payers_id
  before insert on public.payers
  for each row execute function public.generate_payer_id();

create or replace function public.generate_bill_id()
returns trigger
language plpgsql
as $$
begin
  if new.id is null or trim(new.id) = '' then
    new.id := 'B' || lpad(nextval('public.bill_id_seq')::text, 4, '0');
  end if;
  return new;
end;
$$;

drop trigger if exists trg_bills_id on public.bills;
create trigger trg_bills_id
  before insert on public.bills
  for each row execute function public.generate_bill_id();

create or replace function public.generate_receipt_no()
returns trigger
language plpgsql
as $$
begin
  if new.receipt_no is null or trim(new.receipt_no) = '' then
    new.receipt_no := 'R' || lpad(nextval('public.receipt_no_seq')::text, 4, '0');
  end if;
  return new;
end;
$$;

drop trigger if exists trg_payments_id on public.payments;
create trigger trg_payments_id
  before insert on public.payments
  for each row execute function public.generate_receipt_no();

-- Prevent overpayment at database level (race-condition safe with FOR UPDATE)
create or replace function public.validate_payment_amount()
returns trigger
language plpgsql
as $$
declare
  v_amount_due numeric(12, 2);
  v_already_paid numeric(12, 2);
  v_balance numeric(12, 2);
begin
  select amount_due into v_amount_due
  from public.bills
  where id = new.bill_id
  for update;

  if not found then
    raise exception 'Selected bill (%) does not exist.', new.bill_id;
  end if;

  select coalesce(sum(amount), 0) into v_already_paid
  from public.payments
  where bill_id = new.bill_id;

  v_balance := round((v_amount_due - v_already_paid)::numeric, 2);

  if new.amount > v_balance + 0.001 then
    raise exception 'Payment (%) exceeds remaining bill balance (%).', new.amount, v_balance;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_validate_payment_amount on public.payments;
create trigger trg_validate_payment_amount
  before insert on public.payments
  for each row execute function public.validate_payment_amount();

-- Auto-create profile when a new auth user signs up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_username text;
  v_full_name text;
  v_role text;
begin
  v_username := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'username'), ''),
    split_part(new.email, '@', 1)
  );
  v_full_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
    v_username
  );
  -- Allow role metadata during initial setup; in strict production lock to 'collector'.
  v_role := case
    when (new.raw_user_meta_data ->> 'role') = 'admin' then 'admin'
    else 'collector'
  end;

  insert into public.profiles (id, username, email, full_name, role)
  values (new.id, lower(v_username), new.email, v_full_name, v_role)
  on conflict (id) do update
    set email = excluded.email,
        full_name = excluded.full_name;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Role helper for RLS
create or replace function public.is_revenue_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
      and is_active = true
  );
$$;

-- Username-to-email lookup RPC for convenient username login
create or replace function public.get_email_by_username(p_username text)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select email
  from public.profiles
  where lower(username) = lower(trim(p_username))
    and is_active = true
  limit 1;
$$;

grant execute on function public.get_email_by_username(text) to anon, authenticated;

-- 5. Analytical Views (optional for dashboard & reporting SQL queries)
create or replace view public.bill_summaries as
select
  b.id,
  b.payer_id,
  p.name as payer_name,
  p.ward as payer_ward,
  b.revenue_type,
  b.description,
  b.amount_due,
  coalesce(sum(pay.amount), 0)::numeric(12, 2) as amount_paid,
  round((b.amount_due - coalesce(sum(pay.amount), 0))::numeric, 2) as balance,
  b.due_date,
  case
    when round((b.amount_due - coalesce(sum(pay.amount), 0))::numeric, 2) <= 0 then 'PAID'
    when b.due_date < current_date then 'OVERDUE'
    when coalesce(sum(pay.amount), 0) > 0 then 'PART-PAID'
    else 'UNPAID'
  end as status
from public.bills b
join public.payers p on p.id = b.payer_id
left join public.payments pay on pay.bill_id = b.id
group by b.id, p.name, p.ward;

-- 6. Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.payers enable row level security;
alter table public.bills enable row level security;
alter table public.payments enable row level security;

-- Profiles policies
drop policy if exists "Authenticated staff can view profiles" on public.profiles;
create policy "Authenticated staff can view profiles"
  on public.profiles for select
  to authenticated
  using (true);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

drop policy if exists "Admins can manage all profiles" on public.profiles;
create policy "Admins can manage all profiles"
  on public.profiles for all
  to authenticated
  using (public.is_revenue_admin())
  with check (public.is_revenue_admin());

-- Payers policies (Admins & Collectors can view and register payers)
drop policy if exists "Authenticated staff can view payers" on public.payers;
create policy "Authenticated staff can view payers"
  on public.payers for select
  to authenticated
  using (true);

drop policy if exists "Authenticated staff can register payers" on public.payers;
create policy "Authenticated staff can register payers"
  on public.payers for insert
  to authenticated
  with check (auth.uid() is not null);

drop policy if exists "Admins can update payers" on public.payers;
create policy "Admins can update payers"
  on public.payers for update
  to authenticated
  using (public.is_revenue_admin())
  with check (public.is_revenue_admin());

drop policy if exists "Admins can delete payers" on public.payers;
create policy "Admins can delete payers"
  on public.payers for delete
  to authenticated
  using (public.is_revenue_admin());

-- Bills policies (All staff can view; ONLY Revenue Managers / Admins can issue or edit bills)
drop policy if exists "Authenticated staff can view bills" on public.bills;
create policy "Authenticated staff can view bills"
  on public.bills for select
  to authenticated
  using (true);

drop policy if exists "Only admins can issue bills" on public.bills;
create policy "Only admins can issue bills"
  on public.bills for insert
  to authenticated
  with check (public.is_revenue_admin());

drop policy if exists "Only admins can update bills" on public.bills;
create policy "Only admins can update bills"
  on public.bills for update
  to authenticated
  using (public.is_revenue_admin())
  with check (public.is_revenue_admin());

drop policy if exists "Only admins can delete bills" on public.bills;
create policy "Only admins can delete bills"
  on public.bills for delete
  to authenticated
  using (public.is_revenue_admin());

-- Payments policies (All staff can view & record payments; immutable audit trail)
drop policy if exists "Authenticated staff can view payments" on public.payments;
create policy "Authenticated staff can view payments"
  on public.payments for select
  to authenticated
  using (true);

drop policy if exists "Authenticated staff can record payments" on public.payments;
create policy "Authenticated staff can record payments"
  on public.payments for insert
  to authenticated
  with check (auth.uid() is not null);
