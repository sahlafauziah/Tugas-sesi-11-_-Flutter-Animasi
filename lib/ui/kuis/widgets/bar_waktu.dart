import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/tema.dart';

/// Bar sisa waktu. [waktu] berjalan dari 0 (penuh) ke 1 (habis) dan dimiliki
/// oleh KuisScreen, sehingga bar ini hanya bertugas menggambar.
class BarWaktu extends StatelessWidget {
  const BarWaktu({super.key, required this.waktu, required this.warna});

  static const Key kunciIsi = ValueKey('isi-bar-waktu');

  final Animation<double> waktu;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final total = Motion.waktuSoal.inSeconds;
    final tanpaGerak = Motion.dimatikan(context);

    return AnimatedBuilder(
      animation: waktu,
      builder: (context, _) {
        final sisaDetik = (1 - waktu.value) * total;
        final detik = sisaDetik.ceil();
        // Tanpa animasi, bar berpindah per detik dan tidak meluncur.
        final isi = (tanpaGerak ? detik : sisaDetik) / total;
        // Menguning lalu memerah pada 5 detik terakhir.
        final genting = (1 - sisaDetik / 5).clamp(0.0, 1.0);
        final warnaIsi = genting < 0.4
            ? Color.lerp(warna, Warna.peringatan, genting / 0.4)!
            : Color.lerp(Warna.peringatan, Warna.salah, (genting - 0.4) / 0.6)!;
        // Angka berdenyut sekali tiap detik saat waktu hampir habis.
        final denyut = genting > 0 && waktu.isAnimating && !tanpaGerak
            ? 0.25 * (1 - (detik - sisaDetik))
            : 0.0;

        return Semantics(
          label: 'Sisa waktu $detik detik',
          excludeSemantics: true,
          child: Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: ColoredBox(
                    color: Warna.garis,
                    child: SizedBox(
                      height: 12,
                      child: FractionallySizedBox(
                        key: kunciIsi,
                        alignment: Alignment.centerLeft,
                        widthFactor: isi.clamp(0.0, 1.0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: warnaIsi,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 48,
                child: Transform.scale(
                  scale: 1 + denyut,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '$detik',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: warnaIsi,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
