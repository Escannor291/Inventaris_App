import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

class InventoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add item
  Future<Map<String, dynamic>> addItem(ItemModel item) async {
    try {
      print('🔥 Firestore: Adding item with status: ${item.status}');
      await _firestore.collection('items').doc(item.id).set(item.toMap());
      print('✅ Firestore: Item added successfully');
      return {'success': true, 'message': 'Barang berhasil ditambahkan'};
    } catch (e) {
      print('❌ Firestore error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // Update item
  Future<Map<String, dynamic>> updateItem(ItemModel item) async {
    try {
      await _firestore.collection('items').doc(item.id).update(item.toMap());
      return {'success': true, 'message': 'Barang berhasil diupdate'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Delete item
  Future<Map<String, dynamic>> deleteItem(String itemId) async {
    try {
      await _firestore.collection('items').doc(itemId).delete();
      return {'success': true, 'message': 'Barang berhasil dihapus'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get all items
  Stream<List<ItemModel>> getAllItems() {
    return _firestore.collection('items').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get approved items
  Stream<List<ItemModel>> getApprovedItems() {
    return _firestore
        .collection('items')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get pending items
  Stream<List<ItemModel>> getPendingItems() {
    return _firestore
        .collection('items')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get items by user
  Stream<List<ItemModel>> getItemsByUser(String userId) {
    return _firestore
        .collection('items')
        .where('addedBy', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Approve item
  Future<Map<String, dynamic>> approveItem(String itemId, String reviewerId) async {
    try {
      await _firestore.collection('items').doc(itemId).update({
        'status': 'approved',
        'reviewedBy': reviewerId,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return {'success': true, 'message': 'Barang berhasil disetujui'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Reject item
  Future<Map<String, dynamic>> rejectItem(String itemId, String reviewerId) async {
    try {
      await _firestore.collection('items').doc(itemId).update({
        'status': 'rejected',
        'reviewedBy': reviewerId,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return {'success': true, 'message': 'Barang ditolak'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Admin approve - kirim ke kepala sekolah
  Future<Map<String, dynamic>> adminApproveItem(String itemId, String adminUid, String adminName) async {
    try {
      await _firestore.collection('items').doc(itemId).update({
        'status': 'pending_kepsek',
        'adminApprovedBy': adminUid,
        'adminApprovedAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return {'success': true, 'message': 'Pengajuan diteruskan ke Kepala Sekolah'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Kepala Sekolah approve final
  Future<Map<String, dynamic>> kepsekApproveItem(String itemId, String kepsekUid, String kepsekName) async {
    try {
      await _firestore.collection('items').doc(itemId).update({
        'status': 'approved',
        'kepsekApprovedBy': kepsekUid,
        'kepsekApprovedAt': DateTime.now().toIso8601String(),
        'reviewedBy': kepsekUid,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return {'success': true, 'message': 'Pengajuan berhasil disetujui dan barang bisa dibeli'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Reject dengan alasan
  Future<Map<String, dynamic>> rejectItemWithReason(
    String itemId, 
    String reviewerId, 
    String reviewerName,
    String reason,
  ) async {
    try {
      await _firestore.collection('items').doc(itemId).update({
        'status': 'rejected',
        'reviewedBy': reviewerId,
        'rejectionReason': reason,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return {'success': true, 'message': 'Pengajuan ditolak'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get items pending untuk admin (PASTIKAN METHOD INI ADA)
  Stream<List<ItemModel>> getPendingAdminItems() {
    print('📡 Fetching items with status: pending_admin');
    return _firestore
        .collection('items')
        .where('status', isEqualTo: 'pending_admin')
        .snapshots()
        .map((snapshot) {
      print('📦 Found ${snapshot.docs.length} items with status pending_admin');
      return snapshot.docs
          .map((doc) {
            print('📄 Item: ${doc.data()['name']} - Status: ${doc.data()['status']}');
            return ItemModel.fromMap(doc.data());
          })
          .toList();
    });
  }

  // Get items pending untuk kepala sekolah
  Stream<List<ItemModel>> getPendingKepsekItems() {
    print('📡 Fetching items with status: pending_kepsek');
    return _firestore
        .collection('items')
        .where('status', isEqualTo: 'pending_kepsek')
        .snapshots()
        .map((snapshot) {
      print('📦 Found ${snapshot.docs.length} items with status pending_kepsek');
      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data()))
          .toList();
    });
  }
}
