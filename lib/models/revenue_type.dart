import 'package:flutter/material.dart';

enum RevenueType { marketDues, businessLicence, propertyRate }

extension RevenueTypeX on RevenueType {
  String get label => switch (this) {
        RevenueType.marketDues => 'Market Dues',
        RevenueType.businessLicence => 'Business Licence',
        RevenueType.propertyRate => 'Property Rate',
      };

  IconData get icon => switch (this) {
        RevenueType.marketDues => Icons.storefront,
        RevenueType.businessLicence => Icons.badge_outlined,
        RevenueType.propertyRate => Icons.home_work_outlined,
      };
}
