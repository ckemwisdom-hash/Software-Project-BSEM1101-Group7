-- ============================================================================
-- FCC RevTrack - Demo Seed Data for Supabase
-- Run this AFTER running supabase/schema.sql in the Supabase SQL Editor.
-- ============================================================================

-- 1. Seed Demo Auth Users (admin@fcc.gov.sl / admin123, officer@fcc.gov.sl / officer123)
do $$
declare
  v_admin_id uuid := gen_random_uuid();
  v_officer_id uuid := gen_random_uuid();
begin
  set local search_path = public, auth, extensions;

  if not exists (select 1 from auth.users where email = 'admin@fcc.gov.sl') then
    insert into auth.users (
      instance_id, id, aud, role, email, encrypted_password,
      email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
      created_at, updated_at, confirmation_token, recovery_token,
      email_change_token_new, email_change
    ) values (
      '00000000-0000-0000-0000-000000000000',
      v_admin_id,
      'authenticated',
      'authenticated',
      'admin@fcc.gov.sl',
      crypt('admin123', gen_salt('bf')),
      now(),
      '{"provider":"email","providers":["email"]}'::jsonb,
      '{"username":"admin","full_name":"Head of Revenue","role":"admin"}'::jsonb,
      now(), now(), '', '', '', ''
    );

    insert into auth.identities (
      id, user_id, identity_data, provider, provider_id,
      last_sign_in_at, created_at, updated_at
    ) values (
      gen_random_uuid(),
      v_admin_id,
      jsonb_build_object(
        'sub', v_admin_id::text,
        'email', 'admin@fcc.gov.sl',
        'email_verified', true
      ),
      'email',
      v_admin_id::text,
      now(), now(), now()
    );
  end if;

  if not exists (select 1 from auth.users where email = 'officer@fcc.gov.sl') then
    insert into auth.users (
      instance_id, id, aud, role, email, encrypted_password,
      email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
      created_at, updated_at, confirmation_token, recovery_token,
      email_change_token_new, email_change
    ) values (
      '00000000-0000-0000-0000-000000000000',
      v_officer_id,
      'authenticated',
      'authenticated',
      'officer@fcc.gov.sl',
      crypt('officer123', gen_salt('bf')),
      now(),
      '{"provider":"email","providers":["email"]}'::jsonb,
      '{"username":"officer","full_name":"Field Officer","role":"collector"}'::jsonb,
      now(), now(), '', '', '', ''
    );

    insert into auth.identities (
      id, user_id, identity_data, provider, provider_id,
      last_sign_in_at, created_at, updated_at
    ) values (
      gen_random_uuid(),
      v_officer_id,
      jsonb_build_object(
        'sub', v_officer_id::text,
        'email', 'officer@fcc.gov.sl',
        'email_verified', true
      ),
      'email',
      v_officer_id::text,
      now(), now(), now()
    );
  end if;
end $$;

-- 2. Seed Freetown City Council Payers, Bills & Payments
insert into public.payers (id, name, phone, ward, business_name, address) values
  ('P001', 'Kem Conteh',    '076-555-0101', 5,  'Conteh Produce Stall',    'Victoria Park Market, Stall 14'),
  ('P002', 'Mamadou Bah',   '077-555-0102', 12, 'Bah Provisions Shop',     '42 Kissy Road, Freetown'),
  ('P003', 'Bernard Boyce', '078-555-0103', 8,  'Boyce Fresh Fish Stall',  'Big Market, Section B'),
  ('P004', 'Abdul Salam',   '076-555-0104', 5,  'Salam Commercial Plaza',  '18 Siaka Stevens Street')
on conflict (id) do nothing;

insert into public.bills (id, payer_id, revenue_type, description, amount_due, due_date) values
  ('B0001', 'P001', 'marketDues',      'Stall dues - current month', 25.00,  current_date + 10),
  ('B0002', 'P002', 'businessLicence', 'Annual shop licence',        450.00, current_date - 20),
  ('B0003', 'P004', 'propertyRate',    'Annual property rate',       600.00, current_date + 60),
  ('B0004', 'P003', 'marketDues',      'Stall dues - current month', 25.00,  current_date - 5),
  ('B0005', 'P001', 'businessLicence', 'Trading permit',             120.00, current_date + 100)
on conflict (id) do nothing;

insert into public.payments (receipt_no, bill_id, amount, payment_method, paid_at, collector) values
  ('R0001', 'B0003', 200.00, 'Bank Transfer', now() - interval '3 days', 'officer'),
  ('R0002', 'B0005', 120.00, 'Mobile Money',  now() - interval '3 days', 'officer')
on conflict (receipt_no) do nothing;

-- 3. Advance sequences past the seeded IDs so new inserts never collide
select setval('public.payer_id_seq',   greatest((select count(*) from public.payers), 4), true);
select setval('public.bill_id_seq',    greatest((select count(*) from public.bills), 5), true);
select setval('public.receipt_no_seq', greatest((select count(*) from public.payments), 2), true);
