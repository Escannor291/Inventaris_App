import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user data from Firestore
  Future<UserModel?> getCurrentUserData() async {
    try {
      User? user = currentUser;
      if (user == null) return null;

      DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // Register with email and password (HANYA untuk admin pertama kali)
  // Setelah ada admin, semua user dibuat oleh admin
  Future<Map<String, dynamic>> registerFirstAdmin({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Create user
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user == null) {
        return {'success': false, 'message': 'Gagal membuat user'};
      }

      // Create user data in Firestore
      UserModel userModel = UserModel(
        uid: user.uid,
        email: email,
        name: name,
        role: 'admin',
        isApproved: true,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(userModel.toMap());

      return {
        'success': true,
        'message': 'Admin berhasil dibuat',
        'user': userModel
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Register user (guru atau kepala_sekolah) oleh admin
  Future<Map<String, dynamic>> registerUserByAdmin({
    required String email,
    required String password,
    required String name,
    required String role, // 'guru' atau 'kepala_sekolah'
    required String adminUid,
  }) async {
    try {
      // Verifikasi bahwa yang mendaftar adalah admin
      UserModel? admin = await getUserData(adminUid);
      if (admin == null || admin.role != 'admin') {
        return {
          'success': false,
          'message': 'Hanya admin yang dapat mendaftarkan user'
        };
      }

      // Validasi role
      if (role != 'guru' && role != 'kepala_sekolah') {
        return {
          'success': false,
          'message': 'Role harus guru atau kepala_sekolah'
        };
      }

      // Simpan user yang sedang login
      User? currentUser = _auth.currentUser;

      // Create user baru
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user == null) {
        return {'success': false, 'message': 'Gagal membuat user'};
      }

      // Create user data in Firestore
      UserModel userModel = UserModel(
        uid: user.uid,
        email: email,
        name: name,
        role: role,
        isApproved: true, // User yang dibuat admin langsung approved
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(userModel.toMap());

      // Sign out user baru dan sign in kembali admin
      await _auth.signOut();
      if (currentUser != null) {
        // Sign in kembali sebagai admin (perlu password admin)
        // Karena Firebase Auth tidak support multi-user session
      }

      return {
        'success': true,
        'message': 'User berhasil didaftarkan',
        'user': userModel
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Sign in with email and password
  Future<Map<String, dynamic>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user == null) {
        return {'success': false, 'message': 'Gagal login'};
      }

      // Get user data
      UserModel? userModel = await getUserData(user.uid);
      if (userModel == null) {
        return {'success': false, 'message': 'Data user tidak ditemukan'};
      }

      // Check if user is approved (untuk guru dan kepala sekolah)
      if (!userModel.isApproved && userModel.role != 'admin') {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'Akun Anda belum disetujui oleh admin'
        };
      }

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': userModel
      };
    } catch (e) {
      return {'success': false, 'message': 'Email atau password salah'};
    }
  }

  // Get user data by uid
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Update user approval status (untuk admin)
  Future<bool> updateUserApproval(String uid, bool isApproved) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'isApproved': isApproved,
      });
      return true;
    } catch (e) {
      print('Error updating user approval: $e');
      return false;
    }
  }

  // Get all users (untuk admin)
  Future<List<UserModel>> getAllUsers() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('users').get();
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // Get pending users (untuk admin)
  Future<List<UserModel>> getPendingUsers() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('isApproved', isEqualTo: false)
          .get();
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting pending users: $e');
      return [];
    }
  }

  // Update user data (untuk admin)
  Future<Map<String, dynamic>> updateUser({
    required String uid,
    required String name,
    required String email,
    required String role,
    required String adminUid,
  }) async {
    try {
      // Verifikasi admin
      UserModel? admin = await getUserData(adminUid);
      if (admin == null || admin.role != 'admin') {
        return {
          'success': false,
          'message': 'Hanya admin yang dapat mengupdate user'
        };
      }

      // Validasi role
      if (role != 'guru' && role != 'kepala_sekolah' && role != 'admin') {
        return {'success': false, 'message': 'Role tidak valid'};
      }

      await _firestore.collection('users').doc(uid).update({
        'name': name,
        'email': email,
        'role': role,
      });

      return {'success': true, 'message': 'User berhasil diupdate'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Delete user (untuk admin)
  Future<Map<String, dynamic>> deleteUser({
    required String uid,
    required String adminUid,
  }) async {
    try {
      // Verifikasi admin
      UserModel? admin = await getUserData(adminUid);
      if (admin == null || admin.role != 'admin') {
        return {
          'success': false,
          'message': 'Hanya admin yang dapat menghapus user'
        };
      }

      // Tidak bisa hapus diri sendiri
      if (uid == adminUid) {
        return {
          'success': false,
          'message': 'Tidak dapat menghapus akun sendiri'
        };
      }

      // Hapus dari Firestore
      await _firestore.collection('users').doc(uid).delete();

      // Note: Untuk menghapus dari Firebase Auth perlu Firebase Admin SDK
      // Di production, sebaiknya gunakan Cloud Function
      
      return {'success': true, 'message': 'User berhasil dihapus'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get users by role
  Future<List<UserModel>> getUsersByRole(String role) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: role)
          .get();
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting users by role: $e');
      return [];
    }
  }

  // Update user profile (nama, phone, photo)
  Future<Map<String, dynamic>> updateUserProfile({
    required String uid,
    required String name,
    String? phone,
    String? photoBase64,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'name': name,
        'phone': phone,
        'photoBase64': photoBase64,
      });

      return {'success': true, 'message': 'Profil berhasil diupdate'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Check if any admin user exists (TAMBAHKAN INI)
  Future<bool> hasAdminUser() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'admin')
          .limit(1)
          .get();
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking admin user: $e');
      return false;
    }
  }
}
