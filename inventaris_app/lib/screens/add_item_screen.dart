import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../models/user_model.dart';
import '../models/item_model.dart';
import '../services/inventory_service.dart';

class AddItemScreen extends StatefulWidget {
  final UserModel user;

  const AddItemScreen({super.key, required this.user});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _locationController = TextEditingController();
  final InventoryService _inventoryService = InventoryService();
  final ImagePicker _picker = ImagePicker();
  
  String _selectedCondition = 'Baik';
  bool _isLoading = false;
  File? _selectedImage;
  Uint8List? _webImage;
  String? _imageBase64;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // Convert image to Base64
  Future<String?> _convertImageToBase64(dynamic image) async {
    try {
      Uint8List? bytes;
      
      if (kIsWeb && _webImage != null) {
        bytes = _webImage;
      } else if (!kIsWeb && _selectedImage != null) {
        bytes = await _selectedImage!.readAsBytes();
      }

      if (bytes == null) return null;

      // Compress image jika terlalu besar (max 500KB)
      if (bytes.length > 500000) {
        print('🗜️ Compressing image from ${bytes.length} bytes...');
        final compressed = await FlutterImageCompress.compressWithList(
          bytes,
          minHeight: 800,
          minWidth: 800,
          quality: 70,
        );
        bytes = Uint8List.fromList(compressed);
        print('✅ Compressed to ${bytes.length} bytes');
      }

      // Convert to base64
      final base64String = base64Encode(bytes);
      print('📦 Image size: ${bytes.length} bytes, Base64 length: ${base64String.length}');
      
      return base64String;
    } catch (e) {
      print('❌ Error converting image: $e');
      return null;
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );

      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _webImage = bytes;
          });
        } else {
          setState(() {
            _selectedImage = File(image.path);
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Gagal memilih gambar: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> _takePicture() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );

      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _webImage = bytes;
          });
        } else {
          setState(() {
            _selectedImage = File(image.path);
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Gagal mengambil foto: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Sumber Gambar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _takePicture();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final itemId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Convert image to Base64 jika ada
      if (_webImage != null || _selectedImage != null) {
        print('🔄 Converting image to Base64...');
        _imageBase64 = await _convertImageToBase64(null);
        
        if (_imageBase64 != null) {
          print('✅ Image converted successfully');
        } else {
          print('⚠️ Failed to convert image');
        }
      }

      print('💾 Saving item to Firestore...');
      
      // PERBAIKAN: Set status yang benar berdasarkan role
      String itemStatus;
      if (widget.user.role == 'admin') {
        itemStatus = 'approved'; // Admin langsung approved
      } else {
        itemStatus = 'pending_admin'; // Guru/Staff pending ke admin
      }
      
      print('📝 Item status: $itemStatus for role: ${widget.user.role}');
      
      final item = ItemModel(
        id: itemId,
        name: _nameController.text.trim(),
        quantity: int.parse(_quantityController.text),
        location: _locationController.text.trim(),
        condition: _selectedCondition,
        addedBy: widget.user.uid,
        addedByName: widget.user.name,
        createdAt: DateTime.now(),
        status: itemStatus, // Gunakan status yang sudah ditentukan
        imageBase64: _imageBase64,
      );

      final result = await _inventoryService.addItem(item);

      setState(() => _isLoading = false);

      if (result['success']) {
        print('✅ Item saved successfully with status: $itemStatus');
        Fluttertoast.showToast(
          msg: widget.user.role == 'admin'
              ? 'Barang berhasil ditambahkan'
              : 'Pengajuan berhasil dikirim ke Admin untuk diverifikasi',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_LONG,
        );

        if (!mounted) return;
        Navigator.pop(context);
      } else {
        print('❌ Failed to save item: ${result['message']}');
        Fluttertoast.showToast(
          msg: result['message'],
          backgroundColor: Colors.red,
        );
      }
    } catch (e, stackTrace) {
      print('❌ Error in _handleSubmit: $e');
      print('Stack trace: $stackTrace');
      setState(() => _isLoading = false);
      Fluttertoast.showToast(
        msg: 'Terjadi kesalahan: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user.role == 'admin' 
            ? 'Tambah Barang' 
            : 'Ajukan Barang Baru'),
        backgroundColor: widget.user.role == 'admin' 
            ? Colors.blue.shade700 
            : Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.user.role != 'admin')
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pengajuan akan diverifikasi oleh Admin/Kepala Sekolah',
                          style: TextStyle(color: Colors.orange.shade900),
                        ),
                      ),
                    ],
                  ),
                ),

              // Foto Barang Section
              const Text(
                'Foto Barang',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: _buildImagePreview(),
                ),
              ),
              if (_selectedImage != null || _webImage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedImage = null;
                        _webImage = null;
                        _imageBase64 = null;
                      });
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text('Hapus Foto', 
                        style: TextStyle(color: Colors.red)),
                  ),
                ),
              const SizedBox(height: 24),

              // Nama Barang
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang *',
                  hintText: 'Contoh: Proyektor, Meja, Kursi',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama barang tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Jumlah
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah *',
                  hintText: 'Masukkan jumlah barang',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jumlah tidak boleh kosong';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Jumlah harus berupa angka';
                  }
                  if (int.parse(value) < 1) {
                    return 'Jumlah minimal 1';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Lokasi
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi (Kelas/Lab) *',
                  hintText: 'Contoh: Lab Komputer, Kelas 10A',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lokasi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Kondisi
              DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  labelText: 'Kondisi Barang *',
                  prefixIcon: Icon(Icons.assessment),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Baik', child: Text('Baik')),
                  DropdownMenuItem(value: 'Rusak Ringan', child: Text('Rusak Ringan')),
                  DropdownMenuItem(value: 'Rusak Berat', child: Text('Rusak Berat')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCondition = value!;
                  });
                },
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.user.role == 'admin'
                        ? Colors.blue.shade700
                        : Colors.green.shade700,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.user.role == 'admin' 
                              ? 'TAMBAH BARANG' 
                              : 'AJUKAN BARANG',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (kIsWeb && _webImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          _webImage!,
          fit: BoxFit.cover,
        ),
      );
    } else if (!kIsWeb && _selectedImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          _selectedImage!,
          fit: BoxFit.cover,
        ),
      );
    } else {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate, 
              size: 60, 
              color: Colors.grey.shade600),
          const SizedBox(height: 8),
          Text(
            'Tap untuk upload foto',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            '(Opsional - Gratis)',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      );
    }
  }
}
