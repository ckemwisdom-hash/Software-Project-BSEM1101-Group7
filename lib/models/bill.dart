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
