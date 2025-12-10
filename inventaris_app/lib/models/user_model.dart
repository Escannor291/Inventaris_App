class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role; // 'admin', 'guru', 'kepala_sekolah'
  final bool isApproved; // untuk approval guru oleh admin
  final DateTime createdAt;
  final String? photoBase64; // Tambahkan ini
  final String? phone; // Tambahkan ini

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.isApproved = false,
    required this.createdAt,
    this.photoBase64,
    this.phone,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
      'isApproved': isApproved,
      'createdAt': createdAt.toIso8601String(),
      'photoBase64': photoBase64,
      'phone': phone,
    };
  }

  // Create from Firestore
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? 'guru',
      isApproved: map['isApproved'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      photoBase64: map['photoBase64'],
      phone: map['phone'],
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? role,
    bool? isApproved,
    DateTime? createdAt,
    String? photoBase64,
    String? phone,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt ?? this.createdAt,
      photoBase64: photoBase64 ?? this.photoBase64,
      phone: phone ?? this.phone,
    );
  }
}
