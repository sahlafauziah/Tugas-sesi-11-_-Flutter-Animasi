import 'package:flutter/foundation.dart';

import '../../domain/models/soal.dart';

/// Menyimpan keadaan kuis. Tidak tahu apa pun soal animasi atau widget.
class KuisViewModel extends ChangeNotifier {
  KuisViewModel(this._daftarSoal) : assert(_daftarSoal.isNotEmpty);

  static const int skorMaksimal = 100;

  final List<Soal> _daftarSoal;

  int _indeks = 0;
  int _jumlahBenar = 0;
  int? _dipilih;
  bool _waktuHabis = false;

  Soal get soal => _daftarSoal[_indeks];
  int get nomor => _indeks + 1;
  int get jumlahSoal => _daftarSoal.length;
  int get jumlahBenar => _jumlahBenar;
  int get skor => (_jumlahBenar * skorMaksimal / jumlahSoal).round();

  /// Indeks pilihan pengguna, atau `null` jika belum menjawab.
  int? get dipilih => _dipilih;
  bool get waktuHabis => _waktuHabis;

  /// `true` jika soal ini sudah dijawab atau waktunya habis.
  bool get terkunci => _dipilih != null || _waktuHabis;
  bool get jawabanTepat => _dipilih == soal.jawabanBenar;
  bool get soalTerakhir => nomor == jumlahSoal;

  void jawab(int indeksPilihan) {
    if (terkunci) return;
    _dipilih = indeksPilihan;
    if (jawabanTepat) _jumlahBenar++;
    notifyListeners();
  }

  void habiskanWaktu() {
    if (terkunci) return;
    _waktuHabis = true;
    notifyListeners();
  }

  void lanjut() {
    if (!terkunci || soalTerakhir) return;
    _indeks++;
    _dipilih = null;
    _waktuHabis = false;
    notifyListeners();
  }
}
