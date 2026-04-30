import 'package:uuid/uuid.dart';

enum MaintenanceLocation {
  inGym,
  technicalService,
}

class MaintenanceRecord {
  final String id;
  DateTime date;
  String description;
  double cost;
  MaintenanceLocation location;

  MaintenanceRecord({
    String? id,
    required this.date,
    required this.description,
    required this.cost,
    required this.location,
  }) : id = id ?? const Uuid().v4();
}

class Equipment {
  final String id;
  String name;
  String type; // Örneğin: Kardiyo, Ağırlık vs.
  DateTime purchaseDate;
  List<MaintenanceRecord> maintenanceHistory;

  Equipment({
    String? id,
    required this.name,
    required this.type,
    required this.purchaseDate,
    List<MaintenanceRecord>? maintenanceHistory,
  })  : id = id ?? const Uuid().v4(),
        maintenanceHistory = maintenanceHistory ?? [];

  double get totalMaintenanceCost {
    return maintenanceHistory.fold(0.0, (sum, record) => sum + record.cost);
  }
}
