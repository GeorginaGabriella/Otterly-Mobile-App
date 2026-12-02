import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lost_found_provider.dart';
import '../../widgets/lost_found/lost_found_card.dart';
import 'lost_found_detail_screen.dart';

class MyReportsScreen extends ConsumerWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final reports = ref.watch(lostFoundProvider);
    final myReports = reports
        .where((report) => report.ownerId == user?.id)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
        title: const Text('My Reports'),
      ),
      body: user == null
          ? const Center(child: Text('Please login first.'))
          : myReports.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 65,
                        color: AppColors.pink,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'No reports yet',
                        style: TextStyle(
                          color: AppColors.burgundy,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Your lost and found reports will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: myReports.length,
                  itemBuilder: (context, index) {
                    final report = myReports[index];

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
    );
  }
}
