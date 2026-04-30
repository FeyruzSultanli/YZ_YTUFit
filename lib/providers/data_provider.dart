import 'package:flutter/foundation.dart';
import '../models/member.dart';
import '../models/subscription_package.dart';
import '../models/equipment.dart';
import '../models/payment.dart';

class DataProvider with ChangeNotifier {
  // Veri Listeleri
  final List<Member> _members = [];
  final List<SubscriptionPackage> _packages = [];
  final List<Equipment> _equipments = [];
  final List<FinancialTransaction> _transactions = [];

  // Kimlik Doğrulama Durumu
  String? _currentUserId; // null ise Personel (Staff), doluysa Üye (Member)
  String? get currentUserId => _currentUserId;
  bool get isStaff => _currentUserId == null;
  Member? get currentMember => _currentUserId != null ? _members.firstWhere((m) => m.id == _currentUserId) : null;

  void loginAsStaff() {
    _currentUserId = null;
    notifyListeners();
  }

  void loginAsMember(String memberId) {
    _currentUserId = memberId;
    notifyListeners();
  }

  bool loginWithCredentials(String username, String password) {
    try {
      final member = _members.firstWhere((m) => m.username == username && m.password == password);
      loginAsMember(member.id);
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _currentUserId = null;
    notifyListeners();
  }

  // Getterlar
  List<Member> get members => _members;
  List<SubscriptionPackage> get packages => _packages;
  List<Equipment> get equipments => _equipments;
  List<FinancialTransaction> get transactions => _transactions;

  DataProvider() {
    _loadDummyData();
  }

  void _loadDummyData() {
    // Dummy Paketler
    _packages.addAll([
      SubscriptionPackage(
        name: 'Haftanın 2 Günü',
        description: 'Haftada seçeceğiniz 2 gün giriş hakkı',
        price: 800.0,
        type: PackageType.fixedDays,
        durationInMonths: 1,
      ),
      SubscriptionPackage(
        name: 'Gündüz Paketi',
        description: 'Her gün 08:00 - 15:00 arası giriş hakkı',
        price: 1000.0,
        type: PackageType.timeRange,
        durationInMonths: 1,
      ),
      SubscriptionPackage(
        name: 'Sınırsız VIP',
        description: 'Her gün, her saat limitsiz giriş hakkı',
        price: 2500.0,
        type: PackageType.unlimited,
        durationInMonths: 1,
      ),
    ]);

    // Dummy Ekipmanlar
    final treadmill = Equipment(
      name: 'Koşu Bandı (ProForm)',
      type: 'Kardiyo',
      purchaseDate: DateTime.now().subtract(const Duration(days: 300)),
      maintenanceHistory: [
        MaintenanceRecord(
          date: DateTime.now().subtract(const Duration(days: 60)),
          description: 'Motor bakımı',
          cost: 1500.0,
          location: MaintenanceLocation.technicalService,
        ),
      ],
    );
    _equipments.add(treadmill);
    _equipments.add(Equipment(
      name: 'Dambıl Seti 5-50kg',
      type: 'Serbest Ağırlık',
      purchaseDate: DateTime.now().subtract(const Duration(days: 500)),
    ));

    // Dummy Üyeler
    _members.addAll([
      Member(
        firstName: 'Ahmet',
        lastName: 'Yılmaz',
        phoneNumber: '5551234567',
        username: 'ahmet',
        password: '123',
        registrationDate: DateTime.now().subtract(const Duration(days: 45)),
        hasHealthReport: true,
        healthReportStartDate: DateTime.now().subtract(const Duration(days: 400)), // Geçerliliği bitmiş
        activePackageId: _packages[0].id,
      ),
      Member(
        firstName: 'Ayşe',
        lastName: 'Kaya',
        phoneNumber: '5559876543',
        username: 'ayse',
        password: '123',
        registrationDate: DateTime.now().subtract(const Duration(days: 10)),
        hasHealthReport: true,
        healthReportStartDate: DateTime.now().subtract(const Duration(days: 15)), // Geçerli
        activePackageId: _packages[2].id,
      ),
    ]);

    // Dummy Finans
    _transactions.addAll([
      FinancialTransaction(
        description: 'Ahmet Yılmaz - Üyelik Ücreti',
        amount: 800.0,
        date: DateTime.now().subtract(const Duration(days: 45)),
        type: TransactionType.income,
      ),
      FinancialTransaction(
        description: 'Koşu Bandı Tamiri (Teknik Servis)',
        amount: 1500.0,
        date: DateTime.now().subtract(const Duration(days: 60)),
        type: TransactionType.expense,
      ),
    ]);
  }

  // --- CRUD Metodları ---

  // Üyeler
  void addMember(Member member) {
    _members.add(member);
    notifyListeners();
  }

  void updateMember(Member updatedMember) {
    final index = _members.indexWhere((m) => m.id == updatedMember.id);
    if (index != -1) {
      _members[index] = updatedMember;
      notifyListeners();
    }
  }

  void deleteMember(String id) {
    _members.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  // Finans
  void addTransaction(FinancialTransaction transaction) {
    _transactions.add(transaction);
    notifyListeners();
  }

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get netBudget => totalIncome - totalExpense;

  // Ekipman
  void addEquipment(Equipment equipment) {
    _equipments.add(equipment);
    notifyListeners();
  }

  void addMaintenanceRecord(String equipmentId, MaintenanceRecord record) {
    final eq = _equipments.firstWhere((e) => e.id == equipmentId);
    eq.maintenanceHistory.add(record);
    // Masraf olarak finans işlemlerine ekle
    addTransaction(FinancialTransaction(
      description: '${eq.name} - Bakım/Tamir',
      amount: record.cost,
      date: record.date,
      type: TransactionType.expense,
      relatedId: equipmentId,
    ));
    notifyListeners();
  }

  // Paketler
  void addPackage(SubscriptionPackage package) {
    _packages.add(package);
    notifyListeners();
  }

  void updatePackage(SubscriptionPackage updatedPackage) {
    final index = _packages.indexWhere((p) => p.id == updatedPackage.id);
    if (index != -1) {
      _packages[index] = updatedPackage;
      notifyListeners();
    }
  }

  void deletePackage(String id) {
    _packages.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  // Ekipman Güncelleme/Silme
  void updateEquipment(Equipment updatedEquipment) {
    final index = _equipments.indexWhere((e) => e.id == updatedEquipment.id);
    if (index != -1) {
      _equipments[index] = updatedEquipment;
      notifyListeners();
    }
  }

  void deleteEquipment(String id) {
    _equipments.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // Bakım Güncelleme
  void updateMaintenanceRecord(String equipmentId, MaintenanceRecord record) {
    final eq = _equipments.firstWhere((e) => e.id == equipmentId);
    final index = eq.maintenanceHistory.indexWhere((m) => m.id == record.id);
    if (index != -1) {
      eq.maintenanceHistory[index] = record;
      // Finans tablosundaki ilgili girdiyi de güncelleyebiliriz veya burada yeniden hesaplatabiliriz
      notifyListeners();
    }
  }

  void deleteMaintenanceRecord(String equipmentId, String recordId) {
    final eq = _equipments.firstWhere((e) => e.id == equipmentId);
    eq.maintenanceHistory.removeWhere((m) => m.id == recordId);
    notifyListeners();
  }
}
