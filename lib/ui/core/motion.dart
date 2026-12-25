import 'package:flutter/widgets.dart';

/// Semua durasi dan kurva animasi aplikasi dikumpulkan di sini.
abstract final class Motion {
  // Durasi
  static const Duration tekan = Duration(milliseconds: 120);
  static const Duration warnaJawaban = Duration(milliseconds: 400);
  static const Duration gantiSkor = Duration(milliseconds: 450);
  static const Duration gantiSoal = Duration(milliseconds: 450);
  static const Duration umpanBalik = Duration(milliseconds: 350);
  static const Duration halaman = Duration(milliseconds: 600);
  static const Duration masuk = Duration(milliseconds: 900);
  static const Duration hitungSkor = Duration(milliseconds: 2000);
  static const Duration konfeti = Duration(milliseconds: 2600);

  /// Batas waktu tiap soal. Ini aturan kuis, bukan hiasan, jadi tidak ikut
  /// menjadi nol saat animasi dimatikan. Kalau ikut nol, soal langsung hangus.
  static const Duration waktuSoal = Duration(seconds: 15);

  // Kurva
  static const Curve standar = Curves.easeOutCubic;
  static const Curve pantul = Curves.easeOutBack;
  static const Curve hero = Curves.easeInOutCubic;

  /// Menunggu halaman hasil terlihat dulu, baru angka mulai naik.
  static const Curve hitung = Interval(0.2, 1, curve: Curves.easeOutQuart);

  /// `true` jika pengguna meminta animasi dikurangi lewat setelan perangkat.
  static bool dimatikan(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Mengembalikan [durasi], atau nol jika animasi dimatikan.
  static Duration durasi(BuildContext context, Duration durasi) =>
      dimatikan(context) ? Duration.zero : durasi;

  /// Rute halaman dengan durasi dari file ini. Hero mengikuti durasi rute.
  static Route<T> rute<T>(BuildContext context, Widget halamanTujuan) {
    final lama = durasi(context, halaman);
    return PageRouteBuilder<T>(
      transitionDuration: lama,
      reverseTransitionDuration: lama,
      pageBuilder: (_, __, ___) => halamanTujuan,
      transitionsBuilder: (_, animasi, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animasi, curve: standar),
        child: child,
      ),
    );
  }
}
