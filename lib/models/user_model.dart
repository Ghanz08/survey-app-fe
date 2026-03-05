class UserModel {
  final int id;
  final String username;
  final String? name;
  final String? noHp;
  final String? alamat;
  final String? ktp;
  final String? keterangan;
  final int roleUser; // 1 = Admin, 2 = Surveyor
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int? surveyCount; // For admin view

  UserModel({
    required this.id,
    required this.username,
    this.name,
    this.noHp,
    this.alamat,
    this.ktp,
    this.keterangan,
    required this.roleUser,
    required this.createdAt,
    this.updatedAt,
    this.surveyCount,
  });

  // Getters untuk role
  bool get isAdmin => roleUser == 1;
  bool get isSurveyor => roleUser == 2;

  String get roleName => roleUser == 1 ? 'Admin' : 'Surveyor';

  // From JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id_user'] ?? json['id'] ?? 0, // Backend uses 'id_user'
      username: json['username'] ?? '',
      name: json['name'],
      noHp: json['no_hp'],
      alamat: json['alamat'],
      ktp: json['ktp'],
      keterangan: json['keterangan'],
      roleUser: json['role_user'] ?? 2,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : json['create_user_date'] != null
          ? DateTime.parse(json['create_user_date'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      surveyCount: json['survey_count'],
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'no_hp': noHp,
      'alamat': alamat,
      'ktp': ktp,
      'keterangan': keterangan,
      'role_user': roleUser,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Copy with
  UserModel copyWith({
    int? id,
    String? username,
    String? noHp,
    String? alamat,
    String? ktp,
    String? keterangan,
    int? roleUser,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      ktp: ktp ?? this.ktp,
      keterangan: keterangan ?? this.keterangan,
      roleUser: roleUser ?? this.roleUser,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
