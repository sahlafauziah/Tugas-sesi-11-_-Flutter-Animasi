import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repositories/soal_repository.dart';
import '../core/motion.dart';
import '../core/tema.dart';
import '../hasil/hasil_screen.dart';
import 'kuis_view_model.dart';
import 'widgets/bar_waktu.dart';
import 'widgets/pilihan_jawaban.dart';

class KuisScreen extends StatefulWidget {
  const KuisScreen({
    super.key,
    required this.kategori,
    required this.repository,
  });

  final String kategori;
  final SoalRepository repository;

  @override
  State<KuisScreen> createState() => _KuisScreenState();
}

class _KuisScreenState extends State<KuisScreen>
    with SingleTickerProviderStateMixin {
  late final KuisViewModel _viewModel;
  late final AnimationController _waktu;

  @override
  void initState() {
    super.initState();
    _viewModel = KuisViewModel(widget.repository.ambilSoal(widget.kategori));
    _waktu = AnimationController(
      vsync: this,
      duration: Motion.waktuSoal,
      // Tanpa ini Flutter mempercepat controller saat animasi dimatikan,
      // sehingga batas 15 detik habis dalam sekejap.
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _viewModel.habiskanWaktu();
      });
    _waktu.forward();
  }

  @override
  void dispose() {
    _waktu.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _jawab(int indeks) {
    _waktu.stop();
    _viewModel.jawab(indeks);
  }

  void _lanjut() {
    if (_viewModel.soalTerakhir) {
      Navigator.of(context).pushReplacement(
        Motion.rute<void>(
          context,
          HasilScreen(
            kategori: widget.kategori,
            repository: widget.repository,
            skor: _viewModel.skor,
            jumlahBenar: _viewModel.jumlahBenar,
            jumlahSoal: _viewModel.jumlahSoal,
          ),
        ),
      );
      return;
    }
    _viewModel.lanjut();
    _waktu.forward(from: 0);
  }

  StatusPilihan _statusPilihan(int indeks) {
    if (!_viewModel.terkunci) return StatusPilihan.netral;
    if (indeks == _viewModel.soal.jawabanBenar) return StatusPilihan.benar;
    if (indeks == _viewModel.dipilih) return StatusPilihan.salah;
    return StatusPilihan.redup;
  }

  @override
  Widget build(BuildContext context) {
    final gaya = GayaKategori.untuk(widget.kategori);
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: ListView(
            padding: EdgeInsets.zero,
            physics: const ClampingScrollPhysics(),
            children: [
              _Kepala(
                kategori: widget.kategori,
                nomor: _viewModel.nomor,
                jumlahSoal: _viewModel.jumlahSoal,
                skor: _viewModel.skor,
                pertanyaan: _viewModel.soal.pertanyaan,
              ),
              _LebarNyaman(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    children: [
                      BarWaktu(waktu: _waktu, warna: gaya.warna),
                      const SizedBox(height: 20),
                      _GantiSoal(
                        kunci: _viewModel.nomor,
                        child: Column(
                          children: [
                            for (final (i, teks)
                                in _viewModel.soal.pilihan.indexed)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PilihanJawaban(
                                  huruf: 'ABCD'[i],
                                  teks: teks,
                                  warna: gaya.warna,
                                  status: _statusPilihan(i),
                                  onTap: _viewModel.terkunci
                                      ? null
                                      : () => _jawab(i),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _UmpanBalik(
            viewModel: _viewModel,
            warna: gaya.warna,
            onLanjut: _lanjut,
          ),
        ),
      ),
    );
  }
}

/// Bidang berwarna di atas: ikon kategori (tujuan Hero), skor, dan soal.
class _Kepala extends StatelessWidget {
  const _Kepala({
    required this.kategori,
    required this.nomor,
    required this.jumlahSoal,
    required this.skor,
    required this.pertanyaan,
  });

  final String kategori;
  final int nomor;
  final int jumlahSoal;
  final int skor;
  final String pertanyaan;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GayaKategori.untuk(kategori).warna,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: const PolaLingkaran(),
        child: SafeArea(
          bottom: false,
          child: _LebarNyaman(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Transform.translate(
                        offset: const Offset(-12, 0),
                        child: IconButton(
                          tooltip: 'Keluar dari kuis',
                          color: Colors.white,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const Spacer(),
                      _LencanaSkor(skor: skor),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IkonKategori(kategori: kategori, ukuran: 84),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              kategori,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Soal $nomor dari $jumlahSoal',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  // Tinggi minimal menjaga tata letak tetap stabil antarsoal.
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 94),
                    child: _GantiSoal(
                      kunci: nomor,
                      child: Text(
                        pertanyaan,
                        style: const TextStyle(
                          fontSize: 24,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: Colors.white,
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

class _LencanaSkor extends StatelessWidget {
  const _LencanaSkor({required this.skor});

  final int skor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Skor $skor',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(56),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: Warna.emas, size: 24),
            const SizedBox(width: 6),
            // Angka lama naik keluar, angka baru masuk dari bawah.
            ClipRect(
              child: AnimatedSwitcher(
                duration: Motion.durasi(context, Motion.gantiSkor),
                switchInCurve: Motion.pantul,
                switchOutCurve: Motion.standar,
                transitionBuilder: (child, animasi) {
                  final masuk = child.key == ValueKey(skor);
                  return FadeTransition(
                    opacity: animasi,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(0, masuk ? 1 : -1),
                        end: Offset.zero,
                      ).animate(animasi),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  '$skor',
                  key: ValueKey(skor),
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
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

/// Soal baru masuk dari kanan, soal lama keluar ke kiri.
class _GantiSoal extends StatelessWidget {
  const _GantiSoal({required this.kunci, required this.child});

  final int kunci;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.durasi(context, Motion.gantiSoal),
      switchInCurve: Motion.standar,
      switchOutCurve: Motion.standar.flipped,
      layoutBuilder: (sekarang, sebelumnya) => Stack(
        alignment: Alignment.topLeft,
        children: [...sebelumnya, if (sekarang != null) sekarang],
      ),
      transitionBuilder: (child, animasi) {
        final masuk = child.key == ValueKey(kunci);
        return FadeTransition(
          opacity: animasi,
          child: SlideTransition(
            position: Tween(
              begin: Offset(masuk ? 0.25 : -0.25, 0),
              end: Offset.zero,
            ).animate(animasi),
            child: child,
          ),
        );
      },
      child: SizedBox(
        key: ValueKey(kunci),
        width: double.infinity,
        child: child,
      ),
    );
  }
}

/// Panel bawah yang terbuka setelah soal dijawab atau waktunya habis.
class _UmpanBalik extends StatelessWidget {
  const _UmpanBalik({
    required this.viewModel,
    required this.warna,
    required this.onLanjut,
  });

  final KuisViewModel viewModel;
  final Color warna;
  final VoidCallback onLanjut;

  @override
  Widget build(BuildContext context) {
    final terbuka = viewModel.terkunci;
    final (judul, warnaJudul) = viewModel.jawabanTepat
        ? ('Jawabanmu benar!', Warna.benar)
        : viewModel.waktuHabis
            ? ('Waktu habis', Warna.salah)
            : ('Belum tepat', Warna.salah);
    final benar = viewModel.soal.pilihan[viewModel.soal.jawabanBenar];

    return ClipRect(
      child: AnimatedAlign(
        duration: Motion.durasi(context, Motion.umpanBalik),
        curve: Motion.standar,
        alignment: Alignment.topCenter,
        heightFactor: terbuka ? 1 : 0,
        child: ExcludeSemantics(
          excluding: !terbuka,
          child: ColoredBox(
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: _LebarNyaman(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                judul,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: warnaJudul,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                viewModel.jawabanTepat
                                    ? 'Skormu sekarang ${viewModel.skor}'
                                    : 'Jawabannya: $benar',
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: Warna.redup,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      FilledButton(
                        onPressed: terbuka ? onLanjut : null,
                        style: gayaTombolUtama(warna),
                        child: Text(
                          viewModel.soalTerakhir ? 'Lihat hasil' : 'Lanjut',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Membatasi lebar isi supaya tetap enak dibaca di tablet dan web.
class _LebarNyaman extends StatelessWidget {
  const _LebarNyaman({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: child,
      ),
    );
  }
}
