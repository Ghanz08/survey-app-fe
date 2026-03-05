import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/survey_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../models/survey_model.dart';
import '../../widgets/survey_card.dart';
import '../auth/login_screen.dart';
import '../surveyor/survey_detail_screen.dart';
import 'user_form_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final surveyProvider = Provider.of<SurveyProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    await Future.wait([
      adminProvider.loadAllDashboardData(),
      surveyProvider.fetchSurveys(),
      userProvider.fetchUsers(),
    ]);
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _currentIndex == 2
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UserFormScreen(),
                  ),
                ).then((_) {
                  final userProvider = Provider.of<UserProvider>(
                    context,
                    listen: false,
                  );
                  userProvider.fetchUsers();
                });
              },
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.add),
              label: const Text('Tambah User'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Surveys'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardTab();
      case 1:
        return _buildSurveysTab();
      case 2:
        return _buildUsersTab();
      case 3:
        return _buildProfileTab();
      default:
        return _buildDashboardTab();
    }
  }

  Widget _buildDashboardTab() {
    final adminProvider = Provider.of<AdminProvider>(context);

    if (adminProvider.isLoadingStats && adminProvider.dashboardStats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (adminProvider.statsError != null &&
        adminProvider.dashboardStats == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${adminProvider.statsError}'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadInitialData,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final stats = adminProvider.dashboardStats;
    final topSurveyors = adminProvider.topSurveyors;
    final statusDistribution = adminProvider.statusDistribution;

    return RefreshIndicator(
      onRefresh: _loadInitialData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Stats Cards
          if (stats != null) ...[
            const Text(
              'Statistik',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Survey',
                    stats.totalSurveys.toString(),
                    Icons.assignment,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Total User',
                    stats.totalUsers.toString(),
                    Icons.people,
                    Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Draft',
                    stats.surveysDraft.toString(),
                    Icons.edit_note,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Terkirim',
                    stats.surveysSubmitted.toString(),
                    Icons.send,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Terverifikasi',
                    stats.surveysVerified.toString(),
                    Icons.verified,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(child: SizedBox()),
              ],
            ),
            const SizedBox(height: 24),
          ],

          // Status Distribution
          if (statusDistribution.isNotEmpty) ...[
            const Text(
              'Distribusi Status',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: statusDistribution.map((item) {
                    Color color;
                    IconData icon;
                    switch (item.status.toLowerCase()) {
                      case 'draft':
                      case 'tersimpan':
                        color = Colors.orange;
                        icon = Icons.edit_note;
                        break;
                      case 'submitted':
                      case 'terkirim':
                        color = Colors.blue;
                        icon = Icons.send;
                        break;
                      case 'verified':
                        color = Colors.green;
                        icon = Icons.check_circle;
                        break;
                      case 'rejected':
                        color = Colors.red;
                        icon = Icons.cancel;
                        break;
                      default:
                        color = Colors.grey;
                        icon = Icons.help;
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(icon, color: color, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.status,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            '${item.count}',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Top Surveyors
          if (topSurveyors.isNotEmpty) ...[
            const Text(
              'Top Surveyor',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: topSurveyors.take(5).map((surveyor) {
                  final index = topSurveyors.indexOf(surveyor);
                  Color rankColor;
                  IconData rankIcon;
                  if (index == 0) {
                    rankColor = Colors.amber;
                    rankIcon = Icons.emoji_events;
                  } else if (index == 1) {
                    rankColor = Colors.grey;
                    rankIcon = Icons.emoji_events;
                  } else if (index == 2) {
                    rankColor = Colors.brown;
                    rankIcon = Icons.emoji_events;
                  } else {
                    rankColor = Colors.grey.shade400;
                    rankIcon = Icons.person;
                  }
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: rankColor.withOpacity(0.2),
                      child: Icon(rankIcon, color: rankColor, size: 20),
                    ),
                    title: Text(
                      surveyor.name,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${surveyor.totalSurveys} survey',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurveysTab() {
    final surveyProvider = Provider.of<SurveyProvider>(context);

    return Column(
      children: [
        // Search & Filter Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Search Field
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (_searchController.text == value) {
                      _filterSurveys();
                    }
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari alamat survey...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _filterSurveys();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              const SizedBox(height: 12),
              // Status Filter
              Row(
                children: [
                  const Text(
                    'Status:',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'Semua',
                            selected: _selectedStatus == 'ALL',
                            onSelected: () {
                              setState(() {
                                _selectedStatus = 'ALL';
                              });
                              _filterSurveys();
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Draft',
                            selected: _selectedStatus == 'TERSIMPAN',
                            onSelected: () {
                              setState(() {
                                _selectedStatus = 'TERSIMPAN';
                              });
                              _filterSurveys();
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Terkirim',
                            selected: _selectedStatus == 'TERKIRIM',
                            onSelected: () {
                              setState(() {
                                _selectedStatus = 'TERKIRIM';
                              });
                              _filterSurveys();
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Terverifikasi',
                            selected: _selectedStatus == 'TERVERIFIKASI',
                            onSelected: () {
                              setState(() {
                                _selectedStatus = 'TERVERIFIKASI';
                              });
                              _filterSurveys();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Survey List
        Expanded(
          child: Builder(
            builder: (context) {
              if (surveyProvider.isLoading && surveyProvider.surveys.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (surveyProvider.error != null &&
                  surveyProvider.surveys.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text('Error: ${surveyProvider.error}'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => surveyProvider.fetchSurveys(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                );
              }

              final filteredSurveys = _getFilteredSurveys(
                surveyProvider.surveys,
              );

              if (filteredSurveys.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada survey',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => surveyProvider.fetchSurveys(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredSurveys.length,
                  itemBuilder: (context, index) {
                    final survey = filteredSurveys[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SurveyCard(
                        survey: survey,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SurveyDetailScreen(surveyId: survey.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<SurveyModel> _getFilteredSurveys(List<SurveyModel> surveys) {
    var filtered = surveys;

    // Filter by status
    if (_selectedStatus == 'TERSIMPAN') {
      filtered = filtered.where((s) => s.isDraft).toList();
    } else if (_selectedStatus == 'TERKIRIM') {
      filtered = filtered.where((s) => s.isSubmitted).toList();
    } else if (_selectedStatus == 'TERVERIFIKASI') {
      filtered = filtered.where((s) => s.isVerified).toList();
    }

    // Filter by search
    if (_searchController.text.isNotEmpty) {
      final searchLower = _searchController.text.toLowerCase();
      filtered = filtered.where((s) {
        return s.alamatKeterangan.toLowerCase().contains(searchLower) ||
            (s.alamatGoogle?.toLowerCase().contains(searchLower) ?? false);
      }).toList();
    }

    return filtered;
  }

  void _filterSurveys() {
    setState(() {});
  }

  Widget _buildUsersTab() {
    final userProvider = Provider.of<UserProvider>(context);

    if (userProvider.isLoading && userProvider.users.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (userProvider.error != null && userProvider.users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${userProvider.error}'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => userProvider.fetchUsers(),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final users = userProvider.users;

    if (users.isEmpty) {
      return const Center(child: Text('Belum ada user'));
    }

    return RefreshIndicator(
      onRefresh: () => userProvider.fetchUsers(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return _buildUserCard(user);
        },
      ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.user;
    final canDelete = currentUser?.id != user.id; // Can't delete self

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UserFormScreen(user: user)),
          ).then((_) {
            final userProvider = Provider.of<UserProvider>(
              context,
              listen: false,
            );
            userProvider.fetchUsers();
          });
        },
        leading: CircleAvatar(
          backgroundColor: user.isAdmin
              ? Colors.purple.withOpacity(0.2)
              : Colors.blue.withOpacity(0.2),
          child: Icon(
            user.isAdmin ? Icons.admin_panel_settings : Icons.person,
            color: user.isAdmin ? Colors.purple : Colors.blue,
          ),
        ),
        title: Text(
          user.username,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.badge, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(user.roleName),
              ],
            ),
            if (user.noHp != null) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(user.noHp!),
                ],
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserFormScreen(user: user),
                ),
              ).then((_) {
                final userProvider = Provider.of<UserProvider>(
                  context,
                  listen: false,
                );
                userProvider.fetchUsers();
              });
            } else if (value == 'delete') {
              _showDeleteUserConfirmation(user);
            }
          },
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
            if (canDelete)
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
        ),
      ),
    );
  }

  void _showDeleteUserConfirmation(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus User'),
        content: Text(
          'Apakah Anda yakin ingin menghapus user "${user.username}"?\n\nTindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteUser(user.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteUser(int userId) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final success = await userProvider.deleteUser(userId);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
        userProvider.fetchUsers(); // Reload user list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userProvider.error ?? 'Gagal menghapus user'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildProfileTab() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: AppTheme.primaryColor,
          child: Icon(Icons.person, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(
          user?.username ?? '',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        Text(
          user?.roleName ?? '',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        ListTile(
          leading: const Icon(Icons.phone),
          title: const Text('No HP'),
          subtitle: Text(user?.noHp ?? '-'),
        ),
        ListTile(
          leading: const Icon(Icons.home),
          title: const Text('Alamat'),
          subtitle: Text(user?.alamat ?? '-'),
        ),
        ListTile(
          leading: const Icon(Icons.badge),
          title: const Text('KTP'),
          subtitle: Text(user?.ktp ?? '-'),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AppTheme.primaryColor.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryColor,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primaryColor : Colors.grey[700],
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
