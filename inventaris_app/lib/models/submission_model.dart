class SubmissionModel {
  final String id;
  final String itemName;
  final int quantity;
  final String location;
  final String reason; // alasan pengajuan
  final String submittedBy; // uid guru
  final String? submittedByName;
  final DateTime submittedAt;
  final String status; // pending, approved, rejected
  final String? reviewedBy; // uid admin/kepala sekolah
  final String? reviewedByName;
  final DateTime? reviewedAt;
  final String? reviewNote;

  SubmissionModel({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.location,
    required this.reason,
    required this.submittedBy,
    this.submittedByName,
    required this.submittedAt,
    this.status = 'pending',
    this.reviewedBy,
    this.reviewedByName,
    this.reviewedAt,
    this.reviewNote,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemName': itemName,
      'quantity': quantity,
      'location': location,
      'reason': reason,
      'submittedBy': submittedBy,
      'submittedByName': submittedByName,
      'submittedAt': submittedAt.toIso8601String(),
      'status': status,
      'reviewedBy': reviewedBy,
      'reviewedByName': reviewedByName,
      'reviewedAt': reviewedAt?.toIso8601String(),
      'reviewNote': reviewNote,
    };
  }

  factory SubmissionModel.fromMap(Map<String, dynamic> map) {
    return SubmissionModel(
      id: map['id'] ?? '',
      itemName: map['itemName'] ?? '',
      quantity: map['quantity'] ?? 0,
      location: map['location'] ?? '',
      reason: map['reason'] ?? '',
      submittedBy: map['submittedBy'] ?? '',
      submittedByName: map['submittedByName'],
      submittedAt: DateTime.parse(map['submittedAt']),
      status: map['status'] ?? 'pending',
      reviewedBy: map['reviewedBy'],
      reviewedByName: map['reviewedByName'],
      reviewedAt: map['reviewedAt'] != null ? DateTime.parse(map['reviewedAt']) : null,
      reviewNote: map['reviewNote'],
    );
  }
}
