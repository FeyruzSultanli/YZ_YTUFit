import 'package:uuid/uuid.dart';

enum PackageType {
  fixedDays,   // Haftanın belirli günleri
  timeRange,   // Belirli saat aralıkları
  unlimited,   // Sınırsız
}

class SubscriptionPackage {
  final String id;
  String name;
  String description;
  double price;
  PackageType type;
  int durationInMonths;

  SubscriptionPackage({
    String? id,
    required this.name,
    required this.description,
    required this.price,
    required this.type,
    required this.durationInMonths,
  }) : id = id ?? const Uuid().v4();
}
