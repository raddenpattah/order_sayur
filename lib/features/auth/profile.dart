class Profile {
  const Profile({
    required this.id,
    required this.nama,
    required this.role,
    this.telepon,
  });

  final String id;
  final String nama;
  final String? telepon;
  final String role;

  factory Profile.fromMap(Map<String, dynamic> map) => Profile(
        id: map['id'] as String,
        nama: map['nama'] as String? ?? '',
        telepon: map['telepon'] as String?,
        role: map['role'] as String,
      );
}
