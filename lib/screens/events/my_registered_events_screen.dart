import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_registration_provider.dart';
import 'event_ticket_screen.dart';
import 'event_check_in_screen.dart';

class MyRegisteredEventsScreen extends ConsumerStatefulWidget {
  const MyRegisteredEventsScreen({super.key});

  @override
  ConsumerState<MyRegisteredEventsScreen> createState() =>
      _MyRegisteredEventsScreenState();
}

class _MyRegisteredEventsScreenState
    extends ConsumerState<MyRegisteredEventsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(eventRegistrationProvider.notifier).loadRegistrations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final allRegistrations = ref.watch(eventRegistrationProvider);

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('My Registered Events'),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.burgundy,
          elevation: 0,
        ),
        body: const Center(
          child: Text('Silakan login untuk melihat registrasi event.'),
        ),
      );
    }

    final registrations = allRegistrations
        .where((item) => item.userId == user.id)
        .toList()
      ..sort((a, b) => b.registeredAt.compareTo(a.registeredAt));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Registered Events',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EventCheckInScreen(),
                ),
              );
            },
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: 'Scan QR Check-in',
          ),
        ],
      ),
      body: registrations.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: registrations.length,
              itemBuilder: (context, index) {
                final registration = registrations[index];
                final checkedIn = registration.isCheckedIn;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              registration.eventTitle,
                              style: const TextStyle(
                                color: AppColors.burgundy,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: checkedIn
                                  ? AppColors.success.withOpacity(0.12)
                                  : AppColors.cream,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              checkedIn ? 'Checked In' : 'Registered',
                              style: TextStyle(
                                color: checkedIn
                                    ? AppColors.success
                                    : AppColors.burgundy,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _infoRow(
                        Icons.calendar_today_rounded,
                        registration.eventDate,
                      ),
                      _infoRow(
                        Icons.access_time_rounded,
                        registration.eventTime,
                      ),
                      _infoRow(
                        Icons.location_on_outlined,
                        registration.eventLocation,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EventTicketScreen(
                                  registration: registration,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.qr_code_rounded),
                          label: const Text('View QR Ticket'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.pink,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.event_busy_rounded,
              size: 75,
              color: AppColors.pink,
            ),
            const SizedBox(height: 18),
            const Text(
              'No Registered Events Yet',
              style: TextStyle(
                color: AppColors.burgundy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Event yang kamu daftarkan akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.pink,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Explore Events'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.pink),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
