class BarangEntity {
  final int idBarang;
  final int idKategori;
  final int idOrganisasi;
  final String namaBarang;
  final String? deskripsi;
  final String? fotoBarang;
  final int stokTotal;
  final int stokTersedia;
  final String kondisi;
  final String statusRecord;
  final double hargaSewa;

  // Field bonus (dari join)
  final String? namaKategori;
  final String? namaOrganisasi;

  const BarangEntity({
    required this.idBarang,
    required this.idKategori,
    required this.idOrganisasi,
    required this.namaBarang,
    this.deskripsi,
    this.fotoBarang,
    required this.stokTotal,
    required this.stokTersedia,
    required this.kondisi,
    required this.statusRecord,
    this.hargaSewa = 50000.0,
    this.namaKategori,
    this.namaOrganisasi,
  });

  bool get isAktif => statusRecord == 'aktif';
  int get stokDipinjam => stokTotal - stokTersedia;
  bool get stokHabis => stokTersedia <= 0;

  String get kondisiLabel {
    switch (kondisi) {
      case 'sangat_baik':
        return 'Sangat Baik';
      case 'baik':
        return 'Baik';
      case 'sedikit_lecet':
        return 'Sedikit Lecet';
      case 'rusak_ringan':
        return 'Rusak Ringan';
      case 'rusak_berat':
        return 'Rusak Berat';
      case 'hilang':
        return 'Hilang';
      default:
        return kondisi;
    }
  }
}
