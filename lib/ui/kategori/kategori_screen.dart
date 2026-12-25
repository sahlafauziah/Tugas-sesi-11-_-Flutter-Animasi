import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repositories/soal_repository.dart';
import '../core/motion.dart';
import '../core/tema.dart';
import '../kuis/kuis_screen.dart';

class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key, required this.repository});

  final SoalRepository repository;

  @override
  Widget build(BuildContext context) {
    final daftar = repository.ambilKategori();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                children: [
                  const Text(
                    'NusaKuis',
                    style: TextStyle(
                      fontSize: 40,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      color: Warna.marun,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Seberapa kenal kamu dengan Universitas Nusa Putra? '
                    'Pilih kategori, lalu jawab sebelum 15 detik habis.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                      color: Warna.redup,
                    ),
                  ),
                  const SizedBox(height: 28),
                  for (final (urutan, kategori) in daftar.indexed)
                    _MasukBertahap(
                      urutan: urutan,
                      child: _KartuKategori(
                        kategori: kategori,
                        jumlahSoal: repository.ambilSoal(kategori).length,
                        onTap: () => Navigator.of(context).push(
                          Motion.rute<void>(
                            context,
                            KuisScreen(
                              kategori: kategori,
                              repository: repository,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Memunculkan kartu satu per satu dari bawah saat halaman dibuka.
class _MasukBertahap extends StatelessWidget {
  const _MasukBertahap({required this.urutan, required this.child});

  final int urutan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mulai = (urutan * 0.12).clamp(0.0, 0.5);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.durasi(context, Motion.masuk),
      curve: Interval(mulai, mulai + 0.5, curve: Motion.standar),
      child: child,
      builder: (_, nilai, child) => Opacity(
        opacity: nilai,
        child: Transform.translate(
          offset: Offset(0, 40 * (1 - nilai)),
          child: child,
        ),
      ),
    );
  }
}

class _KartuKategori extends StatefulWidget {
  const _KartuKategori({
    required this.kategori,
    required this.jumlahSoal,
    required this.onTap,
  });

  final String kategori;
  final int jumlahSoal;
  final VoidCallback onTap;

  @override
  State<_KartuKategori> createState() => _KartuKategoriState();
}

class _KartuKategoriState extends State<_KartuKategori> {
  bool _ditekan = false;

  @override
  Widget build(BuildContext context) {
    final gaya = GayaKategori.untuk(widget.kategori);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AnimatedScale(
        scale: _ditekan ? 0.97 : 1,
        duration: Motion.durasi(context, Motion.tekan),
        curve: Motion.standar,
        child: Material(
          color: gaya.warna,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (nilai) => setState(() => _ditekan = nilai),
            child: CustomPaint(
              painter: const PolaLingkaran(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 18, 22),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.kategori,
                            style: const TextStyle(
                              fontSize: 24,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${gaya.keterangan}\n${widget.jumlahSoal} soal',
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IkonKategori(kategori: widget.kategori, ukuran: 60),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
