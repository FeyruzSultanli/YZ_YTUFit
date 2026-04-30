import 'package:uuid/uuid.dart';

class Member {
  final String id;
  String firstName;
  String lastName;
  String phoneNumber;
  String username;
  String password;
  DateTime registrationDate;
  bool hasHealthReport;
  DateTime? healthReportStartDate;
  DateTime? healthReportEndDate;
  String? activePackageId;

  Member({
    String? id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.username,
    required this.password,
    required this.registrationDate,
    this.hasHealthReport = false,
    this.healthReportStartDate,
    this.healthReportEndDate,
    this.activePackageId,
  }) : id = id ?? const Uuid().v4();

  // Sağlık raporu geçerliliği:
  // Eğer sağlık raporu yoksa geçersiz.
  // Eğer varsa, bitiş tarihinin bugünden sonraya (geleceğe) ait olup olmadığına bak.
  // Alternatif kural (Kullanıcı 1 yıl dediği için): Eğer bitiş tarihi yoksa başlangıç + 1 yıla bak.
  bool get isHealthReportValid {
    if (!hasHealthReport) return false;
    
    DateTime expiryDate;
    if (healthReportEndDate != null) {
      expiryDate = healthReportEndDate!;
    } else if (healthReportStartDate != null) {
      expiryDate = healthReportStartDate!.add(const Duration(days: 365));
    } else {
      return false;
    }
    
    return DateTime.now().isBefore(expiryDate);
  }

  // Sağlık raporu bitimine kalan gün sayısı
  int get daysUntilHealthReportExpiry {
    if (!hasHealthReport) return 0;

    DateTime expiryDate;
    if (healthReportEndDate != null) {
      expiryDate = healthReportEndDate!;
    } else if (healthReportStartDate != null) {
      expiryDate = healthReportStartDate!.add(const Duration(days: 365));
    } else {
      return 0;
    }

    return expiryDate.difference(DateTime.now()).inDays;
  }

  String get fullName => '$firstName $lastName';
}
