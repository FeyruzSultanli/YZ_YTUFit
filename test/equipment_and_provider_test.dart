// test/equipment_and_provider_test.dart
// YTU Fit - Ekipman ve DataProvider Birim Testleri
// BLM3722 Yazılım Mühendisliği - Proje Grubu 10

import 'package:flutter_test/flutter_test.dart';
import 'package:ytu_fit/models/equipment.dart';
import 'package:ytu_fit/models/member.dart';
import 'package:ytu_fit/models/payment.dart';
import 'package:ytu_fit/models/subscription_package.dart';
import 'package:ytu_fit/providers/data_provider.dart';

void main() {
  // ============================================================
  // EKIPMAN MODELI - BAKIM MASRAFI TOPLAMI TESTLERI
  // ============================================================
  group('Equipment Modeli - totalMaintenanceCost Testleri', () {
    // ============================================================
    // TEST 6 - Oğuzhan Esgiyusufo (22011642)
    // Hata türü: Döngülerin hatalı sonlanması / aggregation hatası
    // Amaç: Birden çok bakım kaydının toplam maliyeti doğru hesaplanmalı
    // ============================================================
    test('Oguzhan: Birden cok bakim kaydinin toplam maliyeti dogru olmali',
        () {
      final ekipman = Equipment(
        name: 'Kosu Bandi',
        type: 'Kardiyo',
        purchaseDate: DateTime.now(),
      );

      // 3 ayrı bakım kaydı ekle: 1500 + 750.5 + 2249.5 = 4500.0
      ekipman.maintenanceHistory.add(MaintenanceRecord(
        date: DateTime.now(),
        description: 'Motor bakimi',
        cost: 1500.0,
        location: MaintenanceLocation.technicalService,
      ));
      ekipman.maintenanceHistory.add(MaintenanceRecord(
        date: DateTime.now(),
        description: 'Kayis degisimi',
        cost: 750.5,
        location: MaintenanceLocation.inGym,
      ));
      ekipman.maintenanceHistory.add(MaintenanceRecord(
        date: DateTime.now(),
        description: 'Genel servis',
        cost: 2249.5,
        location: MaintenanceLocation.technicalService,
      ));

      expect(ekipman.totalMaintenanceCost, equals(4500.0),
          reason: 'Toplam bakim maliyeti dogru toplanmalidir');
      expect(ekipman.maintenanceHistory.length, equals(3),
          reason: 'Tum kayitlar saklanmalidir');
    });
  });

  // ============================================================
  // DATAPROVIDER - CRUD ve FINANSAL HESAPLAMA TESTLERI
  // ============================================================
  group('DataProvider - Uye CRUD ve Finansal Hesaplamalar', () {
    late DataProvider provider;

    setUp(() {
      // Slayttaki setUp pattern'i: her test temiz bir provider ile başlar.
      provider = DataProvider();
    });

    // ============================================================
    // TEST 7 - Feyruz Sultanlı (22011901)
    // Hata türü: CRUD'da değişkene hatalı değer atanması
    // Amaç: Yeni eklenen üye listede bulunmalı ve verisi korunmalı
    // ============================================================
    test('Feyruz: addMember yeni uyeyi listeye dogru eklemelidir', () {
      final ilkSayi = provider.members.length;

      final yeniUye = Member(
        firstName: 'Test',
        lastName: 'Kisi',
        phoneNumber: '5559998877',
        username: 'testuser_feyruz',
        password: 'pass123',
        registrationDate: DateTime.now(),
      );

      provider.addMember(yeniUye);

      expect(provider.members.length, equals(ilkSayi + 1),
          reason: 'Uye sayisi 1 artmis olmalidir');
      expect(provider.members.last.username, equals('testuser_feyruz'),
          reason: 'Eklenen uyenin kullanici adi korunmalidir');
      expect(provider.members.last.firstName, equals('Test'),
          reason: 'Eklenen uyenin adi korunmalidir');
    });

    // ============================================================
    // TEST 8 - Feyruz Sultanlı (22011901)
    // Hata türü: Mantıksal işleçlerin yanlış kullanımı
    // Amaç: Yanlış şifre ile giriş başarısız olmalı, doğru ile başarılı
    // ============================================================
    test('Feyruz: loginWithCredentials hatali sifreyi reddetmelidir', () {
      final uye = Member(
        firstName: 'Login',
        lastName: 'Testi',
        phoneNumber: '5550000001',
        username: 'logintest',
        password: 'dogru_sifre',
        registrationDate: DateTime.now(),
      );
      provider.addMember(uye);

      // Yanlış şifre ile giriş - false dönmeli
      final yanlisSonuc =
          provider.loginWithCredentials('logintest', 'yanlis_sifre');
      expect(yanlisSonuc, isFalse,
          reason: 'Yanlis sifre ile giris basarisiz olmalidir');
      expect(provider.currentMember, isNull,
          reason: 'Yanlis giris sonrasi aktif uye olmamalidir');

      // Doğru şifre ile giriş - true dönmeli
      final dogruSonuc =
          provider.loginWithCredentials('logintest', 'dogru_sifre');
      expect(dogruSonuc, isTrue,
          reason: 'Dogru sifre ile giris basarili olmalidir');
      expect(provider.currentMember?.username, equals('logintest'),
          reason: 'Giris sonrasi dogru uye aktif olmalidir');
    });

    // ============================================================
    // TEST 9 - Ahmet Melih Görgöz (25501006)
    // Hata türü: Aggregation/toplam hesaplama hatası
    // Amaç: Net butce = toplam gelir - toplam gider formulu dogrulanmali
    // ============================================================
    test('Melih: netBudget = totalIncome - totalExpense olmalidir', () {
      // Mevcut dummy verileri sıfır kabul etmek yerine,
      // başlangıç değerlerini ölçüp üstüne ekleme yapalım.
      final baslangicGelir = provider.totalIncome;
      final baslangicGider = provider.totalExpense;
      final baslangicNet = provider.netBudget;

      // Net = Gelir - Gider eşitliği zaten başlangıçta sağlanmalı
      expect(baslangicNet, equals(baslangicGelir - baslangicGider),
          reason: 'Baslangic netBudget = totalIncome - totalExpense olmalidir');

      // 2000 TL gelir + 500 TL gider ekle
      provider.addTransaction(FinancialTransaction(
        description: 'Test Geliri',
        amount: 2000.0,
        date: DateTime.now(),
        type: TransactionType.income,
      ));
      provider.addTransaction(FinancialTransaction(
        description: 'Test Gideri',
        amount: 500.0,
        date: DateTime.now(),
        type: TransactionType.expense,
      ));

      expect(provider.totalIncome, equals(baslangicGelir + 2000.0),
          reason: 'Toplam gelir 2000 artmis olmalidir');
      expect(provider.totalExpense, equals(baslangicGider + 500.0),
          reason: 'Toplam gider 500 artmis olmalidir');
      expect(provider.netBudget, equals(baslangicNet + 1500.0),
          reason: 'Net butce 1500 artmis olmalidir (2000 - 500)');
    });

    // ============================================================
    // TEST 10 - Ahmet Melih Görgöz (25501006)
    // Hata türü: Yan etki kontrolü - bakim ekleme finansa yansimali
    // Amaç: addMaintenanceRecord cagrildiginda hem ekipman gecmisi
    //       guncellenmeli HEM DE gider olarak finans tablosuna islenmeli
    // ============================================================
    test('Melih: Bakim kaydi gider olarak finansa otomatik yansimalidir', () {
      // İlk ekipmani al
      final ekipman = provider.equipments.first;
      final baslangicGider = provider.totalExpense;
      final baslangicBakimSayi = ekipman.maintenanceHistory.length;

      // 1234.56 TL'lik bir bakım kaydı ekle
      provider.addMaintenanceRecord(
        ekipman.id,
        MaintenanceRecord(
          date: DateTime.now(),
          description: 'Acil tamir',
          cost: 1234.56,
          location: MaintenanceLocation.technicalService,
        ),
      );

      // Ekipmanın bakım geçmişi 1 artmalı
      expect(ekipman.maintenanceHistory.length, equals(baslangicBakimSayi + 1),
          reason: 'Ekipman bakim gecmisine yeni kayit eklenmis olmali');

      // Finans tablosunda gider 1234.56 TL artmis olmalı (yan etki)
      expect(provider.totalExpense, closeTo(baslangicGider + 1234.56, 0.001),
          reason: 'Bakim kaydi maliyeti otomatik olarak gidere eklenmelidir');
    });
  });
}
