# Foto Ukur

Aplikasi Android dengan dua alat:

- **Ukur**: ukur panjang, luas, dan keliling dari foto memakai benda acuan (kertas A4, penggaris, kartu). Foto yang diambil miring bisa dikoreksi: pilih kalibrasi **Persegi 4 sudut**, ketuk empat sudut benda acuan persegi panjang (A4, F4, kartu), dan perspektifnya diluruskan otomatis. Hasil bisa disalin atau disimpan sebagai gambar bertanda ukuran.
- **Scan PDF**: foto dokumen, sudut kertas dicari otomatis, filter Jernih / Hitam-putih / Abu-abu / Asli, banyak halaman, lalu jadi PDF ukuran A4. PDF tersimpan di `Documents/FotoUkur` dan bisa dibagikan.

## Unduh APK
Buka tab **Releases** di repo ini, unduh file `FotoUkur-vX.Y.Z.apk`, lalu pasang di HP.

## Cara build
Setiap push ke `main` menjalankan GitHub Actions (`.github/workflows/build-apk.yml`) dan membuat rilis baru berisi APK.
Kode aplikasi ada di `www/index.html`. Logo ada di `icons/`. Ubah `version` di `package.json` untuk versi baru.
