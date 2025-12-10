import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/borrowing_model.dart';
import '../models/item_model.dart';

class BorrowingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Pinjam barang
  Future<Map<String, dynamic>> borrowItem({
    required String itemId,
    required String itemName,
    required int quantity,
    required String userId,
    required String userName,
    required String location,
    required int durationDays,
    String? notes,
  }) async {
    try {
      // Cek stok barang
      final itemDoc = await _firestore.collection('items').doc(itemId).get();
      if (!itemDoc.exists) {
        return {'success': false, 'message': 'Barang tidak ditemukan'};
      }

      final ItemModel item = ItemModel.fromMap(itemDoc.data()!);
      if (item.quantity < quantity) {
        return {'success': false, 'message': 'Stok tidak mencukupi. Tersedia: ${item.quantity}'};
      }

      // Buat ID borrowing
      final borrowingId = DateTime.now().millisecondsSinceEpoch.toString();
      final now = DateTime.now();
      final dueDate = now.add(Duration(days: durationDays));

      // Simpan data peminjaman
      final borrowing = BorrowingModel(
        id: borrowingId,
        itemId: itemId,
        itemName: itemName,
        quantity: quantity,
        borrowedBy: userId,
        borrowedByName: userName,
        borrowedAt: now,
        status: 'borrowed',
        notes: notes,
        location: location,
        durationDays: durationDays,
        dueDate: dueDate,
      );

      await _firestore.collection('borrowings').doc(borrowingId).set(borrowing.toMap());

      // Kurangi stok barang
      await _firestore.collection('items').doc(itemId).update({
        'quantity': item.quantity - quantity,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      return {'success': true, 'message': 'Barang berhasil dipinjam'};
    } catch (e) {
      print('Error borrowing item: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // Kembalikan barang
  Future<Map<String, dynamic>> returnItem(String borrowingId) async {
    try {
      // Get borrowing data
      final borrowingDoc = await _firestore.collection('borrowings').doc(borrowingId).get();
      if (!borrowingDoc.exists) {
        return {'success': false, 'message': 'Data peminjaman tidak ditemukan'};
      }

      final BorrowingModel borrowing = BorrowingModel.fromMap(borrowingDoc.data()!);

      // Update status peminjaman
      await _firestore.collection('borrowings').doc(borrowingId).update({
        'status': 'returned',
        'returnedAt': DateTime.now().toIso8601String(),
      });

      // Tambah kembali stok barang
      final itemDoc = await _firestore.collection('items').doc(borrowing.itemId).get();
      if (itemDoc.exists) {
        final ItemModel item = ItemModel.fromMap(itemDoc.data()!);
        await _firestore.collection('items').doc(borrowing.itemId).update({
          'quantity': item.quantity + borrowing.quantity,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }

      return {'success': true, 'message': 'Barang berhasil dikembalikan'};
    } catch (e) {
      print('Error returning item: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get borrowed items by user
  Stream<List<BorrowingModel>> getUserBorrowings(String userId) {
    return _firestore
        .collection('borrowings')
        .where('borrowedBy', isEqualTo: userId)
        .orderBy('borrowedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BorrowingModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get active borrowings by user
  Stream<List<BorrowingModel>> getActiveBorrowings(String userId) {
    return _firestore
        .collection('borrowings')
        .where('borrowedBy', isEqualTo: userId)
        .where('status', isEqualTo: 'borrowed')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BorrowingModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get all borrowings (for admin)
  Stream<List<BorrowingModel>> getAllBorrowings() {
    return _firestore
        .collection('borrowings')
        .orderBy('borrowedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BorrowingModel.fromMap(doc.data()))
          .toList();
    });
  }
}
