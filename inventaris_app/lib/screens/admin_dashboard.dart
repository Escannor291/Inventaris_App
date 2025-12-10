import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/inventory_service.dart';
import '../models/item_model.dart';
import 'login_screen.dart';
import 'add_item_screen.dart';
import 'admin_pending_items_screen.dart';
import 'manage_users_screen.dart';
import 'edit_item_screen.dart';
import 'profile_screen.dart';
import 'borrowing_list_screen.dart';

class AdminDashboard extends StatefulWidget {
  final UserModel user;

  const AdminDashboard({super.key, required this.user});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final InventoryService _inventoryService = InventoryService();
  int _selectedIndex = 0;
  late UserModel _currentUser;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    
    // Setup animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _loadCurrentUser();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _authService.getCurrentUserData();
    if (user != null && mounted) {
      setState(() {
        _currentUser = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: _buildProfileIcon(),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(user: _currentUser),
                ),
              );
              if (result == true) {
                _loadCurrentUser(); // Reload user data
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.signOut();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: _getSelectedPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Inventaris',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pending_actions),
            label: 'Pengajuan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Pengguna',
          ),
        ],
      ),
    );
  }

  Widget _getSelectedPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildInventoryPage();
      case 2:
        return AdminPendingItemsScreen(user: widget.user); // Gunakan screen admin yang baru
      case 3:
        return _buildUsersPage();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildProfileIcon() {
    if (_currentUser.photoBase64 != null && _currentUser.photoBase64!.isNotEmpty) {
      try {
        return CircleAvatar(
          radius: 18,
          backgroundImage: MemoryImage(base64Decode(_currentUser.photoBase64!)),
          backgroundColor: Colors.white,
        );
      } catch (e) {
        return const Icon(Icons.person);
      }
    }
    return const Icon(Icons.person);
  }

  Widget _buildDashboard() {
    return RefreshIndicator(
      onRefresh: () async {
        await _loadCurrentUser();
        setState(() {});
        _animationController.reset();
        _animationController.forward();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header dengan animasi
              _buildHeaderCard()
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 100.ms)
                  .slideY(begin: -0.3, end: 0),
              
              const SizedBox(height: 24),

              // Quick Actions dengan grid animation
              Text(
                'Aksi Cepat',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ).animate()
               .fadeIn(duration: 500.ms, delay: 600.ms)
               .slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: 16),
              
              _buildQuickActionsGrid()
                  .animate()
                  .fadeIn(duration: 1000.ms, delay: 700.ms)
                  .slideY(begin: 0.3, end: 0),
              
              const SizedBox(height: 32),

              // Recent Activities
              Text(
                'Aktivitas Terbaru',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ).animate()
               .fadeIn(duration: 500.ms, delay: 800.ms)
               .slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: 16),
              
              _buildRecentActivities()
                  .animate()
                  .fadeIn(duration: 800.ms, delay: 900.ms)
                  .slideY(begin: 0.2, end: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade700,
            Colors.blue.shade500,
            Colors.blue.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade200.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: _buildWelcomeAvatar(),
          ).animate(onPlay: (controller) => controller.repeat())
           .shimmer(duration: 2000.ms, color: Colors.white.withOpacity(0.3)),
          
          const SizedBox(width: 20),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat Datang Kembali! 👋',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ).animate()
                 .fadeIn(duration: 600.ms, delay: 200.ms)
                 .slideY(begin: -0.5, end: 0),
                
                const SizedBox(height: 4),
                
                Text(
                  _currentUser.name,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate()
                 .fadeIn(duration: 800.ms, delay: 400.ms)
                 .slideY(begin: -0.5, end: 0),
                
                const SizedBox(height: 4),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.admin_panel_settings, 
                          color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Admin / Staff TU',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ).animate()
                 .fadeIn(duration: 600.ms, delay: 600.ms)
                 .scale(begin: const Offset(0.8, 0.8)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
        _buildAnimatedActionCard(
          'Tambah User',
          'Kelola pengguna baru',
          Icons.person_add_rounded,
          Colors.green,
          Colors.green.shade50,
          0,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ManageUsersScreen(adminUser: widget.user),
              ),
            );
          },
        ),
        _buildAnimatedActionCard(
          'Tambah Barang',
          'Input inventaris',
          Icons.add_box_rounded,
          Colors.orange,
          Colors.orange.shade50,
          100,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddItemScreen(user: widget.user),
              ),
            );
          },
        ),
        _buildAnimatedActionCard(
          'Peminjaman',
          'Lihat data pinjam',
          Icons.assignment_rounded,
          Colors.teal,
          Colors.teal.shade50,
          200,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BorrowingListScreen(user: widget.user),
              ),
            );
          },
        ),
        _buildAnimatedActionCard(
          'Verifikasi',
          'Setujui pengajuan',
          Icons.verified_rounded,
          Colors.purple,
          Colors.purple.shade50,
          300,
          () {
            setState(() {
              _selectedIndex = 2;
            });
          },
        ),
        _buildAnimatedActionCard(
          'Kelola User',
          'Manage users',
          Icons.people_rounded,
          Colors.indigo,
          Colors.indigo.shade50,
          400,
          () {
            setState(() {
              _selectedIndex = 3;
            });
          },
        ),
      ],
    );
  }

  Widget _buildAnimatedActionCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    Color bgColor,
    int delay,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ).animate()
             .scale(duration: 600.ms, delay: Duration(milliseconds: delay))
             .then()
             .shimmer(duration: 2000.ms),
            
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate()
                 .fadeIn(duration: 800.ms, delay: Duration(milliseconds: delay + 200)),
                
                const SizedBox(height: 2),
                
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ).animate()
                 .fadeIn(duration: 600.ms, delay: Duration(milliseconds: delay + 400)),
              ],
            ),
          ],
        ),
      ),
    ).animate()
     .fadeIn(duration: 1000.ms, delay: Duration(milliseconds: delay))
     .slideY(begin: 0.4, end: 0)
     .scale(begin: const Offset(0.8, 0.8));
  }

  Widget _buildRecentActivities() {
    return StreamBuilder<List<ItemModel>>(
      stream: _inventoryService.getAllItems(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        var recentItems = snapshot.data!.take(5).toList();

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: recentItems.map((item) {
              return _buildActivityItem(item);
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildActivityItem(ItemModel item) {
    Color statusColor = item.status == 'approved'
        ? Colors.green
        : item.status == 'pending'
            ? Colors.orange
            : Colors.red;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.inventory_2_rounded, color: statusColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ditambahkan oleh ${item.addedByName ?? "Unknown"}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item.status == 'approved' ? 'Approved' : 
              item.status == 'pending' ? 'Pending' : 'Rejected',
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeAvatar() {
    if (_currentUser.photoBase64 != null && _currentUser.photoBase64!.isNotEmpty) {
      try {
        return CircleAvatar(
          radius: 30,
          backgroundColor: Colors.white,
          backgroundImage: MemoryImage(base64Decode(_currentUser.photoBase64!)),
        );
      } catch (e) {
        return const CircleAvatar(
          radius: 30,
          backgroundColor: Colors.white,
          child: Icon(Icons.person, size: 35, color: Colors.blue),
        );
      }
    }
    return const CircleAvatar(
      radius: 30,
      backgroundColor: Colors.white,
      child: Icon(Icons.person, size: 35, color: Colors.blue),
    );
  }

  Widget _buildInventoryPage() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Inventaris',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddItemScreen(user: widget.user),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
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
                      Text('Belum ada barang inventaris'),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  ItemModel item = snapshot.data![index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: item.imageBase64 != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                base64Decode(item.imageBase64!),
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: Colors.blue.shade100,
                                  child: Icon(Icons.inventory_2, color: Colors.blue.shade700),
                                ),
                              ),
                            )
                          : CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Icon(Icons.inventory_2, color: Colors.blue.shade700),
                            ),
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${item.location} • Jumlah: ${item.quantity} • ${item.condition}',
                      ),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 20),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, size: 20, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Hapus', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (value) async {
                          if (value == 'edit') {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditItemScreen(
                                  user: widget.user,
                                  item: item,
                                ),
                              ),
                            );
                            if (result == true) setState(() {});
                          } else if (value == 'delete') {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Konfirmasi'),
                                content: const Text('Hapus barang ini?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Batal'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              await _inventoryService.deleteItem(item.id);
                            }
                          }
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUsersPage() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Pengguna',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManageUsersScreen(adminUser: widget.user),
                    ),
                  ).then((_) => setState(() {}));
                },
                icon: const Icon(Icons.settings),
                label: const Text('Kelola'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<UserModel>>(
            future: _authService.getAllUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('Belum ada pengguna'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  UserModel user = snapshot.data![index];
                  Color roleColor = user.role == 'admin'
                      ? Colors.blue
                      : user.role == 'guru'
                          ? Colors.green
                          : Colors.purple;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      // Update leading dengan foto profil
                      leading: _buildUserAvatar(user, roleColor),
                      title: Text(
                        user.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.email),
                          const SizedBox(height: 4),
                          Text(
                            _getRoleLabel(user.role),
                            style: TextStyle(
                              fontSize: 12,
                              color: roleColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: user.uid == _currentUser.uid
                          ? const Chip(
                              label: Text('Anda', style: TextStyle(fontSize: 10)),
                              backgroundColor: Colors.grey,
                              labelStyle: TextStyle(color: Colors.white),
                            )
                          : null,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUserAvatar(UserModel user, Color roleColor) {
    if (user.photoBase64 != null && user.photoBase64!.isNotEmpty) {
      try {
        return CircleAvatar(
          backgroundColor: roleColor,
          backgroundImage: MemoryImage(base64Decode(user.photoBase64!)),
        );
      } catch (e) {
        return CircleAvatar(
          backgroundColor: roleColor,
          child: Text(
            user.name[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }
    return CircleAvatar(
      backgroundColor: roleColor,
      child: Text(
        user.name[0].toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Admin / Staff TU';
      case 'guru':
        return 'Guru / Staff';
      case 'kepala_sekolah':
        return 'Kepala Sekolah';
      default:
        return role;
    }
  }
}
