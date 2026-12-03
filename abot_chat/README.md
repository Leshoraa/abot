# abot_chat

Klien chat Flutter untuk backend tanya jawab PHP `abot`. Aplikasi terhubung ke `../index.php` melalui permintaan HTTP GET JSON tanpa mengubah kode server.

---

## Tangkapan Layar

<p align="center">
  <img src="../screenshots/welcome.png" width="18%" alt="Halaman awal" />
  <img src="../screenshots/chat.png" width="18%" alt="Chat mode gelap" />
  <img src="../screenshots/chat-light.png" width="18%" alt="Chat mode terang" />
  <img src="../screenshots/settings.png" width="18%" alt="Bottom sheet pengaturan" />
  <img src="../screenshots/dialog.png" width="18%" alt="Dialog hapus percakapan" />
</p>

---

## Arsitektur

Kode sumber dipisahkan menjadi tiga lapisan agar logika jaringan, model domain, dan tampilan antarmuka tetap terisolasi.

| Lapisan | Direktori | Tanggung Jawab |
|---|---|---|
| Data | `lib/data/` | `AbotApiService` membungkus permintaan GET `package:http` dan mengurai respons atau pesan error JSON menjadi `AbotApiException`. `ChatRepository` memetakan balasan ke objek `ChatMessage`. |
| Domain | `lib/domain/` | Model immutable `ChatMessage` dan `AppSettings` untuk asal pesan, input ulang saat gagal, preset endpoint, mode tema, dan palet warna. |
| Presentasi | `lib/ui/` | `ChatViewModel` (`ChangeNotifier`) mengelola pengiriman, coba lagi, hapus chat, tes koneksi, serta pembaruan tema pada seluruh widget dan `AppTheme`. |

---

## Prasyarat

Aplikasi membutuhkan **Flutter 3.47.6+** (`Dart 3.13.5+`) dan **PHP CLI** (atau Apache/XAMPP lokal) untuk menjalankan `../index.php`. Izin `INTERNET` dan traffic HTTP lokal (`usesCleartextTraffic`) sudah dikonfigurasi di `android/app/src/main/AndroidManifest.xml`.

---

## Penggunaan

Jalankan server backend PHP dari folder root repositori (`..`):

```bash
cd ..
php -S 0.0.0.0:8000
```

Ambil dependensi cache lokal dan jalankan aplikasi Flutter:

```bash
cd abot_chat
flutter pub get --offline
flutter run
```

Jalankan analisis statis, pengujian unit/widget, atau buat ulang tangkapan layar `412x915 (@2.0x)` ke `../screenshots/`:

```bash
flutter analyze
flutter test
flutter test tool/generate_screenshots_test.dart
```

> **Catatan:** Pada lingkungan yang menyetel variabel proxy (`HTTP_PROXY` atau `http_proxy`) tanpa `NO_PROXY`, `flutter test` dapat gagal melakukan handshake WebSocket lokal ke `127.0.0.1`. Hapus sementara variabel proxy tersebut sebelum menjalankan `flutter test`.

---

## Konfigurasi

Seluruh opsi koneksi dan tampilan dapat diubah langsung saat aplikasi berjalan melalui bottom sheet **Pengaturan**.

| Opsi | Bawaan | Pilihan Tersedia |
|---|---|---|
| URL API | `http://localhost:8000/index.php` (Desktop/Web) / `http://10.0.2.2:8000/index.php` (Android) | `Desktop / Web`, `Emulator Android`, `XAMPP / Apache`, atau `URL Kustom` |
| API Key | `qna-st407` | Kolom teks dengan tombol tampilkan/sembunyikan |
| Mode Tema | `Sistem` | `Sistem`, `Terang`, `Gelap` |
| Palet Warna | `Sage` (`#437F3F`) | `Sage`, `Violet`, `Biru`, `Terakota`, `Amber` |

---

## Berkas Penting

| Path | Fungsi |
|---|---|
| `pubspec.yaml` | Daftar dependensi aplikasi (`http ^1.6.0`) |
| `lib/main.dart` | Inisialisasi dependensi dan widget akar `AbotChatApp` |
| `lib/data/services/abot_api_service.dart` | Klien HTTP GET dan pengurai error untuk `index.php` |
| `lib/data/repositories/chat_repository.dart` | Pemetaan domain dan pengecekan koneksi server |
| `lib/domain/models/app_settings.dart` | Endpoint bawaan, API key, dan daftar palet warna |
| `lib/ui/core/theme/app_theme.dart` | Konfigurasi `ThemeData` terang/gelap dan `ColorScheme.fromSeed` |
| `lib/ui/core/theme/m3_shapes.dart` | Skala jarak dan helper `ShapeBorder` kustom |
| `lib/ui/features/chat/` | `ChatViewModel`, `ChatScreen`, dan komponen widget chat |
| `test/` | Pengujian unit layanan API dan pengujian widget |
| `Documentation/00-INDEX` | Indeks dokumentasi arsitektur, kontrak API, dan pemecahan masalah |
