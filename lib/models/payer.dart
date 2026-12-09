class Payer {
  final String id;
  String name;
  String phone;
  int ward;

  Payer({
    required this.id,
    required this.name,
    required this.phone,
    required this.ward,
  });

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
}
