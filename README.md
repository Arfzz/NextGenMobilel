# 📘 Nalarin — Dokumentasi Proyek Lengkap

> **Versi Dokumentasi:** 1.0.0 | **Terakhir Diperbarui:** April 2026  
> Dibuat untuk developer baru, kontributor, dan pemangku kepentingan non-teknis.

---

## 🗂️ Daftar Isi

1. [Ringkasan Non-Teknis (untuk Stakeholder & PM)](#-g-ringkasan-non-teknis-untuk-stakeholder--product-manager)
2. [Gambaran Umum Proyek](#-a-gambaran-umum-proyek)
3. [Gambaran Teknis](#-b-gambaran-teknis)
4. [Alur Data](#-c-alur-data)
5. [Persiapan Integrasi API](#-d-persiapan-integrasi-api)
6. [Panduan Setup](#-e-panduan-setup-langkah-demi-langkah)
7. [Panduan Kontribusi](#-f-panduan-kontribusi)
8. [Mental Model](#-bonus-1-mental-model-cara-berpikir-tentang-aplikasi-ini)
9. [Kesalahan Umum](#-bonus-2-kesalahan-umum-untuk-developer-baru)

---

## 📢 G. Ringkasan Non-Teknis (untuk Stakeholder & Product Manager)

### Apa itu Nalarin?

**Nalarin** adalah aplikasi mobile yang membantu pelajar dan mahasiswa Indonesia untuk **mendapatkan beasiswa** secara lebih mudah dan terstruktur. Aplikasi ini menghubungkan peserta dengan mentor berpengalaman yang akan membimbing mereka dari awal hingga berhasil lolos seleksi beasiswa.

### Masalah yang Dipecahkan

Banyak pelajar berbakat di Indonesia tidak berhasil mendapatkan beasiswa bukan karena mereka kurang pintar, melainkan karena:
- Tidak tahu dari mana harus mulai
- Tidak ada mentor yang bisa membimbing
- Tidak tahu deadline dan persyaratan beasiswa yang relevan
- Tugas-tugas persiapan beasiswa tidak terstruktur

Nalarin hadir sebagai **pendamping digital** yang menjawab semua masalah di atas.

### Apa yang Bisa Dilakukan Pengguna?

| Fitur | Deskripsi Sederhana |
|-------|---------------------|
| 🏠 **Beranda** | Melihat ringkasan progress, tugas terdekat, dan beasiswa aktif |
| 📦 **Paket Beasiswa** | Memilih paket bimbingan sesuai jenis beasiswa yang diincar |
| 👩‍🏫 **Mentor** | Chat langsung dengan mentor untuk konsultasi dan bimbingan |
| 📋 **Penugasan** | Melihat dan mengerjakan tugas-tugas persiapan beasiswa |
| 📅 **Kalender** | Melihat jadwal mentoring dan deadline beasiswa |
| 🔔 **Notifikasi** | Mendapatkan pengingat penting |

### Contoh Skenario Nyata

> **Siti** adalah mahasiswi semester 3 di Universitas Brawijaya. Ia ingin mendaftar *Beasiswa Unggulan* Kemendikbud, tetapi bingung harus mulai dari mana. Dengan Nalarin, Siti:
> 1. Mendaftar paket "Beasiswa Unggulan" seharga Rp 49.000
> 2. Mendapatkan daftar tugas terstruktur (tulis esai, siapkan dokumen, dll.)
> 3. Berkonsultasi langsung dengan mentor awardee beasiswa yang sama
> 4. Memantau jadwal seleksi melalui kalender terintegrasi
> 5. Berhasil lolos seleksi administrasi!

### Siapa Penggunanya?

- **Peserta:** Pelajar SMA / Mahasiswa yang ingin mendaftar beasiswa
- **Mentor:** Awardee beasiswa yang membantu membimbing peserta
- **Admin/Pengelola:** Tim internal Nalarin yang mengatur kelas dan jadwal

---

## 📱 A. Gambaran Umum Proyek

### Identitas Aplikasi

| Atribut | Detail |
|---------|--------|
| **Nama Aplikasi** | Nalarin (NextGen Mobile) |
| **Package Name** | `nextgen_mobi` |
| **Versi** | 1.0.0+1 |
| **Platform** | Android & iOS (Flutter) |
| **Bahasa UI** | Bahasa Indonesia |
| **Backend (mendatang)** | Laravel API |
| **Status Data** | Saat ini: Statis (hardcoded) → Akan: API dinamis |

### Palet Warna Utama

| Nama | Hex | Digunakan Untuk |
|------|-----|-----------------|
| Navy | `#132440` | Header, gradient, teks utama |
| Teal | `#016178` | Aksen, ikon aktif, tombol |
| Gold | `#F2BC45` | Badge mentor, highlight |
| White | `#FFFFFF` | Latar konten |

---

## 🔧 B. Gambaran Teknis

### Arsitektur yang Digunakan

Proyek ini saat ini menggunakan pola **Feature-First Architecture** (dikenal juga sebagai *Modular Architecture*). Setiap fitur berdiri sendiri dan diorganisir dalam folder terpisah.

> **Mengapa Feature-First?**
> Pendekatan ini memudahkan developer baru untuk langsung fokus ke satu fitur tanpa harus memahami seluruh codebase terlebih dahulu. Jika ada bug di fitur "Paket", cukup buka folder `features/paket/`.

Karena aplikasi ini masih di tahap awal dan belum menggunakan state management eksternal, pendekatan ini ringan dan dapat dikembangkan secara bertahap ke arah **MVVM (Model-View-ViewModel)** atau **Clean Architecture** seiring bertambahnya kompleksitas.

### Struktur Folder & Penjelasannya

```
nextgen_mobi/
├── lib/
│   ├── main.dart                    # Entry point: titik awal aplikasi berjalan
│   ├── features/                    # Semua fitur aplikasi dikelompokkan di sini
│   │   ├── splash/                  # Layar loading awal (5 detik, lalu ke Welcome)
│   │   ├── welcome/                 # Layar selamat datang + pilihan masuk/daftar
│   │   ├── login/                   # Form login (username/password + Google)
│   │   ├── register/                # Form pendaftaran akun baru
│   │   ├── home/                    # Dashboard utama peserta
│   │   │   └── widgets/             # Widget kecil yang dipakai di home
│   │   ├── paket/                   # Daftar & detail paket beasiswa
│   │   ├── mentor/                  # Layar chat dengan mentor (sisi peserta)
│   │   ├── penugasan/               # Daftar & detail tugas beasiswa
│   │   ├── kalender/                # Kalender jadwal mentoring & deadline
│   │   ├── notifikasi/              # Halaman notifikasi peserta
│   │   ├── profile/                 # Profil dan pengaturan akun
│   │   └── mentor_dashboard/        # Seluruh fitur untuk sisi MENTOR/ADMIN
│   │       ├── mentor_dashboard_screen.dart    # Dashboard utama mentor
│   │       ├── mentor_kelas_page.dart          # Daftar kelas yang diampu
│   │       ├── mentor_isi_kelas_page.dart      # Detail konten kelas
│   │       ├── mentor_list_peserta_page.dart   # Daftar peserta dalam kelas
│   │       ├── mentor_detail_peserta_page.dart # Detail progress satu peserta
│   │       ├── peserta_detail_page.dart        # Halaman detail peserta (dari dashboard)
│   │       ├── mentor_detail_tugas_page.dart   # Detail tugas yang dikumpulkan
│   │       ├── mentor_chat_list_page.dart      # Daftar percakapan mentor
│   │       ├── mentor_chat_room_page.dart      # Ruang chat dengan satu peserta
│   │       ├── mentor_kalender_page.dart       # Kalender jadwal mentor
│   │       └── mentor_notifikasi_screen.dart   # Notifikasi untuk mentor
│   └── widgets/                     # Widget global yang dipakai di banyak fitur
│       └── app_bottom_nav_bar.dart  # Bottom navigation bar yang reusable
├── assets/
│   ├── images/                      # Gambar: background, avatar, artikel, logo
│   └── fonts/                       # Font: Inter, Poppins, Montserrat
├── pubspec.yaml                     # Konfigurasi proyek + daftar dependencies
└── analysis_options.yaml            # Aturan linting (kualitas kode)
```

**Mengapa ada folder `mentor_dashboard` terpisah?**
Karena alur kerja mentor sangat berbeda dari peserta — mentor melihat daftar peserta, kelas, dan tugas yang dikumpulkan. Memisahkan ini membuat perubahan di satu sisi tidak mengganggu sisi lain.

**Mengapa ada `widgets/` di root `lib`?**
Widget seperti `AppBottomNavBar` digunakan oleh banyak fitur sekaligus. Menempatkannya di `lib/widgets/` mencegah duplikasi kode.

### Navigasi Antar Halaman

```
SplashScreen (5 detik)
    ↓ (auto)
WelcomeScreen
    ↓ (tap "Masuk")
LoginScreen
    ├── username == "admin"  →  MentorDashboardScreen
    └── username lainnya     →  HomeScreen
                                    ├── PaketDetailScreen
                                    ├── DetailPaketPage
                                    ├── MentorChatScreen
                                    └── NotifikasiScreen
```

### State Management

Saat ini aplikasi **belum menggunakan state management eksternal** (seperti Provider, Riverpod, atau Bloc). Semua state dikelola secara lokal menggunakan `StatefulWidget` bawaan Flutter.

> **Untuk kontributor baru:** Jika Anda menambahkan fitur yang membutuhkan data bersama antar halaman (misalnya status login pengguna), diskusikan dengan tim dulu sebelum memilih solusi state management agar konsisten.

### Dependencies Utama

| Package | Versi | Fungsi |
|---------|-------|--------|
| `flutter` | SDK | Framework utama aplikasi |
| `cupertino_icons` | ^1.0.8 | Ikon bergaya iOS |
| `flutter_lints` | ^5.0.0 | Memastikan kode mengikuti standar terbaik |

**Font Custom yang Digunakan:**
- **Inter** — Digunakan untuk teks body dan label form
- **Poppins** — Digunakan untuk judul, nama, dan elemen UI utama
- **Montserrat** — Tersedia sebagai alternatif (belum aktif digunakan secara luas)

---

## 🔄 C. Alur Data

### Kondisi Saat Ini: Data Statis (Hardcoded)

Saat ini, semua data yang ditampilkan di aplikasi adalah data yang **ditulis langsung di dalam kode** (hardcoded). Ini berarti:

- Nama pengguna "Arief Adhitya Ramadhan" dan universitas "IPB University" ditulis langsung di `home_page.dart`
- Daftar paket beasiswa ditulis langsung di `home_page.dart` sebagai variabel Dart
- Data peserta di dashboard mentor (`_peserta` list) ditulis di `mentor_dashboard_screen.dart`
- Checkpoint fase dan persyaratan di `detail_paket_page.dart` adalah list statis

**Contoh data statis yang ada saat ini:**
```dart
// Di mentor_dashboard_screen.dart
static const _peserta = [
  {'name': 'Arief Adhitya Ramadhan', 'paket': 'Beasiswa Unggulan', 'progress': 75},
  {'name': 'Daffa Ar-Rasyid', 'paket': 'BSI Scholarship', 'progress': 50},
];
```

### Diagram Alur — Saat Ini (Statis)

```
┌─────────────────────────────────────────────────────────┐
│                   ALUR DATA SAAT INI                    │
└─────────────────────────────────────────────────────────┘

  Widget/UI
     │
     │  1. Widget dibuild oleh Flutter
     │
     ▼
  Data Hardcoded
  (list, const, static variables di dalam file .dart)
     │
     │  2. Data langsung dirender tanpa perantara
     │
     ▼
  Tampilan di Layar
  (tidak ada request ke server)
```

### Kondisi Mendatang: Data Dinamis via API

Setelah integrasi API Laravel selesai, alur datanya akan menjadi:

```
┌─────────────────────────────────────────────────────────┐
│               ALUR DATA MENDATANG (API)                 │
└─────────────────────────────────────────────────────────┘

  Pengguna buka halaman
       │
       ▼
  Widget/UI
  (memanggil Service Layer)
       │
       │  1. UI meminta data
       ▼
  Service Layer
  (e.g., PaketService, UserService)
       │
       │  2. Service mengirim HTTP Request ke Laravel API
       ▼
  Laravel Backend API
  (memproses request, query database)
       │
       │  3. API mengembalikan JSON Response
       ▼
  Model/Entity
  (JSON dikonversi menjadi objek Dart)
  e.g., Paket.fromJson(json)
       │
       │  4. Model dikembalikan ke UI
       ▼
  Widget/UI diperbarui
  (setState atau state management)
       │
       ▼
  Tampilan di Layar
  (data dinamis dari database)
```

### Siklus Hidup Lengkap — Contoh Nyata

**Kasus: Pengguna membuka halaman "Paket Beasiswa"**

```
Langkah 1: UI Request
   PaketDetailScreen dipanggil
   └─► PaketService.getAll() dipanggil

Langkah 2: HTTP Request
   GET https://api.nalarin.id/api/paket
   Headers: { Authorization: Bearer <token> }

Langkah 3: API Response (JSON)
   {
     "data": [
       { "id": 1, "title": "Beasiswa Unggulan", "price": 49000, ... },
       { "id": 2, "title": "Beasiswa YAPI", "price": 19000, ... }
     ]
   }

Langkah 4: JSON → Model
   List<Paket> paketList = response.map(
     (json) => Paket.fromJson(json)
   ).toList();

Langkah 5: Model → UI
   setState(() { _paketList = paketList; });
   // Widget merender ulang dengan data baru
```

---

## 🔌 D. Persiapan Integrasi API

### Langkah 1 — Tambahkan Package HTTP

Tambahkan dependency berikut ke `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  http: ^1.2.0         # Untuk HTTP request
  shared_preferences: ^2.2.2  # Untuk menyimpan token login
```

Lalu jalankan:
```bash
flutter pub get
```

### Langkah 2 — Buat Struktur Folder Service & Model

Tambahkan folder berikut di dalam `lib/`:

```
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart      # Base URL dan endpoint
│   ├── services/
│   │   └── api_service.dart        # HTTP client reusable
│   └── models/                     # Model data global (User, etc.)
├── features/
│   ├── paket/
│   │   ├── models/
│   │   │   └── paket_model.dart    # Model data paket
│   │   ├── services/
│   │   │   └── paket_service.dart  # Logika API untuk paket
│   │   └── paket_detail_screen.dart
│   └── ... (fitur lainnya)
```

### Langkah 3 — Contoh Implementasi

**`lib/core/constants/api_constants.dart`**
```dart
class ApiConstants {
  // Gunakan IP lokal saat development, domain production saat deploy
  static const String baseUrl = 'https://api.nalarin.id/api';

  // Endpoints
  static const String login    = '$baseUrl/auth/login';
  static const String paket    = '$baseUrl/paket';
  static const String peserta  = '$baseUrl/peserta';
  static const String penugasan = '$baseUrl/penugasan';
  static const String mentor   = '$baseUrl/mentor';
}
```

**`lib/core/services/api_service.dart`**
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class ApiService {
  // Ambil token dari penyimpanan lokal
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Header standar dengan Authorization
  Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET request
  Future<Map<String, dynamic>> get(String url) async {
    final response = await http.get(
      Uri.parse(url),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }

  // POST request
  Future<Map<String, dynamic>> post(
      String url, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse(url),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // Proses response dan tangani error
  Map<String, dynamic> _handleResponse(http.Response response) {
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    } else if (response.statusCode == 401) {
      throw Exception('Sesi habis. Silakan login kembali.');
    } else if (response.statusCode == 422) {
      throw Exception('Data tidak valid: ${decoded['message']}');
    } else if (response.statusCode >= 500) {
      throw Exception('Terjadi kesalahan pada server. Coba lagi nanti.');
    } else {
      throw Exception(decoded['message'] ?? 'Terjadi kesalahan tidak dikenal.');
    }
  }
}
```

**`lib/features/paket/models/paket_model.dart`**
```dart
class Paket {
  final int id;
  final String title;
  final String deadline;
  final int price;
  final int oldPrice;
  final List<String> features;
  final List<Map<String, String>> checkpoints;
  final List<String> persyaratan;

  Paket({
    required this.id,
    required this.title,
    required this.deadline,
    required this.price,
    required this.oldPrice,
    required this.features,
    required this.checkpoints,
    required this.persyaratan,
  });

  // Konversi dari JSON (response API) ke objek Dart
  factory Paket.fromJson(Map<String, dynamic> json) {
    return Paket(
      id          : json['id'] as int,
      title       : json['title'] as String,
      deadline    : json['deadline'] as String,
      price       : json['price'] as int,
      oldPrice    : json['old_price'] as int,
      features    : List<String>.from(json['features'] ?? []),
      checkpoints : List<Map<String, String>>.from(json['checkpoints'] ?? []),
      persyaratan : List<String>.from(json['persyaratan'] ?? []),
    );
  }

  // Konversi dari objek Dart ke JSON (untuk kirim ke API)
  Map<String, dynamic> toJson() => {
    'id'          : id,
    'title'       : title,
    'deadline'    : deadline,
    'price'       : price,
    'old_price'   : oldPrice,
    'features'    : features,
    'checkpoints' : checkpoints,
    'persyaratan' : persyaratan,
  };
}
```

**`lib/features/paket/services/paket_service.dart`**
```dart
import '../../../core/services/api_service.dart';
import '../../../core/constants/api_constants.dart';
import '../models/paket_model.dart';

class PaketService {
  final ApiService _api = ApiService();

  // Ambil semua paket dari API
  Future<List<Paket>> getAll() async {
    final response = await _api.get(ApiConstants.paket);
    final List data = response['data'] as List;
    return data.map((json) => Paket.fromJson(json)).toList();
  }

  // Ambil detail satu paket berdasarkan ID
  Future<Paket> getById(int id) async {
    final response = await _api.get('${ApiConstants.paket}/$id');
    return Paket.fromJson(response['data']);
  }
}
```

### Langkah 4 — Cara Mengganti Data Statis di Widget

**Sebelum (data statis):**
```dart
// Di home_page.dart — SEBELUM
GestureDetector(
  onTap: () => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const DetailPaketPage(
        title: 'Beasiswa Unggulan',
        deadline: 'Ditutup 03 Juni 2026',
        price: 'Rp 49.000',
        oldPrice: 'Rp 99.000',
        features: ['Akses full dokumen', '1 on 1 Mentoring'],
      ))),
```

**Sesudah (data dinamis dari API):**
```dart
// Di home_page.dart — SESUDAH (dengan FutureBuilder)
FutureBuilder<List<Paket>>(
  future: PaketService().getAll(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator(); // loading
    }
    if (snapshot.hasError) {
      return Text('Gagal memuat data: ${snapshot.error}');
    }
    final paketList = snapshot.data!;
    return ListView.builder(
      itemCount: paketList.length,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => DetailPaketPage(
              paket: paketList[i],
            ))),
        child: _buildPaketCard(sx, sy, paketList[i]),
      ),
    );
  },
)
```

### Strategi Penanganan Error

| Jenis Error | Kode HTTP | Cara Menangani |
|-------------|-----------|----------------|
| Token kadaluarsa | 401 | Arahkan ulang ke LoginScreen |
| Data tidak valid | 422 | Tampilkan pesan validasi dari server |
| Server bermasalah | 500 | Tampilkan snackbar "Coba lagi nanti" |
| Tidak ada internet | — | Tangkap `SocketException`, tampilkan pesan offline |

```dart
// Contoh penggunaan di Widget dengan penanganan error lengkap
try {
  final paketList = await PaketService().getAll();
  setState(() => _paketList = paketList);
} on Exception catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.toString())),
  );
}
```

---

## ⚙️ E. Panduan Setup (Langkah demi Langkah)

### Prasyarat

Sebelum mulai, pastikan perangkat Anda memiliki:

| Software | Versi Minimum | Cara Cek |
|----------|--------------|----------|
| Flutter SDK | 3.x (Dart ≥ 3.8.1) | `flutter --version` |
| Dart | Sudah termasuk Flutter | — |
| Android Studio / VS Code | Versi terbaru | — |
| Git | Versi terbaru | `git --version` |
| Emulator / Device | Android 6+ / iOS 13+ | — |

### Instalasi

**Langkah 1: Clone repositori**
```bash
git clone https://github.com/[nama-organisasi]/nextgen_mobi.git
cd nextgen_mobi
```

**Langkah 2: Pastikan Flutter terinstall dengan benar**
```bash
flutter doctor
# Semua item harus menunjukkan tanda ✓ (centang hijau)
```

**Langkah 3: Install semua dependencies**
```bash
flutter pub get
```

**Langkah 4: Verifikasi assets tersedia**
```bash
# Pastikan folder berikut ada dan berisi file:
# assets/images/   ← gambar background, avatar, logo, artikel
# assets/fonts/    ← folder Inter/, Poppins/, Montserrat/
```

**Langkah 5: Jalankan aplikasi**
```bash
# Jalankan di Android/iOS emulator atau perangkat fisik
flutter run

# Untuk memilih device tertentu:
flutter run -d <device-id>

# Melihat daftar device yang terhubung:
flutter devices
```

### Konfigurasi Environment (Mendatang)

Setelah integrasi API, buat file `.env` atau `lib/core/config/env.dart`:
```dart
// JANGAN commit file ini ke Git!
class Env {
  static const String apiBaseUrl = 'https://api.nalarin.id/api';
  static const String googleClientId = 'YOUR_CLIENT_ID';
}
```

> ⚠️ **Tambahkan `lib/core/config/env.dart` ke `.gitignore`** agar kredensial tidak bocor ke repositori publik.

### Error Umum & Solusinya

| Error | Penyebab | Solusi |
|-------|----------|--------|
| `Unable to find assets` | File gambar/font tidak ada | Periksa folder `assets/` dan pastikan path di `pubspec.yaml` benar |
| `Dart SDK version not found` | Flutter SDK lama | Jalankan `flutter upgrade` |
| `flutter pub get failed` | Koneksi internet bermasalah | Cek koneksi, coba kembali |
| Emulator tidak muncul | AVD belum dibuat | Buka Android Studio → Virtual Device Manager → Buat AVD baru |
| Build gagal di iOS | Xcode tidak terinstall | Install Xcode dari Mac App Store |
| `FileSystemException: assets` | Path font salah | Sesuaikan nama folder font di `pubspec.yaml` |

---

## 🤝 F. Panduan Kontribusi

### Cara Developer Baru Mendekati Proyek Ini

1. **Baca dokumentasi ini dulu** sampai selesai (±30 menit)
2. **Jalankan aplikasi** dan eksplorasi semua fitur secara manual
3. **Baca file `main.dart`** untuk memahami titik awal aplikasi
4. **Pilih satu fitur** dari `lib/features/` dan baca kodenya
5. **Tanyakan ke tim** sebelum membuat perubahan besar

### Standar Penamaan (Naming Convention)

#### File Dart
```
✅ BENAR:
home_page.dart
mentor_dashboard_screen.dart
paket_model.dart
api_service.dart

❌ SALAH:
HomePage.dart
mentordashboard.dart
PaketModel.dart
```

#### Kelas dan Widget
```dart
✅ BENAR (PascalCase):
class DetailPaketPage extends StatelessWidget {}
class PaketService {}
class PaketModel {}

❌ SALAH:
class detail_paket_page extends StatelessWidget {}
class paketService {}
```

#### Variabel dan Fungsi
```dart
✅ BENAR (camelCase):
String userName = 'Arief';
int totalPeserta = 10;
void fetchPaketList() {}

❌ SALAH:
String user_name = 'Arief';
int total_peserta = 10;
void FetchPaketList() {}
```

#### Konstanta
```dart
✅ BENAR:
static const Color _navy = Color(0xFF132440);  // private
static const String baseUrl = 'https://...';    // public

❌ SALAH:
static const Color Navy = Color(0xFF132440);
static const String BASE_URL = 'https://...';  // jangan ALL_CAPS
```

### Do's and Don'ts

#### ✅ Yang Harus Dilakukan
- Selalu buat branch baru sebelum coding (`git checkout -b feat/nama-fitur`)
- Tulis komentar di kode yang kompleks atau tidak jelas
- Pastikan `flutter analyze` tidak menampilkan error sebelum push
- Gunakan widget reusable dari `lib/widgets/` jika tersedia
- Ikuti pola pixel-perfect dengan fungsi `sx()` dan `sy()` yang sudah ada
- Pecah widget besar menjadi method/widget kecil (target: satu method < 50 baris)

#### ❌ Yang Tidak Boleh Dilakukan
- Jangan hardcode nilai pixel (selalu gunakan `sx()` / `sy()`)
- Jangan commit langsung ke branch `main` atau `develop`
- Jangan hapus komentar Figma node yang ada di kode
- Jangan import package eksternal tanpa diskusi dengan tim
- Jangan meninggalkan `print()` di kode produksi (gunakan `debugPrint()`)
- Jangan copy-paste kode yang sama lebih dari 2 kali (buat widget reusable)

### Strategi Branching (Git)

```
main
│   (kode yang sudah stable dan di-release)
│
├── develop
│   │   (integrasi semua fitur yang sudah selesai)
│   │
│   ├── feat/paket-api-integration
│   ├── feat/login-api-integration
│   ├── fix/bottom-nav-crash
│   └── chore/update-dependencies
```

**Format nama branch:**
```
feat/nama-fitur          ← Fitur baru
fix/nama-bug             ← Perbaikan bug
refactor/nama-komponen   ← Refactoring kode
chore/nama-pekerjaan     ← Update dependencies, konfigurasi, dll.
docs/nama-dokumentasi    ← Perubahan dokumentasi saja
```

**Format commit message:**
```
feat: tambah halaman detail peserta di mentor dashboard
fix: perbaiki navigasi tombol kembali di PaketDetailScreen
refactor: ekstrak _buildProfileCard menjadi widget terpisah
docs: perbarui panduan setup di README
chore: update flutter_lints ke versi 5.0.0
```

### Proses Pull Request (PR)

1. Push branch ke remote: `git push origin feat/nama-fitur`
2. Buat PR ke branch `develop` (bukan `main`)
3. Isi deskripsi PR: apa yang berubah dan mengapa
4. Sertakan screenshot jika ada perubahan UI
5. Minta minimal 1 reviewer sebelum merge

---

## 🧠 BONUS 1: Mental Model — Cara Berpikir Tentang Aplikasi Ini

### Bayangkan Aplikasinya Seperti Ini

```
┌──────────────────────────────────────────────────────────────┐
│                    NALARIN APP                               │
│                                                              │
│  ┌──────────────┐    ┌────────────────────────────────────┐  │
│  │  PINTU MASUK │    │         AREA PESERTA               │  │
│  │              │    │                                    │  │
│  │  SplashScreen│───▶│  Home → Paket → Mentor → Tugas    │  │
│  │  Welcome     │    │         └────────────────────┐     │  │
│  │  Login       │    │                              │     │  │
│  └──────────────┘    └──────────────────────────────│─────┘  │
│         │                                           │        │
│         │ (jika admin)                              │        │
│         ▼                                           ▼        │
│  ┌──────────────────────────────────────────────────────┐    │
│  │                 AREA MENTOR/ADMIN                     │    │
│  │                                                      │    │
│  │  Dashboard → Kelas → Peserta → Tugas → Chat          │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐    │
│  │              SHARED COMPONENTS                        │    │
│  │   AppBottomNavBar  |  Fonts  |  Color Constants       │    │
│  └──────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────┘
```

### Konsep Penting yang Harus Dipahami

**1. Dua Jenis Pengguna, Satu Aplikasi**  
Aplikasi ini melayani dua jenis pengguna yang berbeda dengan antarmuka yang berbeda:
- **Peserta** → Masuk dengan username biasa → Melihat `HomeScreen`
- **Mentor/Admin** → Masuk dengan username `"admin"` → Melihat `MentorDashboardScreen`

Logika ini ada di `login_screen.dart`:
```dart
final destination = username == 'admin'
    ? const MentorDashboardScreen()
    : const HomeScreen();
```
> Nantinya, ini akan diganti dengan role-based authentication dari API.

**2. Sistem Ukuran Piksel Responsif**  
Karena desain dibuat untuk layar 402×874 piksel (Figma), setiap ukuran dikonversi relatif terhadap ukuran layar pengguna menggunakan dua fungsi:
```dart
double sx(double v) => v / 402 * screenW;  // skala horizontal
double sy(double v) => v / 874 * screenH;  // skala vertikal
```
Fungsi ini ada di hampir semua halaman dan **tidak boleh dihapus**.

**3. Widget sebagai Lego**  
Flutter bekerja dengan cara menyusun widget seperti balok lego. Aplikasi ini menggunakan pola `Stack + Positioned` untuk menempatkan elemen secara presisi sesuai Figma. Ini terlihat verbose tetapi menghasilkan tampilan yang identik dengan desain.

**4. Navigasi dengan `Navigator.push`**  
Semua perpindahan halaman menggunakan `Navigator.push` dan `Navigator.pop`. Tidak ada router eksternal yang digunakan saat ini. Ini sederhana namun cukup untuk ukuran proyek sekarang.

---

## ⚠️ BONUS 2: Kesalahan Umum untuk Developer Baru

### Kesalahan 1 — Hardcode Ukuran Piksel

```dart
// ❌ SALAH — tidak responsif
Container(width: 160, height: 51)

// ✅ BENAR — menggunakan fungsi skala
Container(width: sx(160), height: sy(51))
```

**Mengapa ini penting?** Tanpa skala, aplikasi akan tampak rusak di HP dengan ukuran layar berbeda.

---

### Kesalahan 2 — Membuat Widget Terlalu Besar

```dart
// ❌ SALAH — satu method membangun seluruh halaman
Widget build(BuildContext context) {
  return Stack(
    children: [
      // 500+ baris kode tidak terstruktur di sini
    ],
  );
}

// ✅ BENAR — dipecah menjadi method yang lebih kecil
Widget build(BuildContext context) {
  return Stack(
    children: [
      _buildHeader(sx, sy),
      _buildProfileCard(sx, sy),
      _buildPaketSection(sx, sy),
    ],
  );
}
```

---

### Kesalahan 3 — Lupa Dispose Controller

```dart
// ❌ SALAH — memory leak!
class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  // Tidak ada dispose!
}

// ✅ BENAR — selalu dispose controller
@override
void dispose() {
  _usernameController.dispose();
  super.dispose();
}
```

---

### Kesalahan 4 — Tidak Menggunakan `const` di Widget Statis

```dart
// ❌ SALAH — diinstansiasi ulang setiap build
Text('Paket Beasiswa')
Icon(Icons.school_outlined)

// ✅ BENAR — lebih efisien
const Text('Paket Beasiswa')
const Icon(Icons.school_outlined)
```

---

### Kesalahan 5 — Commit Langsung ke Main

```bash
# ❌ SALAH
git checkout main
git add .
git commit -m "tambah fitur"
git push

# ✅ BENAR
git checkout -b feat/nama-fitur
git add .
git commit -m "feat: tambah fitur nama-fitur"
git push origin feat/nama-fitur
# Lalu buat Pull Request
```

---

### Kesalahan 6 — Tidak Menangani Error pada Future

```dart
// ❌ SALAH — crash jika gagal
final data = await PaketService().getAll();

// ✅ BENAR — tangani error dengan baik
try {
  final data = await PaketService().getAll();
  setState(() => _data = data);
} catch (e) {
  setState(() => _errorMessage = e.toString());
}
```

---

### Kesalahan 7 — Import yang Tidak Perlu

```dart
// ❌ SALAH — import tidak dipakai membuat kode kotor
import 'package:flutter/material.dart';
import '../mentor/mentor_chat_screen.dart';  // tidak dipakai
import '../paket/detail_paket_page.dart';    // tidak dipakai

// ✅ BENAR — hanya import yang dibutuhkan
import 'package:flutter/material.dart';
import '../paket/detail_paket_page.dart';
```

> **Tips:** Jalankan `flutter analyze` sebelum push. Ini akan mendeteksi import yang tidak terpakai dan masalah lainnya secara otomatis.

---

## 📞 Kontak & Eskalasi

| Pertanyaan | Tujukan Ke |
|-----------|------------|
| Desain UI / Figma | Tim Design |
| Logika bisnis & fitur | Product Manager / Tech Lead |
| Bug & error teknis | Developer Senior / Code Review |
| Akses repositori | Tech Lead / DevOps |

---

*Dokumentasi ini dibuat secara otomatis berdasarkan analisis kode dan akan diperbarui seiring perkembangan proyek. Jika ada yang tidak akurat, silakan ajukan PR atau hubungi Tech Lead.*
