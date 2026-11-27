class Product {
  const Product({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.harga,
    required this.satuan,
    required this.stok,
    required this.categoryId,
    required this.aktif,
    this.fotoUrl,
    this.label,
    this.kategori,
  });

  final int id;
  final String nama;
  final String deskripsi;
  final int harga;
  final String satuan;
  final int stok;
  final int categoryId;
  final String? fotoUrl;
  final String? label;
  final bool aktif;
  final String? kategori;

  factory Product.fromMap(Map<String, dynamic> map) {
    final category = map['categories'] as Map<String, dynamic>?;
    return Product(
      id: map['id'] as int,
      nama: map['nama'] as String,
      deskripsi: map['deskripsi'] as String? ?? '',
      harga: (map['harga'] as num).toInt(),
      satuan: map['satuan'] as String? ?? '',
      stok: (map['stok'] as num).toInt(),
      categoryId: (map['category_id'] as num).toInt(),
      fotoUrl: map['foto_url'] as String?,
      label: map['label'] as String?,
      aktif: map['aktif'] as bool? ?? true,
      kategori: category?['nama'] as String?,
    );
  }
}
