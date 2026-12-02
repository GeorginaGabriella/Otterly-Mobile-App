import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../models/lost_found_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lost_found_provider.dart';
import 'create_report_screen.dart';

class LostFoundDetailScreen extends ConsumerWidget {
  final LostFoundModel report;

  const LostFoundDetailScreen({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authProvider);
    final isOwner = currentUser?.id == report.ownerId;
    final currentReport = ref.watch(lostFoundProvider).firstWhere(
      (item) => item.id == report.id,
      orElse: () => report,
    );

    Future<void> updateStatus(String status) async {
      await ref.read(lostFoundProvider.notifier).updateStatus(
            report.id,
            status,
          );
    }

    Future<void> deleteReport() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete Report'),
          content: const Text(
            'Are you sure you want to delete this report?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await ref.read(lostFoundProvider.notifier).deleteReport(report.id);
        if (context.mounted) Navigator.pop(context);
      }
    }

    Future<void> editReport() async {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => CreateReportScreen(report: currentReport),
        ),
      );

      if (result == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report updated successfully')),
        );
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
        title: const Text('Item Details'),
        actions: [
          if (isOwner)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') editReport();
                if (value == 'delete') deleteReport();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit Report'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete Report'),
                ),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 240,
              width: double.infinity,
              child: currentReport.imagePath.isNotEmpty
                  ? Image.file(
                      File(currentReport.imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _statusBadge(currentReport.type),
              const SizedBox(width: 8),
              _statusBadge(currentReport.status),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            currentReport.title,
            style: const TextStyle(
              color: AppColors.burgundy,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            currentReport.description,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          _infoTile(Icons.category_outlined, 'Category', currentReport.category),
          _infoTile(
            Icons.location_on_outlined,
            'Location',
            currentReport.location,
          ),
          _infoTile(
            Icons.calendar_today_outlined,
            'Date',
            currentReport.date,
          ),
          _infoTile(
            Icons.person_outline,
            'Reported by',
            currentReport.ownerName,
          ),
          _infoTile(
            Icons.email_outlined,
            'Email',
            currentReport.ownerEmail,
          ),
          _infoTile(
            Icons.contact_phone_outlined,
            'Contact',
            currentReport.contact,
          ),
          const SizedBox(height: 24),
          if (isOwner && currentReport.status != 'Returned')
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => updateStatus('Returned'),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark as Returned'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          if (!isOwner && currentReport.status == 'Active')
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => updateStatus('Claimed'),
                icon: const Icon(Icons.handshake_outlined),
                label: const Text('Claim This Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.pink,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          if (!isOwner && currentReport.status == 'Claimed')
            const Text(
              'This item has already been claimed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (currentReport.status == 'Returned')
            const Text(
              'This item has been returned.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.cream,
      child: const Icon(
        Icons.image_outlined,
        size: 60,
        color: AppColors.burgundy,
      ),
    );
  }

  Widget _statusBadge(String text) {
    final isLost = text == 'Lost';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isLost
            ? AppColors.coral.withValues(alpha: 0.12)
            : AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isLost ? AppColors.coral : AppColors.success,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.pink, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
