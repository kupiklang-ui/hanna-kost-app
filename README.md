# Hanna Kost Pontianak

Aplikasi manajemen dan pemesanan kost multi-platform (**Flutter Web & Android APK**) untuk **Hanna Kost** (Gg. Usaha Maju 9b, Pontianak Selatan), terintegrasi dengan REST API CodeIgniter 4 + MySQL (Laragon).

## Fitur Utama
- **Mode Tamu (Tanpa Login):** Jelajahi beranda, daftar & detail kamar, pengumuman/peraturan kost, dan lokasi Google Maps interaktif.
- **Penyewa:** Login/Daftar (termasuk Google OAuth 2.0 & Auto-Login), pemesanan kamar, upload bukti pembayaran, pelacakan status 6 langkah real-time di *Kamar Saya*, pengingat jatuh tempo, WhatsApp 1-klik, dan tiket keluhan fasilitas.
- **Pemilik / Admin:** Dashboard KPI real-time, verifikasi pendaftaran & pembayaran dengan sinkronisasi status kamar otomatis, kelola kamar/banner/Maps, kelola pengumuman & keluhan, serta laporan keuangan.

## Menjalankan Aplikasi (Web)
```powershell
cd kost_hanna_app
flutter pub get
flutter run -d chrome --web-port=5000
```
