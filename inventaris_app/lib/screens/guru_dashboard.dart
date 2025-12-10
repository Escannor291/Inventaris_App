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
import 'profile_screen.dart';
import 'borrow_item_screen.dart';
import 'return_item_screen.dart';

class GuruDashboard extends StatefulWidget {
  final UserModel user;

  const GuruDashboard({super.key, required this.user});

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final InventoryService _inventoryService = InventoryService();
  int _selectedIndex = 0;
  late UserModel _currentUser;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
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
        title: const Text('Dashboard Guru'),
        backgroundColor: Colors.green.shade700,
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
              if (result == true) _loadCurrentUser();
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
        selectedItemColor: Colors.green.shade700,
        unselectedItemColor: Colors.grey,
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
            icon: Icon(Icons.add_circle),
            label: 'Pengajuan Saya',
          ),
        ],
      ),
    );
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

  Widget _getSelectedPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildInventoryPage();
      case 2:
        return _buildMySubmissions();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card dengan animasi
          Card(
            color: Colors.green.shade700,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  _buildWelcomeAvatar()
                      .animate()
                      .scale(duration: 800.ms, curve: Curves.elasticOut)
                      .then()
                      .shimmer(duration: 2000.ms),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang,',
                          style: GoogleFonts.poppins(color: Colors.white70),
                        ).animate()
                         .fadeIn(duration: 600.ms, delay: 200.ms)
                         .slideX(begin: -0.5, end: 0),
                        
                        Text(
                          _currentUser.name,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ).animate()
                         .fadeIn(duration: 800.ms, delay: 400.ms)
                         .slideX(begin: -0.5, end: 0),
                        
                        Text(
                          'Guru / Staff',
                          style: GoogleFonts.poppins(color: Colors.white70),
                        ).animate()
                         .fadeIn(duration: 600.ms, delay: 600.ms)
                         .slideX(begin: -0.5, end: 0),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ).animate()
           .fadeIn(duration: 800.ms)
           .slideY(begin: -0.3, end: 0),
          
          const SizedBox(height: 24),

          // Quick Actions dengan staggered animation
          Text(
            'Menu Cepat',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ).animate()
           .fadeIn(duration: 600.ms, delay: 800.ms)
           .slideX(begin: -0.3, end: 0),
          
          const SizedBox(height: 16),
          
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildAnimatedQuickActionCard(
                'Ajukan Barang',
                Icons.add_box,
                Colors.blue,
                0,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddItemScreen(user: widget.user),
                    ),
                  );
                },
              ),
              _buildAnimatedQuickActionCard(
                'Lihat Stok',
                Icons.inventory,
                Colors.green,
                100,
                () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                },
              ),
              _buildAnimatedQuickActionCard(
                'Pinjam Barang',
                Icons.shopping_cart,
                Colors.orange,
                200,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BorrowItemScreen(user: widget.user),
                    ),
                  );
                },
              ),
              _buildAnimatedQuickActionCard(
                'Kembalikan Barang',
                Icons.assignment_return,
                Colors.purple,
                300,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReturnItemScreen(user: widget.user),
                    ),
                  );
                },
              ),
            ],
          ).animate()
           .fadeIn(duration: 1200.ms, delay: 1000.ms)
           .slideY(begin: 0.3, end: 0),
        ],
      ),
    );
  }

  Widget _buildAnimatedQuickActionCard(
    String title,
    IconData icon,
    Color color,
    int delay,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color)
                  .animate()
                  .scale(duration: 600.ms, delay: Duration(milliseconds: delay))
                  .then()
                  .shake(hz: 2, duration: 400.ms),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ).animate()
               .fadeIn(duration: 800.ms, delay: Duration(milliseconds: delay + 200)),
            ],
          ),
        ),
      ),
    ).animate()
     .fadeIn(duration: 800.ms, delay: Duration(milliseconds: delay + 400))
     .slideY(begin: 0.4, end: 0)
     .scale(begin: const Offset(0.8, 0.8));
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
          child: Icon(Icons.person, size: 35, color: Colors.green),
        );
      }
    }
    return const CircleAvatar(
      radius: 30,
      backgroundColor: Colors.white,
      child: Icon(Icons.person, size: 35, color: Colors.green),
    );
  }

  Widget _buildInventoryPage() {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Daftar Inventaris',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                      leading: CircleAvatar(
                        backgroundColor: Colors.green.shade100,
                        child: Icon(
                          Icons.inventory_2,
                          color: Colors.green.shade700,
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
                          Text('Jumlah: ${item.quantity}'),
                          Text('Kondisi: ${item.condition}'),
                        ],
                      ),
                      isThreeLine: true,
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

  Widget _buildMySubmissions() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pengajuan Saya',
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
                label: const Text('Ajukan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ItemModel>>(
            stream: _inventoryService.getItemsByUser(widget.user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.pending_actions_outlined, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Belum ada pengajuan'),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  ItemModel item = snapshot.data![index];
                  Color statusColor = item.status == 'approved'
                      ? Colors.green
                      : item.status == 'rejected'
                          ? Colors.red
                          : Colors.orange;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: statusColor.withOpacity(0.2),
                        child: Icon(
                          item.status == 'approved'
                              ? Icons.check_circle
                              : item.status == 'rejected'
                                  ? Icons.cancel
                                  : Icons.pending,
                          color: statusColor,
                        ),
                      ),
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${item.location} • Jumlah: ${item.quantity}',
                      ),
                      trailing: Chip(
                        label: Text(
                          item.status == 'approved'
                              ? 'Disetujui'
                              : item.status == 'rejected'
                                  ? 'Ditolak'
                                  : 'Pending',
                          style: const TextStyle(fontSize: 11, color: Colors.white),
                        ),
                        backgroundColor: statusColor,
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
}
