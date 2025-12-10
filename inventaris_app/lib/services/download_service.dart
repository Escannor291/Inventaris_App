import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'dart:html' as html show Blob, Url, AnchorElement, document;

abstract class DownloadService {
  static Future<void> downloadFile(Uint8List bytes, String fileName) async {
    if (kIsWeb) {
      // Use web-specific implementation
      await _downloadFileWeb(bytes, fileName);
    } else {
      // Use mobile-specific implementation
      await _downloadFileMobile(bytes, fileName);
    }
  }

  static Future<void> _downloadFileWeb(Uint8List bytes, String fileName) async {
    if (kIsWeb) {
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..style.display = 'none'
        ..download = fileName;
      html.document.body?.children.add(anchor);
      
      anchor.click();
      
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    }
  }

  static Future<void> _downloadFileMobile(Uint8List bytes, String fileName) async {
    try {
      // Try using path_provider and permission_handler
      final path = await _getMobileDownloadPath();
      if (path != null) {
        final file = io.File('$path/$fileName');
        await file.writeAsBytes(bytes);
      } else {
        // Fallback: show share dialog
        await _shareFile(bytes, fileName);
      }
    } catch (e) {
      // Fallback: show share dialog
      await _shareFile(bytes, fileName);
    }
  }

  static Future<String?> _getMobileDownloadPath() async {
    try {
      // This will be implemented if path_provider is available
      return null; // For now, return null to use share fallback
    } catch (e) {
      return null;
    }
  }

  static Future<void> _shareFile(Uint8List bytes, String fileName) async {
    try {
      // This will be implemented if share_plus is available
      // For now, we'll just show an error message
      throw Exception('File sharing not implemented');
    } catch (e) {
      throw Exception('Cannot download file on this platform');
    }
  }
}
