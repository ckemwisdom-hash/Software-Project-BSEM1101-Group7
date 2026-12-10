import 'bill.dart';

class Payment {
  final String receiptNo;
  final Bill bill;
  final double amount;
  final DateTime time;
  final String collector;
  final String paymentMethod;
  final String? notes;

  Payment({
    required this.receiptNo,
    required this.bill,
    required this.amount,
    required this.time,
    required this.collector,
    this.paymentMethod = 'Cash',
    this.notes,
  });

  factory Payment.fromMap(Map<String, dynamic> map, Bill bill) => Payment(
        receiptNo: map['receipt_no'] as String,
        bill: bill,
        amount: (map['amount'] as num).toDouble(),
        time: DateTime.parse(map['paid_at'] as String).toLocal(),
        collector: (map['collector'] as String?) ?? 'officer',
        paymentMethod: (map['payment_method'] as String?) ?? 'Cash',
        notes: map['notes'] as String?,
      );

  Map<String, dynamic> toInsertMap({String? collectorId}) => {
        'bill_id': bill.id,
        'amount': amount,
        'payment_method': paymentMethod,
        'paid_at': time.toUtc().toIso8601String(),
        'collector': collector,
        if (collectorId != null) 'collector_id': collectorId,
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };
}
