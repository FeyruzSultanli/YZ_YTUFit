// test/member_test.dart
// YTU Fit - Üye (Member) Modeli Birim Testleri
// BLM3722 Yazılım Mühendisliği - Proje Grubu 10

import 'package:flutter_test/flutter_test.dart';
import 'package:ytu_fit/models/member.dart';

void main() {
  group('Member Modeli - Sağlık Raporu Geçerliliği Testleri', () {
    late Member uye;

    setUp(() {
      // Slayttaki @Before / setUp() pattern'ine uygun olarak
      // her test öncesi temiz bir üye oluşturulur.
      uye = Member(
        firstName: 'Test',
        lastName: 'Üyesi',
        phoneNumber: '5550000000',
        username: 'test_uye',
        password: '12345',
        registrationDate: DateTime.now(),
      );
    });

    // ============================================================
    // TEST 1 - Fatih Özcan (Ç21015047)
    // Hata türü: Mantıksal işleçlerin yanlış kullanımı
    // Amaç: Sağlık raporu YOK iken isHealthReportValid false dönmeli
    // ============================================================
    test('Fatih: Saglik raporu olmayan uyenin raporu gecersiz sayilmali', () {
      // Arrange (Hazırla)
      uye.hasHealthReport = false;
      uye.healthReportStartDate = DateTime.now();
      uye.healthReportEndDate = DateTime.now().add(const Duration(days: 365));

      // Act + Assert (Çalıştır + Doğrula)
      // hasHealthReport=false ise diğer tarihlerden bağımsız olarak
      // sonuç MUTLAKA false olmalı. (Slayt 108: mantıksal işleç hataları)
      expect(uye.isHealthReportValid, isFalse,
          reason: 'hasHealthReport=false iken rapor gecerli sayilamaz');
      expect(uye.daysUntilHealthReportExpiry, equals(0),
          reason: 'Rapor yokken kalan gun 0 olmalidir');
    });

    // ============================================================
    // TEST 2 - Fatih Özcan (Ç21015047)
    // Hata türü: Değişkenlerin karşılaştırılmasındaki hatalar
    // Amaç: Geçmişte bitmiş raporun geçersiz sayılması (sınır değer)
    // ============================================================
    test('Fatih: Suresi dolmus saglik raporu gecersiz olmalidir', () {
      // 400 gün önce başlamış, 35 gün önce bitmiş bir rapor.
      // (1 yıl zaman aşımı = 365 gün, slaytta belirtilen şartname)
      uye.hasHealthReport = true;
      uye.healthReportStartDate =
          DateTime.now().subtract(const Duration(days: 400));
      uye.healthReportEndDate = null;

      expect(uye.isHealthReportValid, isFalse,
          reason: '365 gunden eski rapor gecersiz olmalidir');
      expect(uye.daysUntilHealthReportExpiry, lessThan(0),
          reason: 'Bitis gunu gectiyse kalan gun negatif olmalidir');
    });

    // ============================================================
    // TEST 3 - Hamza Aslanlı (20011066)
    // Hata türü: Değişkene hatalı değer atanması
    // Amaç: Geçerli raporun (gelecek tarihli) doğru tanınması
    // ============================================================
    test('Hamza: Henuz suresi dolmamis rapor gecerli olmalidir', () {
      // 30 gün önce başlamış, 335 gün sonra bitecek bir rapor
      uye.hasHealthReport = true;
      uye.healthReportStartDate =
          DateTime.now().subtract(const Duration(days: 30));
      uye.healthReportEndDate =
          DateTime.now().add(const Duration(days: 335));

      expect(uye.isHealthReportValid, isTrue,
          reason: 'Gelecek tarihli bitis raporu gecerli olmalidir');
      expect(uye.daysUntilHealthReportExpiry, greaterThan(300),
          reason: 'Kalan gun yaklaşik 335 olmalidir');
      expect(uye.daysUntilHealthReportExpiry, lessThanOrEqualTo(335),
          reason: 'Kalan gun bitis tarihinden buyuk olamaz');
    });

    // ============================================================
    // TEST 4 - Hamza Aslanlı (20011066)
    // Hata türü: Farklı kuralların birbiri yerine kullanımı
    // Amaç: endDate yoksa startDate + 365 gün kuralının uygulanması
    // ============================================================
    test('Hamza: endDate null ise startDate + 365 gun kurali calismali', () {
      // Sadece başlangıç tarihi var, bitiş yok.
      // Dart modelinde fallback olarak startDate + 365 gün kullanılır.
      uye.hasHealthReport = true;
      uye.healthReportStartDate =
          DateTime.now().subtract(const Duration(days: 100));
      uye.healthReportEndDate = null; // Önemli: yok!

      // 100 gün önce başladı, dolayısıyla 265 gün kaldı, hala geçerli
      expect(uye.isHealthReportValid, isTrue,
          reason: 'endDate yoksa startDate+365 kurali uygulanmalidir');
      // ~265 gün civarı kalmalı (gün sınır hesabı tolerans)
      expect(uye.daysUntilHealthReportExpiry, inInclusiveRange(260, 270),
          reason: '365-100=265 civari bir deger beklenir');
    });

    // ============================================================
    // TEST 5 - Oğuzhan Esgiyusufo (22011642)
    // Hata türü: fullName getter'ında string birleştirme hatası
    // Amaç: fullName "ad soyad" formatında dönmeli
    // ============================================================
    test('Oguzhan: fullName getter ad ve soyadi dogru birlestirmeli', () {
      final m = Member(
        firstName: 'Ahmet',
        lastName: 'Yilmaz',
        phoneNumber: '5550001111',
        username: 'ahmet',
        password: '123',
        registrationDate: DateTime.now(),
      );

      expect(m.fullName, equals('Ahmet Yilmaz'),
          reason: 'fullName "Ad Soyad" formatinda olmalidir');
      expect(m.fullName.contains(' '), isTrue,
          reason: 'Ad ve soyad arasinda bosluk bulunmalidir');
    });
  });
}
