class BorrowingModel {
  final String id;
  final String itemId;
  final String itemName;
  final int quantity;
  final String borrowedBy;
  final String borrowedByName;
  final DateTime borrowedAt;
  final DateTime? returnedAt;
  final String status; // borrowed, returned
  final String? notes;
  final String location;
  final int durationDays;
  final DateTime dueDate;

  BorrowingModel({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.borrowedBy,
    required this.borrowedByName,
    required this.borrowedAt,
    this.returnedAt,
    this.status = 'borrowed',
    this.notes,
    required this.location,
    required this.durationDays,
    required this.dueDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'itemName': itemName,
      'quantity': quantity,
      'borrowedBy': borrowedBy,
      'borrowedByName': borrowedByName,
      'borrowedAt': borrowedAt.toIso8601String(),
      'returnedAt': returnedAt?.toIso8601String(),
      'status': status,
      'notes': notes,
      'location': location,
      'durationDays': durationDays,
      'dueDate': dueDate.toIso8601String(),
    };
  }

  factory BorrowingModel.fromMap(Map<String, dynamic> map) {
    return BorrowingModel(
      id: map['id'] ?? '',
      itemId: map['itemId'] ?? '',
      itemName: map['itemName'] ?? '',
      quantity: map['quantity'] ?? 0,
      borrowedBy: map['borrowedBy'] ?? '',
      borrowedByName: map['borrowedByName'] ?? '',
      borrowedAt: DateTime.parse(map['borrowedAt']),
      returnedAt: map['returnedAt'] != null ? DateTime.parse(map['returnedAt']) : null,
      status: map['status'] ?? 'borrowed',
      notes: map['notes'],
      location: map['location'] ?? '',
      durationDays: map['durationDays'] ?? 7,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : DateTime.now().add(const Duration(days: 7)),
    );
  }
}
