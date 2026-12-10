import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../config/supabase_config.dart';
import '../models/bill.dart';
import '../models/payer.dart';
import '../models/payment.dart';
import '../models/revenue_type.dart';
import '../models/user.dart';

enum BackendMode { demo, supabase }

class AuthResult {
  final bool ok;
  final String? error;
  final bool requiresEmailConfirmation;

  const AuthResult({
    required this.ok,
    this.error,
    this.requiresEmailConfirmation = false,
  });
}

/// Core business & data service of FCC RevTrack.
/// Supports both live Supabase Cloud backend (Auth + PostgreSQL + RLS)
/// and local Demo Mode with Freetown City Council sample data.
class RevenueService extends ChangeNotifier {
  RevenueService._();

  static final RevenueService instance = RevenueService._();

  final String councilName = 'Freetown City Council';

  BackendMode _mode = BackendMode.demo;
  bool _initialized = false;
  bool _isLoading = false;
  String? _lastError;

  final List<User> _demoUsers = [];
  final List<Payer> _payers = [];
  final List<Bill> _bills = [];
  final List<Payment> _payments = [];
  int _nextPayerNo = 1;
  int _nextBillNo = 1;
  int _nextReceiptNo = 1;
  User? _currentUser;

  // ----- Status getters ----------------------------------------------------
  BackendMode get mode => _mode;
  bool get isSupabaseMode => _mode == BackendMode.supabase;
  bool get isInitialized => _initialized;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  // ----- Read-only data views ----------------------------------------------
  List<Payer> get payers => List.unmodifiable(_payers);
  List<Bill> get bills => List.unmodifiable(_bills);
  List<Payment> get payments => List.unmodifiable(_payments);

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  sb.SupabaseClient get _client => sb.Supabase.instance.client;

  // ----- Initialization ----------------------------------------------------
  Future<void> initialize({bool forceDemo = false}) async {
    if (_initialized) return;
    _seedDemoUsers();
    if (!forceDemo) {
      await SupabaseConfig.load();
    }

    if (!forceDemo && SupabaseConfig.isConfigured) {
      try {
        await SupabaseConfig.ensureInitialized();
        _mode = BackendMode.supabase;
        final session = _client.auth.currentSession;
        if (session != null) {
          await _loadProfileForAuthUser(session.user);
          await refreshData();
        }
      } catch (e) {
        _lastError = 'Supabase connection failed ($e). Using Demo Mode.';
        _mode = BackendMode.demo;
        _seedDemoRecords();
      }
    } else {
      _mode = BackendMode.demo;
      _seedDemoRecords();
    }

    _initialized = true;
    notifyListeners();
  }

  Future<({bool ok, String message})> connectSupabase(
      String url, String anonKey) async {
    final cleanUrl = url.trim();
    final cleanKey = anonKey.trim();

    if (!cleanUrl.startsWith('http://') && !cleanUrl.startsWith('https://')) {
      return (ok: false, message: 'Enter a valid Supabase URL (https://...)');
    }
    if (cleanKey.length < 20) {
      return (ok: false, message: 'Enter a valid Supabase Anon Public Key.');
    }

    _setLoading(true);
    try {
      await SupabaseConfig.save(cleanUrl, cleanKey);
      await SupabaseConfig.ensureInitialized();
      // Verify connectivity & schema presence via get_email_by_username RPC
      await _client.rpc(
        'get_email_by_username',
        params: {'p_username': '__connectivity_check__'},
      );
      _mode = BackendMode.supabase;
      _currentUser = null;
      _payers.clear();
      _bills.clear();
      _payments.clear();
      _lastError = null;
      notifyListeners();
      return (
        ok: true,
        message: 'Connected to Supabase! Sign in with your staff account.'
      );
    } on sb.PostgrestException catch (e) {
      await SupabaseConfig.clear();
      _mode = BackendMode.demo;
      if (_payers.isEmpty) _seedDemoRecords();
      return (
        ok: false,
        message:
            'Reached Supabase, but schema is incomplete (${e.message}). Run supabase/schema.sql first.'
      );
    } catch (e) {
      await SupabaseConfig.clear();
      _mode = BackendMode.demo;
      if (_payers.isEmpty) _seedDemoRecords();
      return (ok: false, message: 'Could not connect to Supabase: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> switchToDemoMode() async {
    if (_mode == BackendMode.supabase && SupabaseConfig.isSdkInitialized) {
      try {
        await _client.auth.signOut();
      } catch (_) {}
    }
    await SupabaseConfig.clear();
    _mode = BackendMode.demo;
    _currentUser = null;
    _lastError = null;
    _seedDemoRecords();
    notifyListeners();
  }

  // ----- Seed Data (Demo Mode) ---------------------------------------------
  void _seedDemoUsers() {
    if (_demoUsers.isNotEmpty) return;
    _demoUsers.add(User(
      'admin',
      'admin123',
      'Head of Revenue',
      Role.admin,
      email: 'admin@fcc.gov.sl',
      phone: '076-555-0001',
    ));
    _demoUsers.add(User(
      'officer',
      'officer123',
      'Field Officer',
      Role.collector,
      email: 'officer@fcc.gov.sl',
      phone: '076-555-0002',
      wardAssigned: 5,
    ));
  }

  DateTime _daysFromNow(int days) {
    final d = DateTime.now().add(Duration(days: days));
    return DateTime(d.year, d.month, d.day);
  }

  void _seedDemoRecords() {
    _payers.clear();
    _bills.clear();
    _payments.clear();
    _nextPayerNo = 1;
    _nextBillNo = 1;
    _nextReceiptNo = 1;

    final kemoh = _addLocalPayer(
      'Kem Conteh',
      '076-555-0101',
      5,
      businessName: 'Conteh Produce Stall',
      address: 'Victoria Park Market, Stall 14',
    );
    final mamadou = _addLocalPayer(
      'Mamadou Bah',
      '077-555-0102',
      12,
      businessName: 'Bah Provisions Shop',
      address: '42 Kissy Road, Freetown',
    );
    final bernard = _addLocalPayer(
      'Bernard Boyce',
      '078-555-0103',
      8,
      businessName: 'Boyce Fresh Fish Stall',
      address: 'Big Market, Section B',
    );
    final abdul = _addLocalPayer(
      'Abdul Salam',
      '076-555-0104',
      5,
      businessName: 'Salam Commercial Plaza',
      address: '18 Siaka Stevens Street',
    );

    _addLocalBill(kemoh, RevenueType.marketDues, 'Stall dues - current month',
        25.00, _daysFromNow(10));
    _addLocalBill(mamadou, RevenueType.businessLicence, 'Annual shop licence',
        450.00, _daysFromNow(-20));
    final rate = _addLocalBill(abdul, RevenueType.propertyRate,
        'Annual property rate', 600.00, _daysFromNow(60));
    _addLocalBill(bernard, RevenueType.marketDues, 'Stall dues - current month',
        25.00, _daysFromNow(-5));
    final permit = _addLocalBill(kemoh, RevenueType.businessLicence,
        'Trading permit', 120.00, _daysFromNow(100));

    final earlier = DateTime.now().subtract(const Duration(days: 3));
    _addLocalPayment(rate, 200.00, 'officer',
        paymentMethod: 'Bank Transfer', when: earlier);
    _addLocalPayment(permit, 120.00, 'officer',
        paymentMethod: 'Mobile Money', when: earlier);
  }

  // ----- Authentication ----------------------------------------------------
  Future<AuthResult> signIn(String identifier, String password) async {
    final cleanId = identifier.trim();
    final cleanPass = password.trim();

    if (_mode == BackendMode.demo) {
      for (final user in _demoUsers) {
        final matchesUser =
            user.username.toLowerCase() == cleanId.toLowerCase() ||
                user.email.toLowerCase() == cleanId.toLowerCase();
        if (matchesUser && user.password == cleanPass) {
          _currentUser = user;
          notifyListeners();
          return const AuthResult(ok: true);
        }
      }
      return const AuthResult(
        ok: false,
        error: 'Incorrect username/email or password.',
      );
    }

    _setLoading(true);
    try {
      String email = cleanId;
      if (!cleanId.contains('@')) {
        final resolved = await _client.rpc(
          'get_email_by_username',
          params: {'p_username': cleanId},
        );
        if (resolved is String && resolved.isNotEmpty) {
          email = resolved;
        } else {
          return AuthResult(
            ok: false,
            error: 'No active staff account found for username "$cleanId".',
          );
        }
      }

      final res = await _client.auth.signInWithPassword(
        email: email,
        password: cleanPass,
      );
      if (res.user == null) {
        return const AuthResult(ok: false, error: 'Authentication failed.');
      }

      await _loadProfileForAuthUser(res.user!);
      await refreshData();
      return const AuthResult(ok: true);
    } on sb.AuthException catch (e) {
      return AuthResult(ok: false, error: e.message);
    } catch (e) {
      return AuthResult(ok: false, error: 'Sign-in error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<AuthResult> signUp({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required Role role,
  }) async {
    final cleanName = fullName.trim();
    final cleanUsername = username.trim().toLowerCase();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    if (_mode == BackendMode.demo) {
      final exists = _demoUsers.any((u) =>
          u.username.toLowerCase() == cleanUsername ||
          u.email.toLowerCase() == cleanEmail);
      if (exists) {
        return const AuthResult(
          ok: false,
          error: 'Username or email is already registered.',
        );
      }
      final newUser = User(
        cleanUsername,
        cleanPass,
        cleanName,
        role,
        email: cleanEmail,
      );
      _demoUsers.add(newUser);
      _currentUser = newUser;
      notifyListeners();
      return const AuthResult(ok: true);
    }

    _setLoading(true);
    try {
      final res = await _client.auth.signUp(
        email: cleanEmail,
        password: cleanPass,
        data: {
          'username': cleanUsername,
          'full_name': cleanName,
          'role': role.name,
        },
      );

      if (res.user == null) {
        return const AuthResult(ok: false, error: 'Could not create account.');
      }

      if (res.session == null) {
        return const AuthResult(
          ok: true,
          requiresEmailConfirmation: true,
        );
      }

      await _loadProfileForAuthUser(res.user!);
      await refreshData();
      return const AuthResult(ok: true);
    } on sb.AuthException catch (e) {
      return AuthResult(ok: false, error: e.message);
    } catch (e) {
      return AuthResult(ok: false, error: 'Registration error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadProfileForAuthUser(sb.User authUser) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', authUser.id)
        .maybeSingle();

    if (row != null) {
      _currentUser = User.fromProfileMap(row);
    } else {
      final meta = authUser.userMetadata ?? <String, dynamic>{};
      final roleStr = (meta['role'] as String?) ?? 'collector';
      _currentUser = User(
        (meta['username'] as String?) ??
            (authUser.email?.split('@').first ?? 'staff'),
        '',
        (meta['full_name'] as String?) ?? 'Council Staff',
        roleStr == 'admin' ? Role.admin : Role.collector,
        id: authUser.id,
        email: authUser.email,
      );
    }
  }

  Future<void> logout() async {
    if (_mode == BackendMode.supabase && SupabaseConfig.isSdkInitialized) {
      try {
        await _client.auth.signOut();
      } catch (_) {}
      _payers.clear();
      _bills.clear();
      _payments.clear();
    }
    _currentUser = null;
    notifyListeners();
  }

  // ----- Cloud Sync --------------------------------------------------------
  Future<void> refreshData() async {
    if (_mode != BackendMode.supabase) {
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      final payerRows =
          await _client.from('payers').select().order('created_at');
      final billRows = await _client.from('bills').select().order('created_at');
      final paymentRows =
          await _client.from('payments').select().order('paid_at');

      final payerMap = <String, Payer>{};
      final loadedPayers = <Payer>[];
      for (final row in payerRows) {
        final payer = Payer.fromMap(row);
        payerMap[payer.id] = payer;
        loadedPayers.add(payer);
      }

      final billMap = <String, Bill>{};
      final loadedBills = <Bill>[];
      for (final row in billRows) {
        final payer = payerMap[row['payer_id']];
        if (payer == null) continue;
        final bill = Bill.fromMap(row, payer);
        billMap[bill.id] = bill;
        loadedBills.add(bill);
      }

      final loadedPayments = <Payment>[];
      for (final row in paymentRows) {
        final bill = billMap[row['bill_id']];
        if (bill == null) continue;
        final payment = Payment.fromMap(row, bill);
        bill.payments.add(payment);
        loadedPayments.add(payment);
      }

      _payers
        ..clear()
        ..addAll(loadedPayers);
      _bills
        ..clear()
        ..addAll(loadedBills);
      _payments
        ..clear()
        ..addAll(loadedPayments);
      _lastError = null;
    } catch (e) {
      _lastError = 'Sync failed: $e';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ----- Payers ------------------------------------------------------------
  Future<Payer> addPayer(
    String name,
    String phone,
    int ward, {
    String? businessName,
    String? address,
  }) async {
    if (_mode == BackendMode.demo) {
      final payer = _addLocalPayer(
        name,
        phone,
        ward,
        businessName: businessName,
        address: address,
      );
      notifyListeners();
      return payer;
    }

    final payload = Payer(
      id: '',
      name: name.trim(),
      phone: phone.trim(),
      ward: ward,
      businessName: businessName,
      address: address,
    ).toInsertMap(createdBy: _currentUser?.id);

    final row = await _client.from('payers').insert(payload).select().single();
    final payer = Payer.fromMap(row);
    _payers.add(payer);
    notifyListeners();
    return payer;
  }

  Payer _addLocalPayer(
    String name,
    String phone,
    int ward, {
    String? businessName,
    String? address,
  }) {
    final payer = Payer(
      id: 'P${_nextPayerNo.toString().padLeft(3, '0')}',
      name: name.trim(),
      phone: phone.trim(),
      ward: ward,
      businessName: businessName?.trim(),
      address: address?.trim(),
    );
    _nextPayerNo++;
    _payers.add(payer);
    return payer;
  }

  Payer? findPayer(String id) {
    for (final p in _payers) {
      if (p.id == id.toUpperCase()) return p;
    }
    return null;
  }

  List<int> get availableWards {
    final wards = _payers.map((p) => p.ward).toSet().toList()..sort();
    return wards;
  }

  List<Payer> searchPayers(String keyword, {int? wardFilter}) {
    final k = keyword.trim().toLowerCase();
    final list = _payers.where((p) {
      if (wardFilter != null && p.ward != wardFilter) return false;
      if (k.isEmpty) return true;
      return p.name.toLowerCase().contains(k) ||
          p.phone.toLowerCase().contains(k) ||
          p.id.toLowerCase().contains(k) ||
          (p.businessName?.toLowerCase().contains(k) ?? false) ||
          p.ward.toString() == k;
    }).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<Bill> billsOf(Payer payer) =>
      _bills.where((b) => b.payer.id == payer.id).toList();

  double balanceOf(Payer payer) =>
      billsOf(payer).fold(0.0, (sum, b) => sum + b.balance);

  // ----- Bills and Payments ------------------------------------------------
  Future<Bill> createBill(
    Payer payer,
    RevenueType type,
    String description,
    double amountDue,
    DateTime dueDate,
  ) async {
    if (!_payers.any((item) => item.id == payer.id)) {
      throw ArgumentError('The selected payer is not registered.');
    }
    if (description.trim().isEmpty) {
      throw ArgumentError('A bill description is required.');
    }
    if (!amountDue.isFinite || amountDue <= 0) {
      throw ArgumentError('The bill amount must be greater than zero.');
    }

    if (_mode == BackendMode.demo) {
      final bill =
          _addLocalBill(payer, type, description.trim(), amountDue, dueDate);
      notifyListeners();
      return bill;
    }

    final payload = Bill(
      id: '',
      payer: payer,
      type: type,
      description: description.trim(),
      amountDue: amountDue,
      dueDate: dueDate,
    ).toInsertMap(issuedBy: _currentUser?.id);

    final row = await _client.from('bills').insert(payload).select().single();
    final bill = Bill.fromMap(row, payer);
    _bills.add(bill);
    notifyListeners();
    return bill;
  }

  Bill _addLocalBill(Payer payer, RevenueType type, String description,
      double amountDue, DateTime dueDate) {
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
    return bill;
  }

  Bill? findBill(String id) {
    for (final b in _bills) {
      if (b.id == id.toUpperCase()) return b;
    }
    return null;
  }

  Future<Payment> recordPayment(
    Bill bill,
    double amount,
    String collector, {
    String paymentMethod = 'Cash',
    String? notes,
    DateTime? when,
  }) async {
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

    if (_mode == BackendMode.demo) {
      final payment = _addLocalPayment(
        bill,
        amount,
        collector.trim(),
        paymentMethod: paymentMethod,
        notes: notes,
        when: when,
      );
      notifyListeners();
      return payment;
    }

    final payload = Payment(
      receiptNo: '',
      bill: bill,
      amount: amount,
      time: when ?? DateTime.now(),
      collector: collector.trim(),
      paymentMethod: paymentMethod,
      notes: notes,
    ).toInsertMap(collectorId: _currentUser?.id);

    final row =
        await _client.from('payments').insert(payload).select().single();
    final payment = Payment.fromMap(row, bill);
    bill.payments.add(payment);
    _payments.add(payment);
    notifyListeners();
    return payment;
  }

  Payment _addLocalPayment(
    Bill bill,
    double amount,
    String collector, {
    String paymentMethod = 'Cash',
    String? notes,
    DateTime? when,
  }) {
    final payment = Payment(
      receiptNo: 'R${_nextReceiptNo.toString().padLeft(4, '0')}',
      bill: bill,
      amount: amount,
      time: when ?? DateTime.now(),
      collector: collector,
      paymentMethod: paymentMethod,
      notes: notes,
    );
    _nextReceiptNo++;
    bill.payments.add(payment);
    _payments.add(payment);
    return payment;
  }

  // ----- Queries & Aggregations --------------------------------------------
  List<Bill> get billsByDueDate {
    final list = [..._bills];
    list.sort((a, b) => b.dueDate.compareTo(a.dueDate));
    return list;
  }

  List<Bill> get outstandingBills {
    final list = _bills.where((b) => !b.isPaid).toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<Bill> get overdueBills =>
      outstandingBills.where((b) => b.isOverdue).toList();

  int get overdueCount => _bills.where((b) => b.isOverdue).length;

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

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
