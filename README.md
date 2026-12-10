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

> **Note:** When launched on
>
>
>
>
> Linux/Windows/macOS desktop, FCC RevTrack automatically wraps itself in an interactive **Mobile Emulator Frame** (switch between Pixel 9, Galaxy S24, iPhone 16, and Compact presets). On an actual Android/iOS phone (`flutter run` via USB), it opens natively full-screen.

## Supabase Backend Setup

1. Open your Supabase project -> **SQL Editor** -> **New Query**.
2. Run [`supabase/schema.sql`](supabase/schema.sql) to create tables (`profiles`, `payers`, `bills`, `payments`), auto-ID triggers (`P001`, `B0001`, `R0001`), overpayment guards, and RLS policies.
3. Run [`supabase/seed.sql`](supabase/seed.sql) to insert demo staff accounts and sample Freetown City Council records.
4. In the app's **


FCC RevTrack

Freetown City Council Revenue Collection and Tracking System

1. Project Overview

FCC RevTrack is a digital revenue collection and tracking application designed to support the Freetown City Council (FCC) in managing municipal revenue activities.

The system provides a centralized platform for registering revenue payers, issuing bills, recording payments, generating receipts and monitoring revenue collection.

The application aims to improve efficiency, accountability, data organization and transparency in municipal revenue administration.

2. Problem Statement

Traditional revenue management processes can involve difficulties such as:

* Poor organization of payer information.
* Difficulty tracking outstanding bills.
* Errors in recording financial transactions.
* Delays in retrieving payment information.
* Challenges preparing accurate revenue reports.
* Difficulty maintaining reliable transaction records.

FCC RevTrack addresses these challenges by introducing a computerized revenue management solution.

3. Project Objectives

The main objectives are to:

1. Develop a user-friendly revenue management application.
2. Provide secure authentication for authorized staff.
3. Register and manage revenue payers.
4. Create and manage municipal revenue bills.
5. Record payments and maintain receipt information.
6. Monitor outstanding balances and overdue bills.
7. Provide revenue summaries and reports.
8. Improve accountability in revenue collection.

4. Technologies Used

Technology	Purpose
Flutter	Frontend application development
Dart	Application programming language
Supabase	Cloud backend and authentication
PostgreSQL	Relational database management
Visual Studio Code	Development environment
Git	Version control
GitHub	Source code hosting and collaboration

5. Main System Features

5.1 User Authentication

* Staff login.
* Account registration.
* Username and email authentication.
* Role-based access.

5.2 Dashboard

* Revenue summaries.
* Payer statistics.
* Billing information.
* Payment monitoring.

5.3 Payer Management

* Register new payers.
* Store payer contact information.
* Record business names and addresses.
* Manage payer information.

5.4 Billing Management

* Create revenue bills.
* Select revenue categories.
* Set bill amounts.
* Set payment deadlines.
* Monitor bill status.

5.5 Payment Management

* Record payments.
* Track payment transactions.
* Support Cash, Mobile Money and Bank Transfer.
* Maintain payment records.

5.6 Receipt Management

* Maintain receipt numbers.
* Display payment details.
* Provide transaction references.

5.7 Revenue Reporting

* Monitor collected revenue.
* View outstanding balances.
* Track overdue bills.
* Review payment information.

6. User Roles

Revenue Manager (Administrator)

The Revenue Manager oversees revenue operations and has administrative access to relevant management functions, including bill issuance and revenue reporting.

Revenue Collector

The Revenue Collector performs collection-related activities, including payer registration and payment recording, according to assigned permissions.

7. Database Structure

The application uses PostgreSQL through Supabase.

The four main application tables are:

Table	Description
profiles	Stores staff profiles and role information.
payers	Stores registered payer information.
bills	Stores revenue billing information.
payments	Stores payment transactions and receipt numbers.

Database Relationships

* One payer can have multiple bills.
* One bill can have multiple payment records.
* Each payment belongs to a particular bill.
* Staff profiles are referenced in relevant administrative and collection records.

Additional database functionality includes primary keys, foreign keys, constraints, indexes, database functions, triggers and Row Level Security (RLS).

8. Application Modes

Local Demo Mode

Allows users to explore the application using locally stored demonstration data.

Supabase Live Mode

Connects the application to the configured Supabase backend for cloud authentication and database operations.

Note: Live Mode requires valid Supabase configuration and successful backend connectivity.

9. Installation and Setup

Requirements

Before running the application, ensure you have:

* Flutter SDK installed.
* Dart SDK installed (included with Flutter).
* Visual Studio Code or another supported IDE.
* Git installed.
* A Supabase account for cloud backend configuration.

Step 1: Clone the Repository

Open your terminal and execute:

git clone https://github.com/ckemwisdom-hash/Software-Project-BSEM1101-Group7.git

Step 2: Open the Project

cd Software-Project-BSEM1101-Group7

Open the project in Visual Studio Code:

code .

Step 3: Install Dependencies

Run:

flutter pub get

Step 4: Configure Supabase

Create or select your Supabase project.

Configure the application with the correct Supabase Project URL and publishable (or anon) key, using the configuration method already implemented in the source code.

Never commit secret service-role keys, passwords or private credentials to GitHub.

Step 5: Configure the Database

Apply the database schema and any required seed data included in the project’s supabase directory to your Supabase project.

Verify the database tables, authentication configuration and Row Level Security policies before using Live Mode.

Step 6: Run the Application

Execute:

flutter run

For an available connected device or emulator, Flutter will launch the application.

10. Testing

The project includes application testing and demonstration workflows.

Testing areas include:

* Application startup and navigation.
* User authentication.
* Dashboard display.
* Payer registration.
* Bill management.
* Payment recording.
* Database validation.
* Role-based access.

Live backend functionality should be tested separately from Local Demo Mode.

11. Security Features

The system incorporates security-related mechanisms such as:

* Staff authentication.
* Role-based access control.
* Database Row Level Security.
* Primary and foreign key constraints.
* Payment validation.
* Controlled access to administrative operations.

Production deployment requires additional security review, configuration and testing.

12. Future Improvements

Possible future enhancements include:

* Integration with approved digital payment providers.
* Advanced revenue analytics.
* Improved report exports.
* Notifications for outstanding bills.
* Enhanced offline synchronization.
* Expanded administrative monitoring.
* Additional security and audit features.

13. Project Team

Project: FCC RevTrack

Course: BSEM1101 – Software Project

Group: Software-Project-BSEM1101-Group7

Institution: [Insert Institution Name]

Group Members:

* [Member 1]
* [Member 2]
* [Member 3]
* [Member 4]

14. Repository

GitHub Repository:

https://github.com/ckemwisdom-hash/Software-Project-BSEM1101-Group7

15. Conclusion

FCC RevTrack demonstrates the application of software engineering principles and database technologies to municipal revenue administration.

By integrating Flutter, Dart, Supabase and PostgreSQL, the project provides a structured platform for payer registration, billing, payment recording, receipt management and revenue monitoring.

The system provides a foundation for improving the organization and management of municipal revenue collection.

⸻

FCC RevTrack – Digitalizing Municipal Revenue Collection and Tracking.
