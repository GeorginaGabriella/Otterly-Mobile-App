import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/app_colors.dart';
import '../../providers/event_registration_provider.dart';

class EventCheckInScreen extends ConsumerStatefulWidget {
  const EventCheckInScreen({super.key});

  @override
  ConsumerState<EventCheckInScreen> createState() =>
      _EventCheckInScreenState();
}

class _EventCheckInScreenState extends ConsumerState<EventCheckInScreen> {
  bool isProcessing = false;
  bool isFinished = false;
  String message = 'Arahkan kamera ke QR Code tiket peserta.';
  bool isSuccess = false;

  final MobileScannerController scannerController =
      MobileScannerController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(eventRegistrationProvider.notifier).loadRegistrations();
    });
  }

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (isProcessing || isFinished) return;

    String? qrValue;

    for (final barcode in capture.barcodes) {
      if (barcode.rawValue != null) {
        qrValue = barcode.rawValue;
        break;
      }
    }

    if (qrValue == null) return;

    setState(() {
      isProcessing = true;
      message = 'Memvalidasi tiket...';
    });

    await scannerController.stop();

    try {
      final registration = await ref
          .read(eventRegistrationProvider.notifier)
          .checkIn(qrValue);

      if (!mounted) return;

      setState(() {
        isSuccess = true;
        isFinished = true;
        message = 'Check-in berhasil!';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${registration.userName} berhasil check-in.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSuccess = false;
        isFinished = true;
        message = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      isProcessing = false;
      isFinished = false;
      isSuccess = false;
      message = 'Arahkan kamera ke QR Code tiket peserta.';
    });

    await scannerController.start();
  }

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Event Check-in',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Scan Participant QR Ticket',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.burgundy,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pindai QR Code pada tiket peserta untuk memvalidasi kehadiran.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: scannerController,
                      onDetect: _handleDetection,
                    ),
                    Center(
                      child: Container(
                        width: 230,
                        height: 230,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.pink,
                            width: 4,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    if (isProcessing)
                      Container(
                        color: Colors.black54,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    isFinished
                        ? isSuccess
                            ? Icons.check_circle_rounded
                            : Icons.error_rounded
                        : Icons.qr_code_scanner_rounded,
                    size: 32,
                    color: isFinished
                        ? isSuccess
                            ? AppColors.success
                            : AppColors.error
                        : AppColors.pink,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (isFinished)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _scanAgain,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.pink,
                    foregroundColor: AppColors.white,
                  ),
                  child: const Text('Scan Next Ticket'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
