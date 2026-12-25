/// Satu soal pilihan ganda.
class Soal {
  const Soal({
    required this.id,
    required this.kategori,
    required this.pertanyaan,
    required this.pilihan,
    required this.jawabanBenar,
  });

  final int id;
  final String kategori;
  final String pertanyaan;

  /// Selalu berisi empat pilihan jawaban.
  final List<String> pilihan;

  /// Indeks jawaban yang benar di dalam [pilihan], mulai dari 0.
  final int jawabanBenar;
}
