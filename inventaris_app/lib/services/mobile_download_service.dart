import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class MobileDownloadService {
  static Future<bool> downloadPDF(
    BuildContext context,
    Uint8List pdfBytes, 
    String fileName,
  ) async {
    try {
      // Request storage permission
      final permission = await _requestStoragePermission();
      if (!permission) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Izin penyimpanan diperlukan untuk download'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return false;
      }

      // Get downloads directory
      Directory? directory;
      if (Platform.isAndroid) {
        try {
          // Try to get the Downloads directory
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            // Fallback to external storage directory
            directory = await getExternalStorageDirectory();
          }
        } catch (e) {
          // Fallback to external storage directory
          directory = await getExternalStorageDirectory();
        }
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Tidak dapat mengakses folder penyimpanan');
      }

      // Ensure directory exists
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Create file
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(pdfBytes);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF berhasil disimpan ke ${file.path}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }

      return true;
    } catch (e) {
      debugPrint('Download error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal download PDF: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return false;
    }
  }

  static Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      // For Android 11+ (API 30+)
      if (await Permission.manageExternalStorage.isGranted) {
        return true;
      }
      
      // Request manage external storage for Android 11+
      if (await Permission.manageExternalStorage.request().isGranted) {
        return true;
      }
      
      // Fallback to storage permission for older Android versions
      final storagePermission = await Permission.storage.request();
      return storagePermission.isGranted;
    }
    return true; // iOS doesn't need explicit permission for app documents
  }
}
