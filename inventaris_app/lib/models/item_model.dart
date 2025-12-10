class ItemModel {
  final String id;
  final String name;
  final int quantity;
  final String location; // lab/kelas
  final String condition; // baik, rusak, dll
  final String addedBy; // uid guru/staff yang menambahkan
  final String? addedByName;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String status; // pending_admin, pending_kepsek, approved, rejected
  final String? reviewedBy; // uid admin yang review
  final String? imageBase64; // Ganti dari imageUrl ke imageBase64
  final String? rejectionReason; // Alasan penolakan
  final String? adminApprovedBy; // UID admin yang approve
  final DateTime? adminApprovedAt; // Waktu admin approve
  final String? kepsekApprovedBy; // UID kepala sekolah yang approve
  final DateTime? kepsekApprovedAt; // Waktu kepala sekolah approve

  ItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.location,
    required this.condition,
    required this.addedBy,
    this.addedByName,
    required this.createdAt,
    this.updatedAt,
    this.status = 'pending_admin', // Default pending admin
    this.reviewedBy,
    this.imageBase64,
    this.rejectionReason,
    this.adminApprovedBy,
    this.adminApprovedAt,
    this.kepsekApprovedBy,
    this.kepsekApprovedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'location': location,
      'condition': condition,
      'addedBy': addedBy,
      'addedByName': addedByName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'status': status,
      'reviewedBy': reviewedBy,
      'imageBase64': imageBase64,
      'rejectionReason': rejectionReason,
      'adminApprovedBy': adminApprovedBy,
      'adminApprovedAt': adminApprovedAt?.toIso8601String(),
      'kepsekApprovedBy': kepsekApprovedBy,
      'kepsekApprovedAt': kepsekApprovedAt?.toIso8601String(),
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? 0,
      location: map['location'] ?? '',
      condition: map['condition'] ?? '',
      addedBy: map['addedBy'] ?? '',
      addedByName: map['addedByName'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
      status: map['status'] ?? 'pending_admin',
      reviewedBy: map['reviewedBy'],
      imageBase64: map['imageBase64'],
      rejectionReason: map['rejectionReason'],
      adminApprovedBy: map['adminApprovedBy'],
      adminApprovedAt: map['adminApprovedAt'] != null ? DateTime.parse(map['adminApprovedAt']) : null,
      kepsekApprovedBy: map['kepsekApprovedBy'],
      kepsekApprovedAt: map['kepsekApprovedAt'] != null ? DateTime.parse(map['kepsekApprovedAt']) : null,
    );
  }

  ItemModel copyWith({
    String? id,
    String? name,
    int? quantity,
    String? location,
    String? condition,
    String? addedBy,
    String? addedByName,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? status,
    String? reviewedBy,
    String? imageBase64,
    String? rejectionReason,
    String? adminApprovedBy,
    DateTime? adminApprovedAt,
    String? kepsekApprovedBy,
    DateTime? kepsekApprovedAt,
  }) {
    return ItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      location: location ?? this.location,
      condition: condition ?? this.condition,
      addedBy: addedBy ?? this.addedBy,
      addedByName: addedByName ?? this.addedByName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      imageBase64: imageBase64 ?? this.imageBase64,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      adminApprovedBy: adminApprovedBy ?? this.adminApprovedBy,
      adminApprovedAt: adminApprovedAt ?? this.adminApprovedAt,
      kepsekApprovedBy: kepsekApprovedBy ?? this.kepsekApprovedBy,
      kepsekApprovedAt: kepsekApprovedAt ?? this.kepsekApprovedAt,
    );
  }
}
