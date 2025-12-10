import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';
import '../services/mobile_download_service.dart';

class ViewReportsScreen extends StatefulWidget {
  final UserModel user;

  const ViewReportsScreen({super.key, required this.user});

  @override
  State<ViewReportsScreen> createState() => _ViewReportsScreenState();
}

class _ViewReportsScreenState extends State<ViewReportsScreen> {
  final ReportService _reportService = ReportService();

  Future<void> _downloadReport(ReportModel report) async {
    try {
      // Decode base64 to bytes
      final pdfBytes = base64Decode(report.pdfUrl);

      // Download using mobile service
      final fileName = '${report.title}.pdf';
      await MobileDownloadService.downloadPDF(
        context,
        pdfBytes,
        fileName,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _viewReport(ReportModel report) async {
    try {
      // Decode base64 to bytes
      final pdfBytes = base64Decode(report.pdfUrl);

      // Mark as read
      await _reportService.markAsRead(report.id);

      // Show PDF
      if (!mounted) return;
      await Printing.layoutPdf(
        onLayout: (format) async => Uint8List.fromList(pdfBytes),
        name: '${report.title}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Inventaris'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: _reportService.getAllReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Belum ada laporan'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              ReportModel report = snapshot.data![index];
              final isRead = report.status == 'read';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isRead 
                        ? Colors.grey.shade300 
                        : Colors.purple.shade100,
                    child: Icon(
                      Icons.description,
                      color: isRead 
                          ? Colors.grey.shade600 
                          : Colors.purple.shade700,
                    ),
                  ),
                  title: Text(
                    report.title,
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dari: ${report.createdByName}'),
                      Text(
                        'Dikirim: ${DateFormat('dd MMM yyyy HH:mm').format(report.createdAt)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      if (isRead && report.readAt != null)
                        Text(
                          'Dibaca: ${DateFormat('dd MMM yyyy HH:mm').format(report.readAt!)}',
                          style: TextStyle(fontSize: 11, color: Colors.green.shade700),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.download),
                        color: Colors.green.shade700,
                        onPressed: () => _downloadReport(report),
                        tooltip: 'Download PDF',
                      ),
                      Icon(
                        isRead ? Icons.mark_email_read : Icons.mark_email_unread,
                        color: isRead ? Colors.grey : Colors.orange,
                      ),
                    ],
                  ),
                  onTap: () => _viewReport(report),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
