import '../../domain/models/soal.dart';

/// Sumber data soal. Datanya lokal, jadi aplikasi berjalan tanpa internet.
///
/// Fakta kampus diambil dari situs resmi nusaputra.ac.id dan sumber lain yang
/// tercantum di README.md.
class SoalRepository {
  const SoalRepository();

  /// Daftar kategori tanpa duplikat, sesuai urutan kemunculan di data.
  List<String> ambilKategori() =>
      _semuaSoal.map((soal) => soal.kategori).toSet().toList();

  List<Soal> ambilSoal(String kategori) =>
      _semuaSoal.where((soal) => soal.kategori == kategori).toList();

  static const List<Soal> _semuaSoal = [
    // Fakultas
    Soal(
      id: 1,
      kategori: 'Fakultas',
      pertanyaan: 'Berapa jumlah fakultas di Universitas Nusa Putra saat ini?',
      pilihan: ['4 fakultas', '6 fakultas', '8 fakultas', '12 fakultas'],
      jawabanBenar: 2,
    ),
    Soal(
      id: 2,
      kategori: 'Fakultas',
      pertanyaan: 'Program studi Teknik Informatika berada di fakultas apa?',
      pilihan: [
        'Komputer dan Desain',
        'Teknik dan Teknologi Hayati',
        'Ekonomi dan Bisnis',
        'Ilmu Kesehatan',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 3,
      kategori: 'Fakultas',
      pertanyaan: 'Mana yang bukan fakultas di Universitas Nusa Putra?',
      pilihan: ['Kedokteran', 'Hukum', 'Ilmu Kesehatan', 'Kehutanan'],
      jawabanBenar: 3,
    ),
    Soal(
      id: 4,
      kategori: 'Fakultas',
      pertanyaan: 'Apa gelar lulusan S1 Desain Komunikasi Visual?',
      pilihan: ['S.Kom.', 'S.Ds.', 'S.T.', 'S.Sn.'],
      jawabanBenar: 1,
    ),
    Soal(
      id: 5,
      kategori: 'Fakultas',
      pertanyaan: 'Apa gelar lulusan program Magister Informatika?',
      pilihan: ['M.T.', 'M.M.', 'M.Kom.', 'M.Pd.'],
      jawabanBenar: 2,
    ),

    // Fasilitas
    Soal(
      id: 6,
      kategori: 'Fasilitas',
      pertanyaan: 'Di mana letak perpustakaan kampus?',
      pilihan: [
        'Gedung B lantai 2',
        'Gedung A lantai 6',
        'Gedung A lantai 1',
        'Gedung B lantai 6',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 7,
      kategori: 'Fasilitas',
      pertanyaan: 'Auditorium untuk seminar dan kuliah umum ada di mana?',
      pilihan: [
        'Gedung A lantai 6',
        'Gedung A lantai 2',
        'Gedung B lantai 6',
        'Gedung B lantai 2',
      ],
      jawabanBenar: 3,
    ),
    Soal(
      id: 8,
      kategori: 'Fasilitas',
      pertanyaan: 'Apa nama laboratorium yang berkaitan dengan perpajakan?',
      pilihan: [
        'Tax Center',
        'Smart Shop',
        'Lab Microteaching',
        'Lab Bahasa',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 9,
      kategori: 'Fasilitas',
      pertanyaan: 'Apotek dan klinik kampus berada di gedung mana?',
      pilihan: ['Gedung B', 'Gedung C', 'Gedung A', 'Gedung D'],
      jawabanBenar: 2,
    ),
    Soal(
      id: 10,
      kategori: 'Fasilitas',
      pertanyaan: 'Gedung C yang dibangun pada 2026 dirancang berapa lantai?',
      pilihan: ['5 lantai', '10 lantai', '15 lantai', '20 lantai'],
      jawabanBenar: 1,
    ),

    // Sejarah
    Soal(
      id: 11,
      kategori: 'Sejarah',
      pertanyaan:
          'Kapan Universitas Nusa Putra resmi berdiri sebagai universitas?',
      pilihan: [
        '2 Februari 2018',
        '17 Agustus 2010',
        '2 Mei 2015',
        '28 Oktober 2020',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 12,
      kategori: 'Sejarah',
      pertanyaan:
          'Apa bentuk perguruan tinggi ini sebelum menjadi universitas?',
      pilihan: [
        'Politeknik',
        'Akademi',
        'Institut',
        'Sekolah Tinggi Teknologi',
      ],
      jawabanBenar: 3,
    ),
    Soal(
      id: 13,
      kategori: 'Sejarah',
      pertanyaan: 'Cikal bakal Nusa Putra pada 2002 berupa apa?',
      pilihan: [
        'Toko buku dan percetakan',
        'Sekolah menengah kejuruan',
        'Warnet dan pusat pelatihan komputer',
        'Kursus bahasa asing',
      ],
      jawabanBenar: 2,
    ),
    Soal(
      id: 14,
      kategori: 'Sejarah',
      pertanyaan: 'Tahun berapa Yayasan Nusa Putra resmi didirikan?',
      pilihan: ['1998', '2004', '2012', '2018'],
      jawabanBenar: 1,
    ),
    Soal(
      id: 15,
      kategori: 'Sejarah',
      pertanyaan:
          'Tahun berapa STT Nusa Putra diakui sebagai perguruan tinggi?',
      pilihan: ['2002', '2004', '2007', '2018'],
      jawabanBenar: 2,
    ),

    // Identitas
    Soal(
      id: 16,
      kategori: 'Identitas',
      pertanyaan: 'Apa sebutan untuk seluruh warga kampus Nusa Putra?',
      pilihan: ['Nusantarian', 'Putranesia', 'Nusaners', 'Genusian'],
      jawabanBenar: 3,
    ),
    Soal(
      id: 17,
      kategori: 'Identitas',
      pertanyaan: 'Apa semboyan Universitas Nusa Putra?',
      pilihan: [
        'Little Step for Wide Vision',
        'Learn Today, Lead Tomorrow',
        'Knowledge Is Power',
        'Think Big, Start Now',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 18,
      kategori: 'Identitas',
      pertanyaan: 'Mana yang termasuk Trilogi Nusa Putra?',
      pilihan: ['Amor Fati', 'Amor Deus', 'Carpe Diem', 'Alma Mater'],
      jawabanBenar: 1,
    ),
    Soal(
      id: 19,
      kategori: 'Identitas',
      pertanyaan: 'Di kecamatan mana alamat resmi kampus Nusa Putra?',
      pilihan: ['Cikole', 'Cibadak', 'Cisaat', 'Palabuhanratu'],
      jawabanBenar: 2,
    ),
    Soal(
      id: 20,
      kategori: 'Identitas',
      pertanyaan: 'Genusian merupakan singkatan dari apa?',
      pilihan: [
        'Gerakan Nusa Putra Bersatu',
        'Generasi Nusantara Berani',
        'Gema Nusa Putra Berkarya',
        'Generasi Nusa Putra Brilian',
      ],
      jawabanBenar: 3,
    ),
  ];
}
