import 'package:flutter/foundation.dart';

import '../models/bill.dart';
import '../models/payer.dart';
import '../models/payment.dart';
import '../models/revenue_type.dart';
import '../models/user.dart';

/// Business logic of FCC RevTrack. This is the Assignment 1 `RevenueSystem`
/// class adapted for Flutter: it extends [ChangeNotifier] so screens rebuild
/// whenever data changes. There is no printing or UI code in this class.
class RevenueService extends ChangeNotifier {
  RevenueService._() {
    _seedData();
  }

  /// One shared instance for the whole app.
  static final RevenueService instance = RevenueService._();

  final String councilName = 'Freetown City Council';
  final List<User> _users = [];
  final List<Payer> _payers = [];
  final List<Bill> _bills = [];
  final List<Payment> _payments = [];
  int _nextPayerNo = 1;
  int _nextBillNo = 1;
  int _nextReceiptNo = 1;
  User? _currentUser;

  // ----- Read-only views ---------------------------------------------------
  List<Payer> get payers => List.unmodifiable(_payers);
  List<Bill> get bills => List.unmodifiable(_bills);
  List<Payment> get payments => List.unmodifiable(_payments);

  User? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  // ----- Seed data (same demo data as Assignment 1) --------------------------
  DateTime _daysFromNow(int days) {
    final d = DateTime.now().add(Duration(days: days));
    return DateTime(d.year, d.month, d.day);
  }

  void _seedData() {
    _users.add(User('admin', 'admin123', 'Head of Revenue', Role.admin));
    _users.add(User('officer', 'officer123', 'Field Officer', Role.collector));

    final kemoh = addPayer('Kem Conteh', '076-555-0101', 5);
    final mamadou = addPayer('Mamadou Bah', '077-555-0102', 12);
    final bernard = addPayer('Bernard Boyce', '078-555-0103', 8);
    final abdul = addPayer('Abdul Salam', '076-555-0104', 5);

    createBill(kemoh, RevenueType.marketDues, 'Stall dues - current month',
        25.00, _daysFromNow(10));
    createBill(mamadou, RevenueType.businessLicence, 'Annual shop licence',
        450.00, _daysFromNow(-20));
    final rate = createBill(abdul, RevenueType.propertyRate,
        'Annual property rate', 600.00, _daysFromNow(60));
    createBill(bernard, RevenueType.marketDues, 'Stall dues - current month',
        25.00, _daysFromNow(-5));
    final permit = createBill(kemoh, RevenueType.businessLicence,
        'Trading permit', 120.00, _daysFromNow(100));

    final earlier = DateTime.now().subtract(const Duration(days: 3));
    recordPayment(rate, 200.00, 'officer', when: earlier);
    recordPayment(permit, 120.00, 'officer', when: earlier);
  }

  // ----- Authentication ------------------------------------------------------
  bool login(String username, String password) {
    for (final user in _users) {
      if (user.username == username && user.password == password) {
        _currentUser = user;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // ----- Payers --------------------------------------------------------------
  Payer addPayer(String name, String phone, int ward) {
    final payer = Payer(
      id: 'P${_nextPayerNo.toString().padLeft(3, '0')}',
      name: name,
      phone: phone,
      ward: ward,
    );
    _nextPayerNo++;
    _payers.add(payer);
    notifyListeners();
    return payer;
  }

  Payer? findPayer(String id) {
    for (final p in _payers) {
      if (p.id == id.toUpperCase()) return p;
    }
    return null;
  }

  List<Payer> searchPayers(String keyword) {
    final k = keyword.trim().toLowerCase();
    final list = _payers
        .where((p) =>
            p.name.toLowerCase().contains(k) ||
            p.phone.contains(k) ||
            p.ward.toString() == k)
        .toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<Bill> billsOf(Payer payer) =>
      _bills.where((b) => b.payer.id == payer.id).toList();

  double balanceOf(Payer payer) =>
      billsOf(payer).fold(0.0, (sum, b) => sum + b.balance);

  // ----- Bills and payments --------------------------------------------------
  Bill createBill(Payer payer, RevenueType type, String description,
      double amountDue, DateTime dueDate) {
    if (!_payers.any((item) => item.id == payer.id)) {
      throw ArgumentError('The selected payer is not registered.');
    }
    if (description.trim().isEmpty) {
      throw ArgumentError('A bill description is required.');
    }
    if (!amountDue.isFinite || amountDue <= 0) {
      throw ArgumentError('The bill amount must be greater than zero.');
    }
    final bill = Bill(
      id: 'B${_nextBillNo.toString().padLeft(4, '0')}',
      payer: payer,
      type: type,
      description: description,
      amountDue: amountDue,
      dueDate: dueDate,
    );
    _nextBillNo++;
    _bills.add(bill);
    notifyListeners();
    return bill;
  }

  Bill? findBill(String id) {
    for (final b in _bills) {
      if (b.id == id.toUpperCase()) return b;
    }
    return null;
  }

  /// Records a payment against a bill. The caller must make sure the amount is
  /// greater than zero and not more than the outstanding balance.
  Payment recordPayment(Bill bill, double amount, String collector,
      {DateTime? when}) {
    if (!_bills.any((item) => item.id == bill.id)) {
      throw ArgumentError('The selected bill does not exist.');
    }
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError('Payment amount must be greater than zero.');
    }
    if (amount > bill.balance + 0.001) {
      throw ArgumentError('Payment cannot exceed the outstanding balance.');
    }
    if (collector.trim().isEmpty) {
      throw ArgumentError('A collector must be identified.');
    }
    final payment = Payment(
      receiptNo: 'R${_nextReceiptNo.toString().padLeft(4, '0')}',
      bill: bill,
      amount: amount,
      time: when ?? DateTime.now(),
      collector: collector,
    );
    _nextReceiptNo++;
    bill.payments.add(payment);
    _payments.add(payment);
    notifyListeners();
    return payment;
  }

  /// All bills, latest due date first.
  List<Bill> get billsByDueDate {
    final list = [..._bills];
    list.sort((a, b) => b.dueDate.compareTo(a.dueDate));
    return list;
  }

  /// Unpaid bills, earliest due date first (so overdue bills come first).
  List<Bill> get outstandingBills {
    final list = _bills.where((b) => !b.isPaid).toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<Bill> get overdueBills =>
      outstandingBills.where((b) => b.isOverdue).toList();

  int get overdueCount => _bills.where((b) => b.isOverdue).length;

  /// Payments, newest first.
  List<Payment> get paymentsNewestFirst {
    final list = [..._payments];
    list.sort((a, b) => b.time.compareTo(a.time));
    return list;
  }

  List<Payment> paymentsToday() {
    final now = DateTime.now();
    return paymentsNewestFirst
        .where((p) =>
            p.time.year == now.year &&
            p.time.month == now.month &&
            p.time.day == now.day)
        .toList();
  }

  // ----- Totals for the dashboard and reports -------------------------------
  double get totalBilled => _bills.fold(0.0, (s, b) => s + b.amountDue);
  double get totalCollected => _bills.fold(0.0, (s, b) => s + b.amountPaid);
  double get totalOutstanding =>
      _bills.fold(0.0, (sum, bill) => sum + bill.balance);
  double get collectionRate =>
      totalBilled == 0 ? 0 : totalCollected / totalBilled * 100;

  double billedFor(RevenueType type) => _bills
      .where((b) => b.type == type)
      .fold(0.0, (sum, b) => sum + b.amountDue);

  double collectedFor(RevenueType type) => _bills
      .where((b) => b.type == type)
      .fold(0.0, (sum, b) => sum + b.amountPaid);
}
