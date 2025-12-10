import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/report_model.dart';
import '../models/item_model.dart';
import '../models/borrowing_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generate PDF Report
  Future<Uint8List> generateMonthlyReport({
    required DateTime month,
    required List<ItemModel> items,
    required List<BorrowingModel> borrowings,
    required String schoolName, // Parameter tetap ada tapi tidak digunakan
  }) async {
    final pdf = pw.Document();

    // Format bulan
    final monthName = DateFormat('MMMM yyyy').format(month);

    // Hitung statistik
    final totalItems = items.where((item) => item.status == 'approved').length;
    
    final totalQuantity = items
        .where((item) => item.status == 'approved')
        .fold<int>(0, (sum, item) => sum + item.quantity);
    
    final totalBorrowed = borrowings
        .where((b) => b.status == 'borrowed')
        .fold<int>(0, (sum, b) => sum + b.quantity);
    
    // Kondisi barang
    final goodCondition = items
        .where((item) => item.status == 'approved' && item.condition == 'Baik')
        .length;
    final lightDamage = items
        .where((item) => item.status == 'approved' && item.condition == 'Rusak Ringan')
        .length;
    final heavyDamage = items
        .where((item) => item.status == 'approved' && item.condition == 'Rusak Berat')
        .length;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // Header - HAPUS nama sekolah
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'LAPORAN INVENTARIS BULANAN',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  monthName,
                  style: const pw.TextStyle(fontSize: 14),
                ),
                pw.Divider(thickness: 2),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Ringkasan
          pw.Text(
            'RINGKASAN',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          
          pw.Table(
            border: pw.TableBorder.all(),
            children: [
              _buildTableRow('Total Jenis Barang', totalItems.toString()),
              _buildTableRow('Total Quantity', '$totalQuantity unit'),
              _buildTableRow('Sedang Dipinjam', '$totalBorrowed unit'),
              _buildTableRow('Kondisi Baik', '$goodCondition barang'),
              _buildTableRow('Kondisi Rusak Ringan', '$lightDamage barang'),
              _buildTableRow('Kondisi Rusak Berat', '$heavyDamage barang'),
            ],
          ),

          pw.SizedBox(height: 30),

          // Daftar Barang
          pw.Text(
            'DAFTAR INVENTARIS',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),

          pw.Table(
            border: pw.TableBorder.all(),
            columnWidths: {
              0: const pw.FlexColumnWidth(1),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(1.5),
              4: const pw.FlexColumnWidth(2),
            },
            children: [
              // Header
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _buildTableCell('No', isHeader: true),
                  _buildTableCell('Nama Barang', isHeader: true),
                  _buildTableCell('Lokasi', isHeader: true),
                  _buildTableCell('Qty', isHeader: true),
                  _buildTableCell('Kondisi', isHeader: true),
                ],
              ),
              // Data
              ...items
                  .where((item) => item.status == 'approved')
                  .toList()
                  .asMap()
                  .entries
                  .map((entry) {
                final index = entry.key + 1;
                final item = entry.value;
                return pw.TableRow(
                  children: [
                    _buildTableCell(index.toString()),
                    _buildTableCell(item.name),
                    _buildTableCell(item.location),
                    _buildTableCell(item.quantity.toString()),
                    _buildTableCell(item.condition),
                  ],
                );
              }),
            ],
          ),

          pw.SizedBox(height: 30),

          // Peminjaman Aktif
          pw.Text(
            'PEMINJAMAN AKTIF',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),

          if (borrowings.where((b) => b.status == 'borrowed').isEmpty)
            pw.Text('Tidak ada peminjaman aktif')
          else
            pw.Table(
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FlexColumnWidth(1),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(1.5),
                4: const pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  children: [
                    _buildTableCell('No', isHeader: true),
                    _buildTableCell('Barang', isHeader: true),
                    _buildTableCell('Peminjam', isHeader: true),
                    _buildTableCell('Qty', isHeader: true),
                    _buildTableCell('Tgl Pinjam', isHeader: true),
                  ],
                ),
                ...borrowings
                    .where((b) => b.status == 'borrowed')
                    .toList()
                    .asMap()
                    .entries
                    .map((entry) {
                  final index = entry.key + 1;
                  final borrowing = entry.value;
                  return pw.TableRow(
                    children: [
                      _buildTableCell(index.toString()),
                      _buildTableCell(borrowing.itemName),
                      _buildTableCell(borrowing.borrowedByName),
                      _buildTableCell(borrowing.quantity.toString()),
                      _buildTableCell(
                        DateFormat('dd/MM/yyyy').format(borrowing.borrowedAt),
                      ),
                    ],
                  );
                }),
              ],
            ),

          pw.SizedBox(height: 40),

          // Footer
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Dicetak tanggal:'),
                  // GANTI ke English
                  pw.Text(DateFormat('dd MMMM yyyy').format(DateTime.now())),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Mengetahui,'),
                  pw.SizedBox(height: 50),
                  pw.Text('_____________________'),
                  pw.Text('Admin / Staff TU'),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.TableRow _buildTableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(value),
        ),
      ],
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  // Save report ke Firestore
  Future<Map<String, dynamic>> saveReport({
    required ReportModel report,
  }) async {
    try {
      await _firestore.collection('reports').doc(report.id).set(report.toMap());
      return {'success': true, 'message': 'Laporan berhasil dikirim'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get all reports
  Stream<List<ReportModel>> getAllReports() {
    return _firestore
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ReportModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Mark report as read
  Future<void> markAsRead(String reportId) async {
    await _firestore.collection('reports').doc(reportId).update({
      'status': 'read',
      'readAt': DateTime.now().toIso8601String(),
    });
  }
}
