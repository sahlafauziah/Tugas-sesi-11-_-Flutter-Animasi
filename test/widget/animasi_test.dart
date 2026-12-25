import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kuis/data/repositories/soal_repository.dart';
import 'package:nusa_kuis/domain/models/soal.dart';
import 'package:nusa_kuis/main.dart';
import 'package:nusa_kuis/ui/core/motion.dart';
import 'package:nusa_kuis/ui/core/tema.dart';
import 'package:nusa_kuis/ui/hasil/hasil_screen.dart';
import 'package:nusa_kuis/ui/kuis/kuis_screen.dart';
import 'package:nusa_kuis/ui/kuis/widgets/bar_waktu.dart';
import 'package:nusa_kuis/ui/kuis/widgets/pilihan_jawaban.dart';

/// Dua soal tetap supaya test tidak bergantung pada isi kuis asli.
class RepositoryPalsu extends SoalRepository {
  const RepositoryPalsu();

  @override
  List<String> ambilKategori() => const ['Fakultas'];

  @override
  List<Soal> ambilSoal(String kategori) => const [
        Soal(
          id: 1,
          kategori: 'Fakultas',
          pertanyaan: 'Soal pertama?',
          pilihan: ['Tepat', 'Keliru', 'Lain', 'Bukan'],
          jawabanBenar: 0,
        ),
        Soal(
          id: 2,
          kategori: 'Fakultas',
          pertanyaan: 'Soal kedua?',
          pilihan: ['Satu', 'Dua', 'Tiga', 'Empat'],
          jawabanBenar: 1,
        ),
      ];
}

const repository = RepositoryPalsu();
const kuis = KuisScreen(kategori: 'Fakultas', repository: repository);

Duration bagian(Duration durasi, double pecahan) => durasi * pecahan;

Future<void> tampilkan(
  WidgetTester tester,
  Widget halaman, {
  bool tanpaAnimasi = false,
}) async {
  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buatTema(),
      home: halaman,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: tanpaAnimasi),
        child: child!,
      ),
    ),
  );
}

/// Warna latar yang benar-benar tergambar pada pilihan saat ini.
Color warnaPilihan(WidgetTester tester, String teks) {
  final wadah = tester.widget<Container>(
    find
        .descendant(
          of: find.widgetWithText(PilihanJawaban, teks),
          matching: find.byType(Container),
        )
        .first,
  );
  return (wadah.decoration! as BoxDecoration).color!;
}

double isiBar(WidgetTester tester) => tester
    .widget<FractionallySizedBox>(find.byKey(BarWaktu.kunciIsi))
    .widthFactor!;

int skorAkhir(WidgetTester tester) =>
    int.parse(tester.widget<Text>(find.byKey(HasilScreen.kunciSkor)).data!);

void main() {
  testWidgets('jawaban benar berubah bertahap menjadi hijau', (tester) async {
    await tampilkan(tester, kuis);
    expect(warnaPilihan(tester, 'Tepat'), Colors.white);

    await tester.tap(find.text('Tepat'));
    await tester.pump();
    await tester.pump(bagian(Motion.warnaJawaban, 0.25));

    // Di tengah animasi: sudah bukan putih, tetapi belum hijau penuh.
    final tengah = warnaPilihan(tester, 'Tepat');
    expect(tengah, isNot(Colors.white));
    expect(tengah, isNot(Warna.benar));

    await tester.pumpAndSettle();
    expect(warnaPilihan(tester, 'Tepat'), Warna.benar);
  });

  testWidgets('jawaban salah menjadi merah, yang benar tetap ditunjukkan',
      (tester) async {
    await tampilkan(tester, kuis);
    await tester.tap(find.text('Keliru'));
    await tester.pumpAndSettle();

    expect(warnaPilihan(tester, 'Keliru'), Warna.salah);
    expect(warnaPilihan(tester, 'Tepat'), Warna.benar);
    expect(find.text('Belum tepat'), findsOneWidget);
  });

  testWidgets('skor lama dan baru sama-sama terlihat di tengah pergantian',
      (tester) async {
    await tampilkan(tester, kuis);
    await tester.tap(find.text('Tepat'));
    await tester.pump();
    await tester.pump(bagian(Motion.gantiSkor, 0.3));

    expect(find.byKey(const ValueKey(0)), findsOneWidget);
    expect(find.byKey(const ValueKey(50)), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(0)), findsNothing);
    expect(find.byKey(const ValueKey(50)), findsOneWidget);
  });

  testWidgets('bar waktu berjalan 15 detik dan berhenti saat dijawab',
      (tester) async {
    await tampilkan(tester, kuis);
    expect(isiBar(tester), 1);

    await tester.pump(const Duration(seconds: 6));
    expect(isiBar(tester), closeTo(9 / 15, 0.01));

    await tester.tap(find.text('Tepat'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(isiBar(tester), closeTo(9 / 15, 0.01));

    // Soal berikutnya mulai lagi dari penuh.
    await tester.tap(find.text('Lanjut'));
    await tester.pump();
    expect(isiBar(tester), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('soal terkunci saat waktu habis', (tester) async {
    await tampilkan(tester, kuis);
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();

    expect(find.text('Waktu habis'), findsOneWidget);
    expect(warnaPilihan(tester, 'Tepat'), Warna.benar);

    await tester.tap(find.text('Keliru'));
    await tester.pumpAndSettle();
    expect(warnaPilihan(tester, 'Keliru'), Colors.white);
  });

  testWidgets('ikon Hero berada di antara dua halaman saat terbang',
      (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const NusaKuisApp(repository: repository));
    await tester.pumpAndSettle();

    final ikon = find.byIcon(Icons.school_rounded);
    final asal = tester.getCenter(ikon);

    await tester.tap(find.text('Fakultas'));
    await tester.pump();
    await tester.pump(bagian(Motion.halaman, 0.5));
    final tengah = tester.getCenter(ikon);

    await tester.pump(Motion.halaman);
    await tester.pump();
    final tujuan = tester.getCenter(ikon);

    expect(tengah.dx, lessThan(asal.dx));
    expect(tengah.dx, greaterThan(tujuan.dx));
  });

  testWidgets('skor akhir menghitung naik dari 0', (tester) async {
    await tampilkan(
      tester,
      const HasilScreen(
        kategori: 'Fakultas',
        repository: repository,
        skor: 80,
        jumlahBenar: 4,
        jumlahSoal: 5,
      ),
    );
    expect(skorAkhir(tester), 0);

    await tester.pump(bagian(Motion.hitungSkor, 0.35));
    expect(skorAkhir(tester), inExclusiveRange(0, 80));

    await tester.pumpAndSettle();
    expect(skorAkhir(tester), 80);
  });

  testWidgets('kuis selesai lalu bisa diulang', (tester) async {
    await tampilkan(tester, kuis);
    await tester.tap(find.text('Tepat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pump();
    await tester.pump(Motion.gantiSoal);
    await tester.pump();
    await tester.tap(find.text('Dua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat hasil'));
    await tester.pumpAndSettle();
    expect(skorAkhir(tester), 100);

    await tester.tap(find.text('Ulangi kuis'));
    await tester.pump();
    await tester.pump(Motion.halaman);
    await tester.pump();
    expect(find.text('Soal pertama?'), findsOneWidget);
    expect(find.byKey(const ValueKey(0)), findsOneWidget);
  });

  testWidgets('animasi dimatikan: warna langsung jadi, waktu tetap 15 detik',
      (tester) async {
    await tampilkan(tester, kuis, tanpaAnimasi: true);
    await tester.pump(const Duration(seconds: 6));
    expect(isiBar(tester), closeTo(9 / 15, 0.01));

    await tester.tap(find.text('Tepat'));
    await tester.pump();
    expect(warnaPilihan(tester, 'Tepat'), Warna.benar);
    await tester.pumpAndSettle();
  });
}
