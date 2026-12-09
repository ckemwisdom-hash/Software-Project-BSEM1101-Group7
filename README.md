# FCC RevTrack (Flutter)

Revenue collection and tracking app for Freetown City Council.
PROG 202 Software Engineering - Assignment 2: Design and Development of the Flutter Mobile Application.
Built from the Assignment 1 Dart console prototype (same entities, rules and demo data).

## Run

```bash
cd fcc_revtrack
flutter create .      # generates android/ ios/ etc. without touching lib/ or pubspec.yaml
flutter pub get
flutter run
```

Demo accounts: `admin / admin123` (Revenue Manager) and `officer / officer123` (Revenue Collector).

## Screens (14)

| # | Screen | File |
|---|--------|------|
| 1 | Splash | screens/splash_screen.dart |
| 2 | Login | screens/login_screen.dart |
| 3 | Dashboard (tab) | screens/dashboard_tab.dart |
| 4 | Payers list with search (tab) | screens/payers_tab.dart |
| 5 | Bills: All / Outstanding / Overdue (tab) | screens/bills_tab.dart |
| 6 | Payment history (tab) | screens/payments_tab.dart |
| 7 | Payer detail | screens/payer_detail_screen.dart |
| 8 | Register payer | screens/register_payer_screen.dart |
| 9 | Bill detail | screens/bill_detail_screen.dart |
| 10 | Issue bill (manager) | screens/issue_bill_screen.dart |
| 11 | Record payment | screens/record_payment_screen.dart |
| 12 | Receipt | screens/receipt_screen.dart |
| 13 | Revenue report (manager) | screens/reports_screen.dart |
| 14 | Profile | screens/profile_screen.dart |

## Structure

```
lib/
  main.dart            app entry, theme, named routes
  models/              User, Payer, Bill, Payment, RevenueType
  services/            RevenueService (business logic from Assignment 1)
  routes/              AppRoutes (named routes, arguments, role guard)
  screens/             one file per screen
  widgets/             reusable widgets (AppButton, AppTextField, StatCard, BillTile ...)
  utils/               formatters and dialogs
  theme/               AppTheme
```

## Brief checklist

- Widgets: Scaffold, AppBar, Text, Image, Icon, buttons, Container, Row, Column, Card, ListView, GridView
- Forms: TextField, TextFormField, DropdownButtonFormField, TextEditingController, Form validation
- Navigation: Navigator, named routes, navigation stack, arguments, NavigationBar, Drawer, TabBar
- Architecture: reusable widgets, folders by responsibility, separation of UI and logic, clean naming

Data is stored in memory in this assignment. Supabase replaces it in the final project.
