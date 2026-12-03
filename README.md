# abot & abot_chat

Fork dari [bayusetiaji/abot](https://github.com/bayusetiaji/abot) yang menambahkan klien chatbot Flutter (`abot_chat/`) di atas backend tanya jawab PHP asli dari dosen (`index.php`, `funcs.php`, `data.json`, `test.php`) tanpa mengubah kode server.

---

## Pratinjau UI

<p align="center">
  <img src="screenshots/welcome.png" width="18%" alt="Halaman awal" />
  <img src="screenshots/chat.png" width="18%" alt="Chat mode gelap" />
  <img src="screenshots/chat-light.png" width="18%" alt="Chat mode terang" />
  <img src="screenshots/settings.png" width="18%" alt="Bottom sheet pengaturan" />
  <img src="screenshots/dialog.png" width="18%" alt="Dialog hapus percakapan" />
</p>

---

## Struktur Proyek

| Path | Peran | Keterangan |
|---|---|---|
| `index.php`, `funcs.php`, `data.json`, `test.php` | Backend PHP | Endpoint HTTP GET JSON, pencocokan kemiripan teks (`similar_text()`), basis pengetahuan, dan skrip uji CLI asli dari upstream `bayusetiaji/abot`. |
| `abot_chat/` | Klien Flutter | Aplikasi Flutter berlapis dengan integrasi HTTP GET, pengaturan server dan tema secara langsung, serta unit dan widget test. |
| `screenshots/` | Pratinjau UI | Tangkapan layar ukuran HP (`412x915 @ 2.0x`) untuk tampilan utama, chat, pengaturan, dan dialog konfirmasi. |

---

## Cara Menjalankan

### 1. Jalankan backend PHP (dari root repositori)

```bash
php -S 0.0.0.0:8000
```

Atau uji logika basis pengetahuan lewat CLI tanpa HTTP server:

```bash
php test.php
```

### 2. Jalankan aplikasi Flutter

```bash
cd abot_chat
flutter pub get --offline
flutter run
```

### 3. Verifikasi analisis statis dan pengujian

```bash
cd abot_chat
flutter analyze
flutter test
```

---

## API Server PHP (`index.php`)

Server menerima permintaan `GET index.php?key=<apiKey>&input=<pertanyaan>` dan mengembalikan JSON UTF-8 dengan field `timestamp`, `message`, `input`, dan `response`.

| Kondisi | HTTP | `message` |
|---|---|---|
| Permintaan valid | 200 | `OK` |
| Parameter `key` atau `input` kosong | 400 | `Missing required parameters: 'key' and 'input'.` |
| API key tidak cocok | 401 | `API Key is not valid.` |
| Method HTTP bukan `GET` | 405 | `Method not allowed. Use GET.` |
| Gagal memuat `data.json` | 500 | `Failed to load knowledge base.` |

---

## Konfigurasi Bawaan Klien Flutter

| Pengaturan | Nilai Bawaan | Keterangan |
|---|---|---|
| Endpoint (Desktop / Web) | `http://localhost:8000/index.php` | Dipilih otomatis saat berjalan di desktop maupun web. |
| Endpoint (Emulator Android) | `http://10.0.2.2:8000/index.php` | Mengarah ke loopback host dari dalam emulator Android. |
| API Key | `qna-st407` | Sesuai `$_API_KEY` di `index.php` dan dapat diubah di Pengaturan. |
| Palet Warna | `Sage` (`#437F3F`) | Dapat diganti langsung di Pengaturan (`Sage`, `Violet`, `Biru`, `Terakota`, `Amber`). |

---

## Dokumentasi Lanjutan

Baca [abot_chat/README.md](abot_chat/README.md) untuk panduan teknis klien Flutter, atau buka [abot_chat/Documentation/00-INDEX](abot_chat/Documentation/00-INDEX) untuk detail arsitektur, kontrak API, dan pemecahan masalah.
