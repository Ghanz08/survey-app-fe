import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../providers/survey_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/survey_model.dart';
import '../../widgets/survey_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

class SurveyListScreen extends StatefulWidget {
  const SurveyListScreen({super.key});

  @override
  State<SurveyListScreen> createState() => _SurveyListScreenState();
}

class _SurveyListScreenState extends State<SurveyListScreen> {
  final RefreshController _refreshController = RefreshController();
  final TextEditingController _searchController = TextEditingController();

  String _selectedStatus = 'ALL';
  int _currentPage = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSurveys();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSurveys({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    final surveyProvider = context.read<SurveyProvider>();

    // Fetch all surveys without status filter (let client side filter)
    await surveyProvider.fetchSurveys(
      page: _currentPage,
      status: null, // Don't filter on backend, we'll filter on client side
      search: _searchController.text.isEmpty ? null : _searchController.text,
    );

    if (refresh) {
      _refreshController.refreshCompleted();
    } else {
      _refreshController.loadComplete();
    }

    // Check if has more data
    final surveys = surveyProvider.surveys;
    if (surveys.isEmpty || surveys.length < 10) {
      _hasMore = false;
    }
  }

  void _onRefresh() {
    _loadSurveys(refresh: true);
  }

  void _onLoading() {
    if (_hasMore) {
      _currentPage++;
      _loadSurveys();
    } else {
      _refreshController.loadNoData();
    }
  }

  void _onStatusChanged(String? status) {
    if (status != null) {
      setState(() {
        _selectedStatus = status;
      });
      // Just trigger rebuild to apply client-side filter
    }
  }

  void _onSearch(String value) {
    // Debounce search
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchController.text == value) {
        _loadSurveys(refresh: true);
      }
    });
  }

  List<SurveyModel> _getFilteredSurveys(List<SurveyModel> surveys) {
    var filtered = surveys;

    // Filter by status (client-side)
    if (_selectedStatus == 'TERSIMPAN') {
      filtered = filtered.where((s) => s.isDraft).toList();
    } else if (_selectedStatus == 'TERKIRIM') {
      filtered = filtered.where((s) => s.isSubmitted).toList();
    } else if (_selectedStatus == 'TERVERIFIKASI') {
      filtered = filtered.where((s) => s.isVerified).toList();
    }
    // 'ALL' - no filter, return all

    return filtered;
  }

  Future<void> _deleteSurvey(int surveyId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Survey'),
        content: const Text('Apakah Anda yakin ingin menghapus survey ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final surveyProvider = context.read<SurveyProvider>();
      await surveyProvider.deleteSurvey(surveyId);

      if (mounted) {
        if (surveyProvider.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(surveyProvider.error!),
              backgroundColor: Colors.red,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Survey berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
          _loadSurveys(refresh: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Survey'), elevation: 0),
      body: Column(
        children: [
          // Search & Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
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
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Cari alamat survey...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _loadSurveys(refresh: true);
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
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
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
                              onSelected: () => _onStatusChanged('ALL'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Draft',
                              selected: _selectedStatus == 'TERSIMPAN',
                              onSelected: () => _onStatusChanged('TERSIMPAN'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Terkirim',
                              selected: _selectedStatus == 'TERKIRIM',
                              onSelected: () => _onStatusChanged('TERKIRIM'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Terverifikasi',
                              selected: _selectedStatus == 'TERVERIFIKASI',
                              onSelected: () =>
                                  _onStatusChanged('TERVERIFIKASI'),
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
            child: Consumer<SurveyProvider>(
              builder: (context, surveyProvider, child) {
                if (surveyProvider.isLoading &&
                    surveyProvider.surveys.isEmpty) {
                  return const LoadingWidget(message: 'Memuat data survey...');
                }

                if (surveyProvider.error != null &&
                    surveyProvider.surveys.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.error_outline,
                    title: 'Terjadi Kesalahan',
                    message: surveyProvider.error!,
                    actionText: 'Coba Lagi',
                    onAction: () => _loadSurveys(refresh: true),
                  );
                }

                if (surveyProvider.surveys.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.inventory_2_outlined,
                    title: 'Belum ada survey',
                    message: 'Mulai buat survey pertama Anda',
                    actionText: 'Buat Survey',
                    onAction: () {
                      Navigator.pushNamed(
                        context,
                        '/survey/create',
                      ).then((_) => _loadSurveys(refresh: true));
                    },
                  );
                }

                // Apply client-side filter
                final filteredSurveys = _getFilteredSurveys(
                  surveyProvider.surveys,
                );

                if (filteredSurveys.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.inventory_2_outlined,
                    title: 'Tidak ada survey',
                    message: 'Tidak ada survey dengan status ini',
                    actionText: 'Lihat Semua',
                    onAction: () => _onStatusChanged('ALL'),
                  );
                }

                return SmartRefresher(
                  controller: _refreshController,
                  enablePullDown: true,
                  enablePullUp: _hasMore,
                  onRefresh: _onRefresh,
                  onLoading: _onLoading,
                  header: WaterDropMaterialHeader(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  footer: CustomFooter(
                    builder: (context, mode) {
                      Widget body;
                      if (mode == LoadStatus.idle) {
                        body = const Text('Pull up load');
                      } else if (mode == LoadStatus.loading) {
                        body = const CircularProgressIndicator();
                      } else if (mode == LoadStatus.failed) {
                        body = const Text('Load Failed! Click retry!');
                      } else if (mode == LoadStatus.canLoading) {
                        body = const Text('Release to load more');
                      } else {
                        body = const Text('No more data');
                      }
                      return SizedBox(height: 55.0, child: Center(child: body));
                    },
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredSurveys.length,
                    itemBuilder: (context, index) {
                      final survey = filteredSurveys[index];
                      final authProvider = context.read<AuthProvider>();
                      final isAdmin = authProvider.isAdmin;
                      final currentUserId = authProvider.user?.id;
                      final isOwner = survey.userId == currentUserId;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SurveyCard(
                          survey: survey,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/survey/detail',
                              arguments: survey.id,
                            ).then((_) => _loadSurveys(refresh: true));
                          },
                          onDelete:
                              survey.canDelete(
                                isAdmin: isAdmin,
                                isOwner: isOwner,
                              )
                              ? () => _deleteSurvey(survey.id)
                              : null,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/survey/create',
          ).then((_) => _loadSurveys(refresh: true));
        },
        icon: const Icon(Icons.add),
        label: const Text('Buat Survey'),
      ),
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
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      checkmarkColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: selected
            ? Theme.of(context).colorScheme.primary
            : Colors.grey[700],
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
