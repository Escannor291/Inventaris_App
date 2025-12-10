import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload image dari File (Mobile/Desktop)
  Future<String?> uploadItemImage(File imageFile, String itemId) async {
    try {
      print('📤 Uploading file: ${imageFile.path}');
      final ref = _storage.ref().child('items/$itemId/${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      print('⏳ Starting upload task...');
      final uploadTask = await ref.putFile(imageFile);
      
      print('🔗 Getting download URL...');
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      
      print('✅ Upload successful: $downloadUrl');
      return downloadUrl;
    } catch (e, stackTrace) {
      print('❌ Error uploading image: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  // Upload image dari Bytes (Web)
  Future<String?> uploadItemImageWeb(Uint8List imageBytes, String itemId, String fileName) async {
    try {
      print('📤 Uploading web image: $fileName (${imageBytes.length} bytes)');
      final ref = _storage.ref().child('items/$itemId/${DateTime.now().millisecondsSinceEpoch}_$fileName');
      
      print('⏳ Starting upload task...');
      final uploadTask = await ref.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      
      print('🔗 Getting download URL...');
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      
      print('✅ Upload successful: $downloadUrl');
      return downloadUrl;
    } catch (e, stackTrace) {
      print('❌ Error uploading web image: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  // Delete image
  Future<bool> deleteItemImage(String imageUrl) async {
    try {
      print('🗑️ Deleting image: $imageUrl');
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      print('✅ Image deleted successfully');
      return true;
    } catch (e, stackTrace) {
      print('❌ Error deleting image: $e');
      print('Stack trace: $stackTrace');
      return false;
    }
  }
}
