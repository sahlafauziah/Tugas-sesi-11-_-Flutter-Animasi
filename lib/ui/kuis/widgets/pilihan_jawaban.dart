import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/tema.dart';

enum StatusPilihan { netral, benar, salah, redup }

class PilihanJawaban extends StatelessWidget {
  const PilihanJawaban({
    super.key,
    required this.huruf,
    required this.teks,
    required this.status,
    required this.warna,
    this.onTap,
  });

  final String huruf;
  final String teks;
  final StatusPilihan status;

  /// Warna kategori untuk lencana huruf.
  final Color warna;

  /// `null` jika soal sudah terkunci.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final durasi = Motion.durasi(context, Motion.warnaJawaban);
    final latar = switch (status) {
      StatusPilihan.benar => Warna.benar,
      StatusPilihan.salah => Warna.salah,
      _ => Colors.white,
    };
    final disorot =
        status == StatusPilihan.benar || status == StatusPilihan.salah;
    final ikon = status == StatusPilihan.benar
        ? Icons.check_rounded
        : Icons.close_rounded;
    final keterangan = switch (status) {
      StatusPilihan.benar => ', jawaban benar',
      StatusPilihan.salah => ', jawaban salah',
      _ => '',
    };

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$huruf. $teks$keterangan',
      onTap: onTap,
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: status == StatusPilihan.redup ? 0.55 : 1,
        duration: durasi,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: durasi,
            curve: Motion.standar,
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: latar,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: disorot ? latar : Warna.garis,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: durasi,
                  curve: Motion.standar,
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: disorot ? Colors.white : warna.withAlpha(26),
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedSwitcher(
                    duration: durasi,
                    switchInCurve: Motion.pantul,
                    transitionBuilder: (child, animasi) =>
                        ScaleTransition(scale: animasi, child: child),
                    child: disorot
                        ? Icon(
                            ikon,
                            key: const ValueKey('ikon'),
                            size: 24,
                            color: latar,
                          )
                        : Text(
                            huruf,
                            key: const ValueKey('huruf'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: warna,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: durasi,
                    curve: Motion.standar,
                    style: DefaultTextStyle.of(context).style.copyWith(
                          fontSize: 16,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: disorot ? Colors.white : Warna.tinta,
                        ),
                    child: Text(teks),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
