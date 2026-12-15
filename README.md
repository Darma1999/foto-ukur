# Scan and Measure Capture

Aplikasi Android dengan tiga menu:

- **Scan** (menu utama): foto dokumen, sudut kertas dicari otomatis, filter Jernih / Hitam-putih / Abu-abu / Asli / **TTD**, banyak halaman. Simpan sebagai **PDF** (semua halaman), **JPG**, atau **PNG** (per halaman). Filter TTD membuat latar kertas transparan dan memotong gambar pas di tanda tangan, cocok untuk tanda tangan digital (simpan sebagai PNG). Halaman yang sudah ditambahkan disimpan sebagai draf, jadi tidak hilang kalau aplikasi ditutup.
- **Ukur**: ukur panjang, luas, dan keliling dari foto memakai benda acuan. Foto yang diambil miring bisa dikoreksi: pilih kalibrasi **Persegi 4 sudut**, ketuk empat sudut benda acuan persegi panjang (A4, F4, kartu), dan perspektifnya diluruskan otomatis.
- **Arsip**: semua file yang disimpan (disimpan di memori aplikasi dan disalin ke `Documents/ScanMeasure`). Login Google untuk backup otomatis ke Google Drive, folder "Scan and Measure Capture".

## Unduh APK
Buka tab **Releases** di repo ini, unduh file `ScanMeasureCapture-vX.Y.Z.apk`, lalu pasang di HP.

## Cara build
Setiap push ke `main` menjalankan GitHub Actions (`.github/workflows/build-apk.yml`) dan membuat rilis baru berisi APK.
Kode aplikasi ada di `www/index.html`. Logo ada di `icons/`. Ubah `version` di `package.json` untuk versi baru.

### Kunci tanda tangan APK
APK ditandatangani dengan `signing/release.p12`, supaya SHA-1-nya selalu sama (syarat login Google) dan versi baru bisa langsung menimpa versi lama tanpa uninstall.
Kata sandi kunci disimpan sebagai secret repo **`ANDROID_KEYSTORE_PASSWORD`** (Settings → Secrets and variables → Actions). Tanpa secret itu, build tetap jalan tapi memakai kunci debug acak dan login Google tidak akan berhasil.

SHA-1: `14:9C:CF:F6:BC:C9:88:8A:03:15:A8:97:7E:D5:DE:96:31:AD:F8:80`

### Google Drive (sekali saja)
1. Di console.cloud.google.com buat project, aktifkan **Google Drive API**.
2. Atur **OAuth consent screen** (External) dan tambahkan email kamu sebagai test user.
3. Buat **OAuth client ID** jenis **Android**: package `com.darma.fotoukur`, SHA-1 di atas.
4. Buat **OAuth client ID** jenis **Web application**. Salin Client ID-nya ke aplikasi: tab Arsip → Pengaturan Google → Simpan, lalu Login Google.

Aplikasi hanya meminta izin `drive.file`, jadi hanya bisa melihat file yang dibuatnya sendiri.
