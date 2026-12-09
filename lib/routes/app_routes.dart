import 'package:flutter/material.dart';

import '../models/bill.dart';
import '../models/payer.dart';
import '../models/payment.dart';
import '../screens/access_denied_screen.dart';
import '../screens/bill_detail_screen.dart';
import '../screens/home_shell.dart';
import '../screens/issue_bill_screen.dart';
import '../screens/login_screen.dart';
import '../screens/payer_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/receipt_screen.dart';
import '../screens/record_payment_screen.dart';
import '../screens/register_payer_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/splash_screen.dart';
import '../services/revenue_service.dart';

/// All named routes of the app and the logic that builds each screen.
/// Data is passed between screens through `arguments`.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
  static const payerDetail = '/payer-detail'; // argument: Payer
  static const registerPayer = '/register-payer';
  static const billDetail = '/bill-detail'; // argument: Bill
  static const issueBill = '/issue-bill'; // optional argument: Payer
  static const recordPayment = '/record-payment'; // optional argument: Bill
  static const receipt = '/receipt'; // argument: Payment
  static const reports = '/reports';
  static const profile = '/profile';

  static Route<dynamic> generate(RouteSettings settings) {
    final args = settings.arguments;
    final isAdmin = RevenueService.instance.isAdmin;

    final Widget page = switch (settings.name) {
      splash => const SplashScreen(),
      login => const LoginScreen(),
      home => const HomeShell(),
      payerDetail when args is Payer => PayerDetailScreen(payer: args),
      registerPayer => const RegisterPayerScreen(),
      billDetail when args is Bill => BillDetailScreen(bill: args),
      issueBill => isAdmin
          ? IssueBillScreen(payer: args is Payer ? args : null)
          : const AccessDeniedScreen(),
      recordPayment =>
        RecordPaymentScreen(bill: args is Bill ? args : null),
      receipt when args is Payment => ReceiptScreen(payment: args),
      reports => isAdmin ? const ReportsScreen() : const AccessDeniedScreen(),
      profile => const ProfileScreen(),
      _ => const AccessDeniedScreen(message: 'This page does not exist.'),
    };

    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
