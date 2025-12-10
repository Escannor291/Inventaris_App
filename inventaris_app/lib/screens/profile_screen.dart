import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  final UserModel user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();
  
  bool _isLoading = false;
  bool _isEditing = false;
  File? _selectedImage;
  Uint8List? _webImage;
  String? _photoBase64;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _phoneController = TextEditingController(text: widget.user.phone ?? '');
    _photoBase64 = widget.user.photoBase64;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<String?> _convertImageToBase64() async {
    try {
      Uint8List? bytes;
      
      if (kIsWeb && _webImage != null) {
        bytes = _webImage;
      } else if (!kIsWeb && _selectedImage != null) {
        bytes = await _selectedImage!.readAsBytes();
      }

      if (bytes == null) return null;

      if (bytes.length > 300000) {
        final compressed = await FlutterImageCompress.compressWithList(
          bytes,
          minHeight: 400,
          minWidth: 400,
          quality: 80,
        );
        bytes = Uint8List.fromList(compressed);
      }

      return base64Encode(bytes);
    } catch (e) {
      return null;
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() => _webImage = bytes);
        } else {
          setState(() => _selectedImage = File(image.path));
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal memilih gambar', backgroundColor: Colors.red);
    }
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_webImage != null || _selectedImage != null) {
        _photoBase64 = await _convertImageToBase64();
      }

      final result = await _authService.updateUserProfile(
        uid: widget.user.uid,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        photoBase64: _photoBase64,
      );

      setState(() => _isLoading = false);

      if (result['success']) {
        setState(() => _isEditing = false);
        Fluttertoast.showToast(msg: 'Profil berhasil diupdate', backgroundColor: Colors.green);
        Navigator.pop(context, true);
      } else {
        Fluttertoast.showToast(msg: result['message'], backgroundColor: Colors.red);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(msg: 'Terjadi kesalahan', backgroundColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: _getRoleColor(widget.user.role),
        foregroundColor: Colors.white,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card with Photo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _getRoleColor(widget.user.role),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _isEditing ? _pickImage : null,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white,
                          child: _buildProfileImage(),
                        ),
                        if (_isEditing)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.camera_alt, 
                                  size: 20, 
                                  color: _getRoleColor(widget.user.role)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.user.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(_getRoleLabel(widget.user.role),
                        style: const TextStyle(color: Colors.white)),
                    backgroundColor: Colors.white.withOpacity(0.3),
                  ),
                ],
              ),
            ),
            
            // Form
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      enabled: _isEditing,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nama tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _emailController,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _phoneController,
                      enabled: _isEditing,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'No. Telepon',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    if (_isEditing)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _isEditing = false;
                                  _nameController.text = widget.user.name;
                                  _phoneController.text = widget.user.phone ?? '';
                                  _selectedImage = null;
                                  _webImage = null;
                                });
                              },
                              child: const Text('Batal'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleUpdate,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _getRoleColor(widget.user.role),
                                foregroundColor: Colors.white,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(color: Colors.white),
                                    )
                                  : const Text('Simpan'),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    if (kIsWeb && _webImage != null) {
      return ClipOval(
        child: Image.memory(_webImage!, width: 120, height: 120, fit: BoxFit.cover),
      );
    } else if (!kIsWeb && _selectedImage != null) {
      return ClipOval(
        child: Image.file(_selectedImage!, width: 120, height: 120, fit: BoxFit.cover),
      );
    } else if (_photoBase64 != null) {
      return ClipOval(
        child: Image.memory(base64Decode(_photoBase64!), width: 120, height: 120, fit: BoxFit.cover),
      );
    } else {
      return Icon(Icons.person, size: 60, color: _getRoleColor(widget.user.role));
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin': return Colors.blue.shade700;
      case 'guru': return Colors.green.shade700;
      case 'kepala_sekolah': return Colors.purple.shade700;
      default: return Colors.grey.shade700;
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin': return 'Admin / Staff TU';
      case 'guru': return 'Guru / Staff';
      case 'kepala_sekolah': return 'Kepala Sekolah';
      default: return role;
    }
  }
}
