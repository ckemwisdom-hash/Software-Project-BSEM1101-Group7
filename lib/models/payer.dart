class Payer {
  final String id;
  String name;
  String phone;
  int ward;
  String? businessName;
  String? address;

  Payer({
    required this.id,
    required this.name,
    required this.phone,
    required this.ward,
    this.businessName,
    this.address,
  });

  factory Payer.fromMap(Map<String, dynamic> map) => Payer(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        ward: (map['ward'] as num).toInt(),
        businessName: map['business_name'] as String?,
        address: map['address'] as String?,
      );

  Map<String, dynamic> toInsertMap({String? createdBy}) => {
        'name': name,
        'phone': phone,
        'ward': ward,
        if (businessName != null && businessName!.trim().isNotEmpty)
          'business_name': businessName!.trim(),
        if (address != null && address!.trim().isNotEmpty)
          'address': address!.trim(),
        if (createdBy != null) 'created_by': createdBy,
      };

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
}
