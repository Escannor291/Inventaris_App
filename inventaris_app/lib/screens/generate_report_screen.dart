import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/report_model.dart';
import '../services/inventory_service.dart';
import '../services/borrowing_service.dart';
import '../services/report_service.dart';
import '../services/mobile_download_service.dart';

class GenerateReportScreen extends StatefulWidget {
  final UserModel user;

  const GenerateReportScreen({super.key, required this.user});

  @override
  State<GenerateReportScreen> createState() => _GenerateReportScreenState();
}

class _GenerateReportScreenState extends State<GenerateReportScreen> {
  final InventoryService _inventoryService = InventoryService();
  final BorrowingService _borrowingService = BorrowingService();
  final ReportService _reportService = ReportService();
  
  DateTime _selectedMonth = DateTime.now();
  bool _isGenerating = false;

  Future<void> _selectMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
      });
    }
  }

  Future<void> _generateAndPreview() async {
    setState(() => _isGenerating = true);

    try {
      // Get data
      final itemsSnapshot = await _inventoryService.getAllItems().first;
      final borrowingsSnapshot = await _borrowingService.getAllBorrowings().first;

      // Generate PDF
      final pdfBytes = await _reportService.generateMonthlyReport(
        month: _selectedMonth,
        items: itemsSnapshot,
        borrowings: borrowingsSnapshot,
        schoolName: '',
      );

      setState(() => _isGenerating = false);

      // Preview PDF
      if (!mounted) return;
      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
        name: 'Laporan_${DateFormat('MMMM_yyyy').format(_selectedMonth)}.pdf',
      );
    } catch (e) {
      setState(() => _isGenerating = false);
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> _sendToKepsek() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kirim Laporan'),
        content: Text(
          'Kirim laporan bulan ${DateFormat('MMMM yyyy').format(_selectedMonth)} ke Kepala Sekolah?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isGenerating = true);

    try {
      // Get data
      final itemsSnapshot = await _inventoryService.getAllItems().first;
      final borrowingsSnapshot = await _borrowingService.getAllBorrowings().first;

      // Generate PDF
      final pdfBytes = await _reportService.generateMonthlyReport(
        month: _selectedMonth,
        items: itemsSnapshot,
        borrowings: borrowingsSnapshot,
        schoolName: '',
      );

      // Convert to base64
      final pdfBase64 = base64Encode(pdfBytes);

      // Save report
      final report = ReportModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Laporan Inventaris ${DateFormat('MMMM yyyy').format(_selectedMonth)}',
        month: _selectedMonth,
        createdBy: widget.user.uid,
        createdByName: widget.user.name,
        createdAt: DateTime.now(),
        pdfUrl: pdfBase64,
      );

      final result = await _reportService.saveReport(report: report);

      setState(() => _isGenerating = false);

      if (result['success']) {
        Fluttertoast.showToast(
          msg: 'Laporan berhasil dikirim ke Kepala Sekolah',
          backgroundColor: Colors.green,
        );
        if (!mounted) return;
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(
          msg: result['message'],
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      setState(() => _isGenerating = false);
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> _downloadPDF() async {
    setState(() => _isGenerating = true);

    try {
      // Get data
      final itemsSnapshot = await _inventoryService.getAllItems().first;
      final borrowingsSnapshot = await _borrowingService.getAllBorrowings().first;

      // Generate PDF
      final pdfBytes = await _reportService.generateMonthlyReport(
        month: _selectedMonth,
        items: itemsSnapshot,
        borrowings: borrowingsSnapshot,
        schoolName: '',
      );

      setState(() => _isGenerating = false);

      // Download file using mobile service
      final fileName = 'Laporan_${DateFormat('MMMM_yyyy').format(_selectedMonth)}.pdf';
      await MobileDownloadService.downloadPDF(
        context,
        pdfBytes,
        fileName,
      );
    } catch (e) {
      setState(() => _isGenerating = false);
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Laporan'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pilih Periode Laporan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _selectMonth,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('MMMM yyyy').format(_selectedMonth),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        const Text(
                          'Informasi Laporan',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('• Ringkasan inventaris'),
                    const Text('• Daftar barang lengkap'),
                    const Text('• Status peminjaman'),
                    const Text('• Kondisi barang'),
                  ],
                ),
              ),
            ),

            const Spacer(),

            if (_isGenerating)
              const Center(child: CircularProgressIndicator())
            else
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _generateAndPreview,
                      icon: const Icon(Icons.preview),
                      label: const Text('Preview Laporan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _downloadPDF,
                      icon: const Icon(Icons.download),
                      label: const Text('Download PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _sendToKepsek,
                      icon: const Icon(Icons.send),
                      label: const Text('Kirim ke Kepala Sekolah'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
