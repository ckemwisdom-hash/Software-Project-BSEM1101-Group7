# Supabase Backend Setup for FCC RevTrack

This folder contains the full PostgreSQL database schema, Row Level Security (RLS) policies, triggers, and seed data for **FCC RevTrack**.

## 1. Create a Supabase Project
1. Go to [https://supabase.com](https://supabase.com) and create a new project.
2. Open **SQL Editor** -> **New Query**.
3. Copy and run [`schema.sql`](./schema.sql).
4. Copy and run [`seed.sql`](./seed.sql) to populate the demo staff accounts (`admin` / `admin123` and `officer` / `officer123`) and sample Freetown City Council records.

## 2. Connect the Mobile App to Supabase
You have **two ways** to connect:

### Option A — Directly inside the App (Easiest)
1. Launch the app (`./launch_mobile_emulator.sh` or `flutter run`).
2. On the Login screen, tap **"Supabase Setup"** (top-right or bottom pill).
3. Paste your **Project URL** (`https://xxxx.supabase.co`) and **Anon Public Key** from **Supabase Dashboard -> Project Settings -> API**.
4. Tap **Test & Save** and sign in with `admin` / `admin123` or `officer` / `officer123` (or create a new staff account!).

### Option B — Via Dart Defines at Launch / Build Time
```bash
flutter run -d linux \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

## 3. Demo Accounts (when using `seed.sql`)
| Role | Username | Email | Password | Permissions |
|---|---|---|---|---|
| Revenue Manager | `admin` | `admin@fcc.gov.sl` | `admin123` | Full access: Register payers, Issue bills, Record payments, View revenue reports |
| Revenue Collector | `officer` | `officer@fcc.gov.sl` | `officer123` | Field access: Register payers, View bills, Record payments & receipts |
