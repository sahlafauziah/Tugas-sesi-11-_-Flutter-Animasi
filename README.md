# NusaKuis

Kuis pengetahuan kampus Universitas Nusa Putra, dibuat dengan Flutter. Ada empat kategori dengan lima soal di tiap kategori, dan setiap soal harus dijawab dalam 15 detik.

![Demo animasi](screenshots/demo.gif)

Versi video: [screenshots/demo.mp4](screenshots/demo.mp4)

## Tampilan

| Kategori | Kuis | Hasil |
| --- | --- | --- |
| ![Halaman kategori](screenshots/kategori.png) | ![Halaman kuis](screenshots/kuis.png) | ![Halaman hasil](screenshots/hasil.png) |

| Jawaban benar | Jawaban salah |
| --- | --- |
| ![Pilihan menjadi hijau](screenshots/jawaban_benar.png) | ![Pilihan menjadi merah](screenshots/jawaban_salah.png) |

Gambar dan rekaman di atas diambil dari versi web aplikasi.

## Menjalankan

```bash
flutter pub get
flutter run
flutter test
```

Jika folder `android/` belum ada, buat dulu dengan perintah berikut. Kode di `lib/` tidak ditimpa.

```bash
flutter create --empty --platforms=android,web --project-name nusa_kuis .
```

## Animasi yang dipakai

| Animasi | Lokasi | Keterangan |
| --- | --- | --- |
| `AnimatedContainer` | `pilihan_jawaban.dart` | Pilihan menjadi hijau jika benar, merah jika salah |
| `AnimatedSwitcher` + `ValueKey(skor)` | `kuis_screen.dart` | Angka skor berganti |
| `AnimationController` + `SingleTickerProviderStateMixin` | `kuis_screen.dart`, `bar_waktu.dart` | Bar 15 detik, `stop()` saat dijawab, `dispose()` saat halaman ditutup |
| `Hero` | `tema.dart` (`IkonKategori`) | Ikon kategori terbang antarhalaman |
| `TweenAnimationBuilder` | `hasil_screen.dart` | Skor akhir menghitung naik dari 0 |

Semua durasi dan kurva ada di `lib/ui/core/motion.dart`. Jika `MediaQuery.disableAnimationsOf(context)` bernilai `true`, semua durasi animasi menjadi nol. Pengecualiannya adalah batas 15 detik, karena itu aturan kuis: kalau ikut nol, soal langsung hangus. Dalam mode ini bar berpindah per detik tanpa meluncur.

## Struktur

```
lib/
├── main.dart
├── domain/models/soal.dart
├── data/repositories/soal_repository.dart
└── ui/
    ├── core/
    │   ├── motion.dart
    │   └── tema.dart
    ├── kategori/kategori_screen.dart
    ├── kuis/
    │   ├── kuis_view_model.dart
    │   ├── kuis_screen.dart
    │   └── widgets/
    │       ├── pilihan_jawaban.dart
    │       └── bar_waktu.dart
    └── hasil/hasil_screen.dart
test/widget/animasi_test.dart
```

## Sumber fakta soal

- [nusaputra.ac.id](https://nusaputra.ac.id/): semboyan, alamat, Trilogi Nusa Putra, sejarah yayasan dan STT
- [admission.nusaputra.ac.id](https://admission.nusaputra.ac.id/id/master-programs): delapan fakultas
- [gau.nusaputra.ac.id](https://gau.nusaputra.ac.id/): lokasi perpustakaan, auditorium, klinik, dan laboratorium
- [campuslife.nusaputra.ac.id](https://campuslife.nusaputra.ac.id/): arti Genusian
- [Times Higher Education](https://www.timeshighereducation.com/world-university-rankings/nusa-putra-university): tanggal berdiri dan awal mula 2002
- [Sukabumi Update](https://www.sukabumiupdate.com/sukabumi/171568/nusa-putra-university-bangun-gedung-baru-10-lantai-dilengkapi-auditorium-3000-orang): rencana Gedung C

Font: Plus Jakarta Sans, lisensi SIL OFL 1.1 (`fonts/OFL.txt`).
