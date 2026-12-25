import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repositories/soal_repository.dart';
import '../core/motion.dart';
import '../core/tema.dart';
import '../kuis/kuis_screen.dart';

class HasilScreen extends StatelessWidget {
  const HasilScreen({
    super.key,
    required this.kategori,
    required this.repository,
    required this.skor,
    required this.jumlahBenar,
    required this.jumlahSoal,
  });

  static const Key kunciSkor = ValueKey('skor-akhir');

  final String kategori;
  final SoalRepository repository;
  final int skor;
  final int jumlahBenar;
  final int jumlahSoal;

  String get _pesan => switch (skor) {
        100 => 'Sempurna, Genusian sejati!',
        >= 60 => 'Bagus, kamu kenal kampusmu.',
        >= 20 => 'Lumayan, coba sekali lagi.',
        _ => 'Yuk, kenalan lagi dengan kampus.',
      };

  @override
  Widget build(BuildContext context) {
    final warna = GayaKategori.untuk(kategori).warna;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: warna,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (skor >= 60) const _Konfeti(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: IkonKategori(kategori: kategori, ukuran: 72),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Hasil kuis $kategori',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Center(child: _CincinSkor(skor: skor)),
                        const SizedBox(height: 28),
                        Text(
                          _pesan,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$jumlahBenar dari $jumlahSoal jawaban benar',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 36),
                        FilledButton(
                          style: gayaTombolUtama(Colors.white).copyWith(
                            foregroundColor: WidgetStatePropertyAll(warna),
                          ),
                          onPressed: () =>
                              Navigator.of(context).pushReplacement(
                            Motion.rute<void>(
                              context,
                              KuisScreen(
                                kategori: kategori,
                                repository: repository,
                              ),
                            ),
                          ),
                          child: const Text('Ulangi kuis'),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          style: gayaTombolUtama(Colors.transparent),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Pilih kategori lain'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Angka skor menghitung naik dari 0, dan cincinnya terisi bersamaan.
class _CincinSkor extends StatelessWidget {
  const _CincinSkor({required this.skor});

  final int skor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Skor akhir $skor',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: skor.toDouble()),
        duration: Motion.durasi(context, Motion.hitungSkor),
        curve: Motion.hitung,
        builder: (context, nilai, _) => CustomPaint(
          painter: _PelukisCincin(nilai / 100),
          child: SizedBox.square(
            dimension: 210,
            child: Center(
              child: Text(
                '${nilai.round()}',
                key: HasilScreen.kunciSkor,
                style: const TextStyle(
                  fontSize: 76,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -3,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PelukisCincin extends CustomPainter {
  const _PelukisCincin(this.bagian);

  final double bagian;

  @override
  void paint(Canvas canvas, Size size) {
    const tebal = 16.0;
    final bidang = (Offset.zero & size).deflate(tebal / 2);
    final kuas = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..strokeCap = StrokeCap.round
      ..color = Colors.black.withAlpha(56);
    canvas.drawArc(bidang, 0, 2 * math.pi, false, kuas);
    if (bagian > 0) {
      canvas.drawArc(
        bidang,
        -math.pi / 2,
        2 * math.pi * bagian,
        false,
        kuas..color = Warna.emas,
      );
    }
  }

  @override
  bool shouldRepaint(_PelukisCincin lama) => lama.bagian != bagian;
}

/// Konfeti sekali jatuh. Saat animasi dimatikan nilainya langsung 1, dan pada
/// nilai itu semua kepingan sudah hilang.
class _Konfeti extends StatelessWidget {
  const _Konfeti();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.durasi(context, Motion.konfeti),
        builder: (_, nilai, __) => CustomPaint(painter: _PelukisKonfeti(nilai)),
      ),
    );
  }
}

class _PelukisKonfeti extends CustomPainter {
  const _PelukisKonfeti(this.waktu);

  final double waktu;

  static const _warna = [
    Warna.emas,
    Colors.white,
    Color(0xFFFF8FA3),
    Color(0xFF8FE3CF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (waktu >= 1) return;
    // Benih tetap membuat susunan kepingan sama di setiap frame.
    final acak = math.Random(7);
    final kuas = Paint();
    for (var i = 0; i < 70; i++) {
      final x0 = acak.nextDouble();
      final tunda = acak.nextDouble() * 0.35;
      final laju = 0.9 + acak.nextDouble() * 0.5;
      final ayun = acak.nextDouble() * 2 * math.pi;
      final putar = (acak.nextDouble() - 0.5) * 16;
      final lebar = 6 + acak.nextDouble() * 6;
      final t = (waktu - tunda) / (1 - tunda);
      if (t <= 0) continue;

      canvas
        ..save()
        ..translate(
          x0 * size.width + math.sin(ayun + t * 7) * 18,
          -20 + t * laju * (size.height + 40),
        )
        ..rotate(ayun + putar * t);
      kuas.color = _warna[i % _warna.length]
          .withAlpha((255 * ((1 - t) * 4).clamp(0.0, 1.0)).round());
      canvas
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: lebar,
            height: lebar * 0.55,
          ),
          kuas,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_PelukisKonfeti lama) => lama.waktu != waktu;
}
