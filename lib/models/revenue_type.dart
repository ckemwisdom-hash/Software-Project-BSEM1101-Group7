import 'package:flutter/material.dart';

enum RevenueType { marketDues, businessLicence, propertyRate }

extension RevenueTypeX on RevenueType {
  String get dbValue => name;

  static RevenueType fromDb(String value) {
    for (final t in RevenueType.values) {
      if (t.name == value) return t;
    }
    return RevenueType.marketDues;
  }

  String get label => switch (this) {
        RevenueType.marketDues => 'Market Dues',
        RevenueType.businessLicence => 'Business Licence',
        RevenueType.propertyRate => 'Property Rate',
      };

  IconData get icon => switch (this) {
        RevenueType.marketDues => Icons.storefront_rounded,
        RevenueType.businessLicence => Icons.badge_outlined,
        RevenueType.propertyRate => Icons.home_work_outlined,
      };

  Color get accentColor => switch (this) {
        RevenueType.marketDues => const Color(0xFF0A5C44),
        RevenueType.businessLicence => const Color(0xFF1D4ED8),
        RevenueType.propertyRate => const Color(0xFFB45309),
      };
}
