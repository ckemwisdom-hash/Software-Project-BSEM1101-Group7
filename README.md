# FCC RevTrack (Flutter + Supabase)

Revenue collection and tracking mobile app for **Freetown City Council**.
Built with Flutter Material 3, an interactive **Mobile Device Emulator** for desktop/laptop preview, and **Supabase** (PostgreSQL + Auth + Row Level Security).

## Quick Start on Your Laptop (Mobile Emulator)

Run the compiled native Mobile Emulator app:

```bash
cd /home/osmandb/Documents/KEMOH_SOFT_ENG/Software-Project-BSEM1101-Group7
./launch_mobile_emulator.sh
```

Or run in hot-reload dev mode:

```bash
flutter run -d linux
```

> **Note:** When launched on Linux/Windows/macOS desktop, FCC RevTrack automatically wraps itself in an interactive **Mobile Emulator Frame** (switch between Pixel 9, Galaxy S24, iPhone 16, and Compact presets). On an actual Android/iOS phone (`flutter run` via USB), it opens natively full-screen.

## Supabase Backend Setup

1. Open your Supabase project -> **SQL Editor** -> **New Query**.
2. Run [`supabase/schema.sql`](supabase/schema.sql) to create tables (`profiles`, `payers`, `bills`, `payments`), auto-ID triggers (`P001`, `B0001`, `R0001`), overpayment guards, and RLS policies.
3. Run [`supabase/seed.sql`](supabase/seed.sql) to insert demo staff accounts and sample Freetown City Council records.
4. In the app's **Login** screen (or **Profile**), tap **Supabase Setup** and enter your **Project URL** and **Anon Key**.
   (Or pass `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` when running/building.)

### Demo Staff Accounts
- **Revenue Manager:** `admin` / `admin123` (`admin@fcc.gov.sl`)
- **Revenue Collector:** `officer` / `officer123` (`officer@fcc.gov.sl`)
