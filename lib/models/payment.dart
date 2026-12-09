import 'bill.dart';

class Payment {
  final String receiptNo;
  final Bill bill;
  final double amount;
  final DateTime time;
  final String collector;

  Payment({
    required this.receiptNo,
    required this.bill,
    required this.amount,
    required this.time,
    required this.collector,
  });
}
