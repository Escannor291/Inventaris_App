import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/borrowing_model.dart';
import '../services/borrowing_service.dart';

class BorrowingListScreen extends StatefulWidget {
  final UserModel user;

  const BorrowingListScreen({super.key, required this.user});

  @override
  State<BorrowingListScreen> createState() => _BorrowingListScreenState();
}

class _BorrowingListScreenState extends State<BorrowingListScreen> {
  final BorrowingService _borrowingService = BorrowingService();
  String _filterStatus = 'all'; // all, borrowed, returned

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Peminjaman'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Semua'),
                    selected: _filterStatus == 'all',
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _filterStatus = 'all';
                        });
                      }
                    },
                    selectedColor: Colors.blue.shade100,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Dipinjam'),
                    selected: _filterStatus == 'borrowed',
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _filterStatus = 'borrowed';
                        });
                      }
                    },
                    selectedColor: Colors.orange.shade100,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Dikembalikan'),
                    selected: _filterStatus == 'returned',
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _filterStatus = 'returned';
                        });
                      }
                    },
                    selectedColor: Colors.green.shade100,
                  ),
                ],
              ),
            ),
          ),

          // List Peminjaman
          Expanded(
            child: StreamBuilder<List<BorrowingModel>>(
              stream: _borrowingService.getAllBorrowings(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_outlined, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Belum ada data peminjaman'),
                      ],
                    ),
                  );
                }

                // Filter berdasarkan status
                List<BorrowingModel> filteredBorrowings = snapshot.data!;
                if (_filterStatus != 'all') {
                  filteredBorrowings = snapshot.data!
                      .where((b) => b.status == _filterStatus)
                      .toList();
                }

                if (filteredBorrowings.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada data untuk filter ini'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredBorrowings.length,
                  itemBuilder: (context, index) {
                    BorrowingModel borrowing = filteredBorrowings[index];
                    return _buildBorrowingCard(borrowing);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBorrowingCard(BorrowingModel borrowing) {
    Color statusColor = borrowing.status == 'borrowed'
        ? Colors.orange
        : Colors.green;

    bool isOverdue = borrowing.status == 'borrowed' && 
                     DateTime.now().isAfter(borrowing.dueDate);

    if (isOverdue) {
      statusColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(
            borrowing.status == 'borrowed'
                ? (isOverdue ? Icons.warning : Icons.shopping_cart)
                : Icons.check_circle,
            color: statusColor,
          ),
        ),
        title: Text(
          borrowing.itemName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Peminjam: ${borrowing.borrowedByName}'),
            Text('Jumlah: ${borrowing.quantity}'),
            Text('Lokasi: ${borrowing.location}'),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isOverdue
                ? 'Terlambat'
                : borrowing.status == 'borrowed'
                    ? 'Dipinjam'
                    : 'Dikembalikan',
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                  'Tanggal Pinjam',
                  DateFormat('dd MMM yyyy, HH:mm').format(borrowing.borrowedAt),
                  Icons.calendar_today,
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  'Durasi',
                  '${borrowing.durationDays} hari',
                  Icons.schedule,
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  'Jatuh Tempo',
                  DateFormat('dd MMM yyyy').format(borrowing.dueDate),
                  Icons.event,
                  isWarning: isOverdue,
                ),
                if (borrowing.returnedAt != null) ...[
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Tanggal Kembali',
                    DateFormat('dd MMM yyyy, HH:mm').format(borrowing.returnedAt!),
                    Icons.assignment_return,
                  ),
                ],
                if (borrowing.notes != null && borrowing.notes!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Catatan',
                    borrowing.notes!,
                    Icons.note,
                  ),
                ],
                if (isOverdue) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red.shade700, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Peminjaman melewati batas waktu!',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, {bool isWarning = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: isWarning ? Colors.red : Colors.grey.shade600,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isWarning ? Colors.red : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
