import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/app_colors.dart';
import '../../models/event_registration_model.dart';

class EventTicketScreen extends StatelessWidget {
  final EventRegistrationModel registration;

  const EventTicketScreen({
    super.key,
    required this.registration,
  });

  @override
  Widget build(BuildContext context) {
    final checkedIn = registration.isCheckedIn;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
        title: const Text(
          'My Event Ticket',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.confirmation_number_rounded,
                    size: 42,
                    color: AppColors.pink,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'OTTER.LY EVENT PASS',
                    style: TextStyle(
                      color: AppColors.burgundy,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    registration.eventTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.burgundy,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: QrImageView(
                      data: registration.qrCode,
                      version: QrVersions.auto,
                      size: 210,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    checkedIn ? 'ALREADY CHECKED IN' : 'SHOW THIS QR AT THE EVENT',
                    style: TextStyle(
                      color: checkedIn
                          ? AppColors.success
                          : AppColors.pink,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Divider(),
                  _ticketInfo('Participant', registration.userName),
                  _ticketInfo('Email', registration.userEmail),
                  _ticketInfo('Date', registration.eventDate),
                  _ticketInfo('Time', registration.eventTime),
                  _ticketInfo('Location', registration.eventLocation),
                  _ticketInfo('Ticket ID', registration.id),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    checkedIn
                        ? 'Your attendance has been recorded.'
                        : 'Keep this ticket safe. Each QR Code is assigned to one registration.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.burgundy,
                  side: const BorderSide(color: AppColors.burgundy),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ticketInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
