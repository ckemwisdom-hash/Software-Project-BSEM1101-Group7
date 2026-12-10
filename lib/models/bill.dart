import '../utils/formatters.dart';
import 'payer.dart';
import 'payment.dart';
import 'revenue_type.dart';

class Bill {
  final String id;
  final Payer payer;
  final RevenueType type;
  final String description;
  final double amountDue;
  final DateTime dueDate;
  final List<Payment> payments = [];

  Bill({
    required this.id,
    required this.payer,
    required this.type,
    required this.description,
    required this.amountDue,
    required this.dueDate,
  });

  factory Bill.fromMap(Map<String, dynamic> map, Payer payer) => Bill(
        id: map['id'] as String,
        payer: payer,
        type: RevenueTypeX.fromDb(map['revenue_type'] as String),
        description: map['description'] as String,
        amountDue: (map['amount_due'] as num).toDouble(),
        dueDate: DateTime.parse(map['due_date'] as String),
      );

  Map<String, dynamic> toInsertMap({String? issuedBy}) => {
        'payer_id': payer.id,
        'revenue_type': type.dbValue,
        'description': description,
        'amount_due': amountDue,
        'due_date': fmtDate(dueDate),
        if (issuedBy != null) 'issued_by': issuedBy,
      };

  double get amountPaid => payments.fold(0.0, (sum, p) => sum + p.amount);

  double get balance =>
      double.parse((amountDue - amountPaid).toStringAsFixed(2));

  bool get isPaid => balance <= 0;
  bool get isOverdue => !isPaid && daysUntil(dueDate) < 0;
  int get daysOverdue => isOverdue ? -daysUntil(dueDate) : 0;

  double get progress =>
      amountDue <= 0 ? 0 : (amountPaid / amountDue).clamp(0.0, 1.0).toDouble();

  String get status {
    if (isPaid) return 'PAID';
    if (isOverdue) return 'OVERDUE ($daysOverdue days)';
    if (amountPaid > 0) return 'PART-PAID';
    return 'UNPAID';
  }
}
