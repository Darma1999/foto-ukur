# Perintah untuk Claude in Chrome: cek Google Cloud "Scan and Measure Capture"

Salin semua teks di dalam kotak di bawah, lalu tempel ke Claude in Chrome (sudah login ke akun Google pemilik project).

```
Tolong periksa dan perbaiki pengaturan Google Cloud untuk aplikasi Android saya "Scan and Measure Capture".
Kerjakan di console.cloud.google.com. Jangan hapus apa pun tanpa bertanya dulu, dan jangan ubah project lain.

Data aplikasi:
- Nomor project: 85272002735 (project tempat client ID 85272002735-si1ql8oqg4fd8r2ltj8rvi8hor1k559h.apps.googleusercontent.com dibuat)
- Package name Android: com.darma.fotoukur
- SHA-1 sertifikat: 14:9C:CF:F6:BC:C9:88:8A:03:15:A8:97:7E:D5:DE:96:31:AD:F8:80
- Izin yang diminta aplikasi: https://www.googleapis.com/auth/drive.file, userinfo.email, userinfo.profile

Langkah:
1. Buka https://console.cloud.google.com/home/dashboard?project=85272002735 dan catat nama/ID project-nya.
2. Google Drive API: buka https://console.cloud.google.com/apis/library/drive.googleapis.com?project=85272002735
   Kalau belum "Enabled", klik Enable.
3. Layar persetujuan OAuth (Google Auth Platform): buka https://console.cloud.google.com/auth/overview?project=85272002735
   - Kalau belum dikonfigurasi, buat: nama aplikasi "Scan and Measure Capture", email dukungan = email akun saya, Audience = External, email kontak developer = email akun saya.
   - Buka bagian Audience (https://console.cloud.google.com/auth/audience?project=85272002735).
     Kalau status "Testing", pastikan email akun Google yang dipakai di HP saya ada di daftar "Test users" (tambahkan kalau belum).
     Lebih baik lagi: klik "Publish app" ke "In production" (izin drive.file tidak butuh verifikasi Google).
   - Buka Data Access (https://console.cloud.google.com/auth/scopes?project=85272002735) dan tambahkan scope .../auth/drive.file kalau belum ada.
4. Client OAuth: buka https://console.cloud.google.com/auth/clients?project=85272002735 (atau APIs & Services > Credentials).
   - Cari client jenis "Android". Laporkan nama, package name, dan SHA-1 setiap client Android yang ada.
   - Kalau belum ada client Android dengan package com.darma.fotoukur DAN SHA-1 di atas (persis sama), buat baru:
     Create client > Application type: Android > Name: "SMC Android" > Package name: com.darma.fotoukur >
     SHA-1: 14:9C:CF:F6:BC:C9:88:8A:03:15:A8:97:7E:D5:DE:96:31:AD:F8:80 > Create.
   - Kalau ada client Android dengan package sama tetapi SHA-1 berbeda, JANGAN dihapus; tanya saya dulu.
   - Kalau muncul error bahwa package + SHA-1 ini sudah dipakai di project lain, laporkan nama project lain itu.
5. Ringkas hasilnya dalam bentuk daftar: status Drive API, status publishing + daftar test user, scope yang terdaftar, dan daftar client (jenis, package, SHA-1). Sebutkan apa saja yang tadi kamu ubah.
```

Setelah selesai, tunggu sekitar 5 menit, lalu di aplikasi ketuk **Login Google** lagi.
