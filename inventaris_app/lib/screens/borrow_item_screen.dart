import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/user_model.dart';
import '../models/item_model.dart';
import '../services/inventory_service.dart';
import '../services/borrowing_service.dart';

class BorrowItemScreen extends StatefulWidget {
  final UserModel user;

  const BorrowItemScreen({super.key, required this.user});

  @override
  State<BorrowItemScreen> createState() => _BorrowItemScreenState();
}

class _BorrowItemScreenState extends State<BorrowItemScreen> {
  final InventoryService _inventoryService = InventoryService();
  final BorrowingService _borrowingService = BorrowingService();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showBorrowDialog(ItemModel item) async {
    final quantityController = TextEditingController(text: '1');
    final locationController = TextEditingController();
    final notesController = TextEditingController();
    final durationController = TextEditingController();

    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pinjam ${item.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Stok tersedia: ${item.quantity}'),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Pinjam *',
                  hintText: 'Masukkan jumlah',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Dibawa ke *',
                  hintText: 'Contoh: Kelas 10A',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Durasi Peminjaman (hari) *',
                  hintText: 'Contoh: 7',
                  border: OutlineInputBorder(),
                  suffixText: 'hari',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  hintText: 'Keperluan peminjaman',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity < 1) {
                Fluttertoast.showToast(
                  msg: 'Jumlah tidak valid',
                  backgroundColor: Colors.red,
                );
                return;
              }

              if (quantity > item.quantity) {
                Fluttertoast.showToast(
                  msg: 'Stok tidak mencukupi',
                  backgroundColor: Colors.red,
                );
                return;
              }

              if (locationController.text.trim().isEmpty) {
                Fluttertoast.showToast(
                  msg: 'Lokasi harus diisi',
                  backgroundColor: Colors.red,
                );
                return;
              }

              final duration = int.tryParse(durationController.text);
              if (duration == null || duration < 1) {
                Fluttertoast.showToast(
                  msg: 'Durasi peminjaman tidak valid',
                  backgroundColor: Colors.red,
                );
                return;
              }

              Navigator.pop(context, true);

              // Process borrowing
              final result = await _borrowingService.borrowItem(
                itemId: item.id,
                itemName: item.name,
                quantity: quantity,
                userId: widget.user.uid,
                userName: widget.user.name,
                location: locationController.text.trim(),
                durationDays: duration,
                notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
              );

              if (result['success']) {
                Fluttertoast.showToast(
                  msg: 'Barang berhasil dipinjam',
                  backgroundColor: Colors.green,
                );
              } else {
                Fluttertoast.showToast(
                  msg: result['message'],
                  backgroundColor: Colors.red,
                );
              }
            },
            icon: const Icon(Icons.check),
            label: const Text('Pinjam'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pinjam Barang'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari barang...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // List Barang
          Expanded(
            child: StreamBuilder<List<ItemModel>>(
              stream: _inventoryService.getApprovedItems(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Tidak ada barang tersedia'),
                      ],
                    ),
                  );
                }

                // Filter berdasarkan search
                final items = snapshot.data!.where((item) {
                  if (_searchQuery.isEmpty) return true;
                  return item.name.toLowerCase().contains(_searchQuery) ||
                         item.location.toLowerCase().contains(_searchQuery);
                }).toList();

                if (items.isEmpty) {
                  return const Center(child: Text('Barang tidak ditemukan'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    ItemModel item = items[index];
                    final isAvailable = item.quantity > 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isAvailable 
                              ? Colors.green.shade100 
                              : Colors.red.shade100,
                          child: Icon(
                            Icons.inventory_2,
                            color: isAvailable 
                                ? Colors.green.shade700 
                                : Colors.red.shade700,
                          ),
                        ),
                        title: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Lokasi: ${item.location}'),
                            Text('Stok: ${item.quantity}'),
                            Text('Kondisi: ${item.condition}'),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: ElevatedButton(
                          onPressed: isAvailable 
                              ? () => _showBorrowDialog(item)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Pinjam'),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
