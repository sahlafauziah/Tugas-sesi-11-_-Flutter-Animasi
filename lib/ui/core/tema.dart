import 'package:flutter/material.dart';

import 'motion.dart';

/// Warna dasar aplikasi. Marun adalah warna khas Universitas Nusa Putra.
abstract final class Warna {
  static const Color marun = Color(0xFF8A1538);
  static const Color tinta = Color(0xFF2B1220);
  static const Color redup = Color(0xFF6B5762);
  static const Color latar = Color(0xFFF8F4F6);
  static const Color garis = Color(0xFFE6DCE1);
  static const Color benar = Color(0xFF1A7F4E);
  static const Color salah = Color(0xFFC4283B);
  static const Color peringatan = Color(0xFFC96A00);
  static const Color emas = Color(0xFFFFC857);
}

ThemeData buatTema() {
  final dasar = ThemeData(
    useMaterial3: true,
    fontFamily: 'PlusJakartaSans',
    scaffoldBackgroundColor: Warna.latar,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Warna.marun,
      primary: Warna.marun,
      surface: Warna.latar,
      onSurface: Warna.tinta,
    ),
  );
  return dasar.copyWith(
    textTheme: dasar.textTheme.apply(
      bodyColor: Warna.tinta,
      displayColor: Warna.tinta,
    ),
  );
}

/// Warna, ikon, dan keterangan untuk tiap kategori.
class GayaKategori {
  const GayaKategori(this.warna, this.ikon, this.keterangan);

  final Color warna;
  final IconData ikon;
  final String keterangan;

  static const Map<String, GayaKategori> _daftar = {
    'Fakultas': GayaKategori(
      Color(0xFF3B47A8),
      Icons.school_rounded,
      'Program studi dan gelar',
    ),
    'Fasilitas': GayaKategori(
      Color(0xFF0B7268),
      Icons.apartment_rounded,
      'Gedung, lab, dan layanan',
    ),
    'Sejarah': GayaKategori(
      Color(0xFFA84B12),
      Icons.history_edu_rounded,
      'Perjalanan sejak 2002',
    ),
    'Identitas': GayaKategori(
      Warna.marun,
      Icons.flag_rounded,
      'Semboyan dan nilai kampus',
    ),
  };

  static GayaKategori untuk(String kategori) =>
      _daftar[kategori] ??
      const GayaKategori(Warna.marun, Icons.quiz_rounded, 'Kuis kampus');
}

/// Ikon kategori yang terbang antarhalaman lewat [Hero].
class IkonKategori extends StatelessWidget {
  const IkonKategori({super.key, required this.kategori, required this.ukuran});

  final String kategori;
  final double ukuran;

  static String tag(String kategori) => 'ikon-$kategori';

  @override
  Widget build(BuildContext context) {
    final gaya = GayaKategori.untuk(kategori);
    return Hero(
      tag: tag(kategori),
      // Sedikit membesar di tengah penerbangan supaya terasa terangkat.
      flightShuttleBuilder: (_, animasi, __, ___, tujuan) {
        final isi = (tujuan.widget as Hero).child;
        return AnimatedBuilder(
          animation: animasi,
          child: isi,
          builder: (_, child) {
            final t = Motion.hero.transform(animasi.value);
            return Transform.scale(
              scale: 1 + 0.35 * 4 * t * (1 - t),
              child: child,
            );
          },
        );
      },
      child: SizedBox.square(
        dimension: ukuran,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(gaya.ikon, color: gaya.warna, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lingkaran konsentris di sudut kanan bidang berwarna.
class PolaLingkaran extends CustomPainter {
  const PolaLingkaran();

  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..color = Colors.white.withAlpha(18);
    final pusat = Offset(size.width - 48, size.height / 2);
    for (var radius = 62.0; radius < 260; radius += 40) {
      canvas.drawCircle(pusat, radius, kuas);
    }
  }

  @override
  bool shouldRepaint(PolaLingkaran oldDelegate) => false;
}

/// Gaya tombol utama dengan warna kategori.
ButtonStyle gayaTombolUtama(Color warna) => FilledButton.styleFrom(
      backgroundColor: warna,
      foregroundColor: Colors.white,
      disabledBackgroundColor: warna,
      disabledForegroundColor: Colors.white,
      minimumSize: const Size(0, 54),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
