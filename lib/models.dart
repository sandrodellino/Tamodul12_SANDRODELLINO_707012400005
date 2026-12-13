class Catatan {
  final String id;
  final String userId;
  final String judul; // inisial warga
  final String isi; // hasil pemeriksaan
  final DateTime createdAt;
  final bool synced;
  final bool deleted;

  const Catatan({
    required this.id,
    required this.userId,
    required this.judul,
    required this.isi,
    required this.createdAt,
    this.synced = false,
    this.deleted = false,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'judul': judul,
        'isi': isi,
        'created_at': createdAt.toIso8601String(),
        'synced': synced ? 1 : 0,
        'deleted': deleted ? 1 : 0,
      };

  factory Catatan.fromMap(Map<String, Object?> m) => Catatan(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        judul: m['judul'] as String,
        isi: m['isi'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
        synced: m['synced'] == 1,
        deleted: m['deleted'] == 1,
      );

  factory Catatan.fromRemote(Map<String, dynamic> m) => Catatan(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        judul: m['judul'] as String,
        isi: m['isi'] as String,
        createdAt: DateTime.parse(m['created_at'] as String).toLocal(),
        synced: true,
      );

  Catatan copyWith({String? judul, String? isi, bool? synced, bool? deleted}) =>
      Catatan(
        id: id,
        userId: userId,
        judul: judul ?? this.judul,
        isi: isi ?? this.isi,
        createdAt: createdAt,
        synced: synced ?? this.synced,
        deleted: deleted ?? this.deleted,
      );
}
