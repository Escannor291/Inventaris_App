class ReportModel {
  final String id;
  final String title;
  final DateTime month;
  final String createdBy;
  final String createdByName;
  final DateTime createdAt;
  final String pdfUrl; // URL PDF di Firestore atau base64
  final String status; // sent, read
  final DateTime? readAt;

  ReportModel({
    required this.id,
    required this.title,
    required this.month,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
    required this.pdfUrl,
    this.status = 'sent',
    this.readAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'month': month.toIso8601String(),
      'createdBy': createdBy,
      'createdByName': createdByName,
      'createdAt': createdAt.toIso8601String(),
      'pdfUrl': pdfUrl,
      'status': status,
      'readAt': readAt?.toIso8601String(),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      month: DateTime.parse(map['month']),
      createdBy: map['createdBy'] ?? '',
      createdByName: map['createdByName'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      pdfUrl: map['pdfUrl'] ?? '',
      status: map['status'] ?? 'sent',
      readAt: map['readAt'] != null ? DateTime.parse(map['readAt']) : null,
    );
  }
}
