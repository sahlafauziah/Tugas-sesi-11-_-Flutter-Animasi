import 'package:flutter/material.dart';

import 'data/repositories/soal_repository.dart';
import 'ui/core/tema.dart';
import 'ui/kategori/kategori_screen.dart';

void main() {
  runApp(const NusaKuisApp());
}

class NusaKuisApp extends StatelessWidget {
  const NusaKuisApp({super.key, this.repository = const SoalRepository()});

  final SoalRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaKuis',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      home: KategoriScreen(repository: repository),
    );
  }
}
