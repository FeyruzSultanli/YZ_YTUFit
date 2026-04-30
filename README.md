# 🏋️‍♂️ YTU Fit - Spor Salonu Yönetim Bilgi Sistemi

**YTU Fit**, spor salonu işletmelerinin tüm verilerini modern ve şık bir arayüzle yönetebilmesi için geliştirilmiş, Flutter (Web) tabanlı bir **Spor Salonu Yönetim Bilgi Sistemi**'dir. Sistem, "Personel" ve "Üye" olmak üzere iki farklı rol üzerinden benzersiz kullanıcı deneyimleri sunar.

![YTU Fit Banner](https://img.shields.io/badge/Flutter-Web-02569B?logo=flutter&style=for-the-badge) ![Provider](https://img.shields.io/badge/Provider-State_Management-blue?style=for-the-badge)

---

## ✨ Öne Çıkan Özellikler

### 🎭 İki Aşamalı Rol Bazlı Mimari
Uygulama, tek bir giriş ekranından iki farklı dünyaya açılır:
- **Personel Portalı:** Spor salonunun tüm finansal ve idari süreçlerinin yönetildiği gelişmiş bir yönetim paneli.
- **Üye Portalı:** Üyelerin kendi abonelik durumlarını, sağlık raporu geçerliliklerini gördüğü ve salona giriş (QR Check-in) yapabildiği kişiselleştirilmiş ekran.

### 👥 Üye ve Sağlık Raporu Yönetimi (Tam CRUD)
- Üyeler sisteme **Kullanıcı Adı** ve **Şifre** ile kaydedilir.
- Her üye için bir spor paketi atanır (Seçilen paket anında gelirlere yansır).
- **Sağlık Raporu Takibi:** Üyenin sağlık raporu tarihi girilir. Raporun bitiş tarihi geçerse veya başlangıcından itibaren 1 yıl dolarsa, sistem otomatik olarak "Süresi Doldu" uyarısı verir.
- Üyeler düzenlenebilir (Edit) ve sistemden tamamen silinebilir (Delete).

### 🛠 Alet Envanteri ve Bakım Masrafları (Tam CRUD)
- Salona alınan yeni aletler (Kardiyo, Ağırlık vb.) sisteme eklenebilir.
- **Dinamik Bakım Takibi:** Arızalanan bir alet için girilen "Bakım Kaydı ve Masrafı" anında **Gider** olarak kaydedilir ve finansal grafiklere doğrudan yansır.
- Yanlış girilen bakım masrafları ve aletler sonradan düzenlenebilir veya silinebilir.

### 💰 Gerçek Zamanlı Bütçe ve Finans Takibi (₺)
- Tüm fiyatlandırmalar Türkiye standardında **Türk Lirası (₺)** bazında çalışır.
- Üye eklendiğinde paket ücreti **+ Gelir** olarak bütçeye eklenir.
- Bakım kaydı eklendiğinde tutar **- Gider** olarak bütçeden düşülür.
- Tüm bu gelir-gider verileri interaktif pasta grafikleri (`fl_chart`) ile gerçek zamanlı (anında) olarak görselleştirilir.

### 🎫 Abonelik Paketi Yönetimi
- Salonun sunduğu aylık/yıllık üyelik kampanyaları (Paketler) sistemde tanımlanabilir.
- Her paketin süresi (Ay) ve fiyatı dinamik olarak belirlenir.
- Mevcut paketler güncellenebilir veya listeden kaldırılabilir.

---

## 🛠 Kullanılan Teknolojiler

- **[Flutter](https://flutter.dev/):** Uygulamanın temel iskeleti ve UI çerçevesi (Web hedeflenmiştir).
- **[Provider](https://pub.dev/packages/provider):** Tüm CRUD işlemlerinin ve rol bazlı giriş/çıkış süreçlerinin gerçek zamanlı yönetildiği state management mimarisi.
- **[GoRouter](https://pub.dev/packages/go_router):** `staff/*` ve `member/*` yollarının (route) korumalı (guarded) bir şekilde yönlendirilmesi.
- **[Fl_Chart](https://pub.dev/packages/fl_chart):** Bütçe ve gelir-gider dağılımlarının şık pasta grafikleriyle sunulması.
- **[Google Fonts](https://pub.dev/packages/google_fonts):** Modern tipografi için `Outfit` yazı tipinin entegrasyonu.

---

## 🎨 Tasarım ve UI/UX Kararları

- Uygulama, modern web tasarım standartlarına uygun olarak **Dark Mode (Karanlık Tema)** konseptinde tasarlanmıştır.
- Renk paletinde premium bir his uyandıran **Neon Yeşil (#00FF66)** ve **Neon Mavi (#00BFFF)** vurgu renkleri kullanılmıştır.
- Tüm form alanları ve uyarı mesajları (Dialog / Modals), sayfadan kopmadan hızlı veri girişine olanak tanıyan açılır pop-up yapısında tasarlanmıştır.

---

## 🚀 Kurulum ve Çalıştırma

Projeyi kendi bilgisayarınızda çalıştırmak için aşağıdaki adımları izleyin:

1. Depoyu bilgisayarınıza klonlayın veya indirin.
2. Terminal üzerinden proje dizinine gidin.
3. Gerekli bağımlılıkları indirin:
   ```bash
   flutter pub get
   ```
4. Projeyi **Google Chrome** (veya desteklenen herhangi bir tarayıcı) üzerinde başlatın:
   ```bash
   flutter run -d chrome
   ```

### 🔑 Test İçin İpuçları
- Proje ilk açıldığında varsayılan olarak içinde sahte veriler (mock data) bulunur.
- Personel portalını görmek için sağdaki devasa **"Personel Girişi"** butonuna tıklayabilirsiniz.
- Üye portalını test etmek için önce Personel girişi yapıp "Üyeler" kısmından sistemde kayıtlı olan bir kişinin **Kullanıcı Adı** ve **Şifre**sini öğrenin (örneğin k.adı: `ahmet`, şifre: `123`). Ardından sol alttan "Çıkış Yap" diyerek başlangıç ekranına dönün ve bu bilgilerle **"Üye Girişi"** yapın.
