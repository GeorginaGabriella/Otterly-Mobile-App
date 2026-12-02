import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lost_found_provider.dart';
import '../../widgets/lost_found/lost_found_card.dart';
import 'create_report_screen.dart';
import 'lost_found_detail_screen.dart';
import 'my_reports_screen.dart';

class LostFoundScreen extends ConsumerStatefulWidget {
  const LostFoundScreen({super.key});

  @override
  ConsumerState<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends ConsumerState<LostFoundScreen> {
  String _selectedType = 'All';
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    await ref.read(lostFoundProvider.notifier).loadReports();
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _openCreateReport() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateReportScreen(),
      ),
    );

    if (result == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _openMyReports() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyReportsScreen(),
      ),
    );
  }

  List<dynamic> _filterReports(List<dynamic> reports) {
    return reports.where((report) {
      final matchesType =
          _selectedType == 'All' || report.type == _selectedType;

      final query = _searchQuery.toLowerCase();
      final matchesSearch = report.title.toLowerCase().contains(query) ||
          report.description.toLowerCase().contains(query) ||
          report.location.toLowerCase().contains(query) ||
          report.category.toLowerCase().contains(query);

      return matchesType && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(lostFoundProvider);
    final user = ref.watch(authProvider);
    final filteredReports = _filterReports(reports);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
        title: const Text(
          'Campus Lost & Found',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _openMyReports,
            tooltip: 'My Reports',
            icon: const Icon(Icons.inventory_2_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateReport,
        backgroundColor: AppColors.pink,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text('Create Report'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lost something or found an item?',
                    style: TextStyle(
                      color: AppColors.burgundy,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Help UNTAR students find their belongings.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search items or locations...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.burgundy,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.pink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      _filterButton('All'),
                      const SizedBox(width: 8),
                      _filterButton('Lost'),
                      const SizedBox(width: 8),
                      _filterButton('Found'),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Recent Reports (${filteredReports.length})',
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.pink,
                      ),
                    )
                  : filteredReports.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                          itemCount: filteredReports.length,
                          itemBuilder: (context, index) {
                            final report = filteredReports[index];

                            return LostFoundCard(
                              report: report,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LostFoundDetailScreen(
                                      report: report,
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
      ),
    );
  }

  Widget _filterButton(String type) {
    final selected = _selectedType == type;

    return Expanded(
      child: OutlinedButton(
        onPressed: () => setState(() => _selectedType = type),
        style: OutlinedButton.styleFrom(
          backgroundColor:
              selected ? AppColors.pink : AppColors.white,
          foregroundColor:
              selected ? AppColors.white : AppColors.burgundy,
          side: BorderSide(
            color: selected ? AppColors.pink : AppColors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(type),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 65,
              color: AppColors.pink,
            ),
            const SizedBox(height: 12),
            const Text(
              'No items found',
              style: TextStyle(
                color: AppColors.burgundy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try another search or create a new report.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
