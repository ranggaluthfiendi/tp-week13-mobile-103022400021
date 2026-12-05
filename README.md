# TP Mobile Week 13 - Firebase

Flutter sederhana, hanya **Create dan Read real-time** sesuai gambar tugas.
UI mengikuti contoh: latar abu kebiruan, kartu putih, avatar biru, tombol +, dan form bottom sheet. Tidak memakai GetX, Provider, atau arsitektur tambahan.

## File yang dipelajari

- `lib/main.dart`: tema dan inisialisasi Firebase Android.
- `lib/controllers/user_controller.dart`: class UserController, method `StreamUsers()` dan `createUsers()`.
- `lib/pages/users_page.dart`: StreamBuilder, kondisi loading/error/kosong, kartu daftar user.
- `lib/widgets/add_user_sheet.dart`: form nama/deskripsi, validasi, simpan, dan penanganan error.

## Referensi modul

MODUL PRAKTIKUM PPB, Modul 14, halaman cetak 125-137 (halaman PDF 137-149): integrasi CLI, Firebase.initializeApp, collection, add, snapshots, dan StreamBuilder. Modul menjelaskan CRUD lengkap; tugas ini hanya meminta Create dan Read sehingga update/delete tidak ditambahkan. Field memakai name/description sesuai gambar tugas, bukan age seperti contoh modul.

## 1. Buat project Firebase sendiri

1. Buka https://console.firebase.google.com/ dan masuk akun Google.
2. Klik **Create a project / Buat project**.
3. Isi nama, misalnya `tp-week13-mobile-103022400021`.
4. Jika muncul pilihan Gemini atau Google Analytics, boleh nonaktifkan untuk praktikum.
5. Klik **Create project**, tunggu selesai, lalu **Continue**.

## 2. Buat database Cloud Firestore

1. Di project tadi buka **Build > Firestore Database**. Pilih Firestore, bukan Realtime Database.
2. Klik **Create database**.
3. Jika ada pilihan edisi, pilih **Standard**. Gunakan database ID `(default)`.
4. Pilih lokasi Jakarta (`asia-southeast2`) jika tersedia. Pilih lokasi dengan teliti karena lokasi database tidak dapat diganti langsung.
5. Pilih **Start in test mode** sesuai modul untuk latihan. Mode ini memberi akses publik sementara; gunakan data dummy, bukan data pribadi.
6. Klik **Create / Enable**. Tunggu sampai tab **Data** muncul.

Belum perlu membuat collection manual. Saat aplikasi berhasil menyimpan data pertama, collection `users` dan document dengan ID otomatis akan dibuat.

Struktur datanya:

```
users
  <ID otomatis>
    name: string
    description: string
    createdAt: timestamp
```

Untuk mencoba data awal manual: **Start collection > users > Next > Auto-ID**, tambahkan `name` (string), `description` (string), dan `createdAt` (timestamp, isi waktu sekarang), lalu Save. Ketiga field harus ada; query aplikasi mengurutkan berdasarkan createdAt.

## 3. Hubungkan Flutter ke Firebase (kamu jalankan sendiri)

Buka terminal PowerShell pada folder yang berisi pubspec.yaml:

```powershell
cd 'D:\Workspace\Task\Telkom University\Semester 5\TP\Mobile\week13\flutter_application_1'
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --platforms=android
```

- `firebase login` membuka browser. Pilih akun yang dipakai membuat project.
- Pada configure, pilih project Firebase tadi lalu Enter.
- Jika ditanya package Android, gunakan `com.example.flutter_application_1` sesuai android/app/build.gradle.kts.
- Perintah `dart pub global run ...` digunakan supaya tidak bergantung pada PATH flutterfire.
- Package firebase_core dan cloud_firestore sudah ditambahkan; tidak perlu menambahkan ulang.
- Perhatikan koreksi ketik modul: login yang benar `firebase login`, dan file hasil generate bernama `firebase_options.dart`.

### Pemeriksaan konfigurasi Android

Setelah configure, pastikan `lib/firebase_options.dart` terbuat dan periksa `android/app/google-services.json`. Jika JSON belum ada:

1. Firebase Console > ikon gear > **Project settings > General > Your apps**.
2. Buka app Android dengan package `com.example.flutter_application_1`. Jika belum ada, klik **Add app > Android**, isi package tersebut lalu Register app. SHA-1 tidak diperlukan untuk Firestore ini.
3. Download **google-services.json**.
4. Letakkan tepat di `android/app/google-services.json`.
5. Periksa plugin Gradle berikut. Tambahkan hanya jika belum ada; jangan menimpa konfigurasi Gradle lainnya.

Pada blok plugins di `android/settings.gradle.kts`:

```kotlin
id("com.google.gms.google-services") version "4.6.0" apply false
```

Pada blok plugins di `android/app/build.gradle.kts`:

```kotlin
id("com.google.gms.google-services")
```

Aplikasi sekarang memakai `Firebase.initializeApp()` yang membaca konfigurasi Android native. Agar persis seperti pola opsi dalam modul, setelah file hasil configure ada, tambahkan import ini di main.dart:

```dart
import 'firebase_options.dart';
```

Lalu ganti baris inisialisasi menjadi:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

Jangan menyalin API key atau project ID contoh. Gunakan file hasil configure project kamu.

## 4. Jalankan di emulator / HP Android

```powershell
flutter pub get
flutter emulators --launch Medium_Phone
flutter devices
flutter run -d emulator-5554
```

Jika emulator sudah menyala, lewati perintah launch. Jika ID berbeda, gunakan ID Android dari flutter devices. Untuk HP asli, aktifkan Developer options dan USB debugging, sambungkan USB, setujui dialog izin, lalu gunakan ID HP.

**Jangan gunakan Chrome/web untuk pengumpulan tugas.** Sesudah mengubah konfigurasi Firebase, stop aplikasi lalu jalankan ulang penuh; hot reload saja tidak cukup.

## 5. Coba Create dan Read

1. Jika Firebase belum terkonfigurasi, aplikasi menampilkan `Hubungkan Firebase dulu`.
2. Setelah koneksi siap dan collection kosong, muncul `Belum ada data`.
3. Tekan **+**. Isi nama dan deskripsi, lalu **Simpan**.
4. Kartu user muncul otomatis lewat StreamBuilder, tanpa refresh.
5. Firebase Console > Firestore Database > Data > users: pastikan data tersimpan.
6. Tambahkan user kedua dari aplikasi. Bisa juga mengubah deskripsi data dummy dari console untuk melihat pembaruan real-time di aplikasi.
7. Screenshot kondisi kosong, form, daftar, dan document Firestore untuk bukti tugas.

Jika `permission-denied`, cek tab **Rules** dan tanggal kedaluwarsa test mode. Jika masih di test mode aktif, rule biasanya sudah membolehkan akses sementara. Jangan mengubahnya menjadi akses publik permanen. Database ini untuk praktikum data dummy; pengamanan aplikasi publik memerlukan autentikasi dan rules tersendiri.

Jika form tertahan pada status menyimpan, periksa internet emulator. Firestore dapat menunggu konfirmasi server saat offline; jangan menekan Back atau mengirim berulang. Jika gagal, input tetap ada agar bisa dicoba lagi.

## 6. Upload ke GitHub

Repo tujuan: https://github.com/ranggaluthfiendi/tp-week13-mobile-103022400021

Dari folder project, setelah konfigurasi dan uji selesai:

```powershell
git status
git add .
git commit -m "Add Firebase create and realtime users UI"
git push -u origin main
```

Jika diminta login, login GitHub melalui browser/Git Credential Manager. Jika memakai gh dan token lama tidak valid, jalankan `gh auth login`. Jangan upload service-account JSON, private key, atau token login.

## Verifikasi lokal

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

Test memakai Firestore tiruan untuk memeriksa create/read, validasi form, dan tampilan. Test bukan bukti koneksi ke project Firebase asli. PNG pada `test/previews` adalah render widget test dengan data dummy, bukan screenshot database asli.

Dokumentasi resmi: https://firebase.google.com/docs/flutter/setup

