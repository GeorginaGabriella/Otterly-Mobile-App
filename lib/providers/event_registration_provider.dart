import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';
import '../models/event_registration_model.dart';
import '../models/user_model.dart';

final eventRegistrationProvider =
    NotifierProvider<EventRegistrationNotifier, List<EventRegistrationModel>>(
  EventRegistrationNotifier.new,
);

class EventRegistrationNotifier extends Notifier<List<EventRegistrationModel>> {
  static const String _storageKey = 'event_registrations';

  @override
  List<EventRegistrationModel> build() {
    return [];
  }

  Future<void> loadRegistrations() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      state = [];
      return;
    }

    try {
      final List<dynamic> decoded = jsonDecode(savedData);
      state = decoded
          .map((item) => EventRegistrationModel.fromJson(item))
          .toList();
    } catch (_) {
      state = [];
    }
  }

  Future<void> _saveRegistrations() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      state.map((registration) => registration.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }

  List<EventRegistrationModel> registrationsForUser(String userId) {
    return state.where((item) => item.userId == userId).toList()
      ..sort((a, b) => b.registeredAt.compareTo(a.registeredAt));
  }

  EventRegistrationModel? findRegistration({
    required String eventId,
    required String userId,
  }) {
    for (final registration in state) {
      if (registration.eventId == eventId &&
          registration.userId == userId) {
        return registration;
      }
    }
    return null;
  }

  Future<EventRegistrationModel> register({
    required EventModel event,
    required UserModel user,
  }) async {
    final existing = findRegistration(
      eventId: event.id,
      userId: user.id,
    );

    if (existing != null) {
      throw Exception('Kamu sudah terdaftar di event ini.');
    }

    final registrationId = DateTime.now().microsecondsSinceEpoch.toString();
    final qrPayload = 'OTTERLY|$registrationId|${event.id}|${user.id}';

    final registration = EventRegistrationModel(
      id: registrationId,
      eventId: event.id,
      eventTitle: event.title,
      eventDate: event.date,
      eventTime: event.time,
      eventLocation: event.location,
      userId: user.id,
      userName: user.fullName,
      userEmail: user.email,
      qrCode: qrPayload,
      registeredAt: DateTime.now(),
    );

    state = [...state, registration];
    await _saveRegistrations();

    return registration;
  }

  Future<void> cancelRegistration(String registrationId) async {
    state = state.where((item) => item.id != registrationId).toList();
    await _saveRegistrations();
  }

  Future<EventRegistrationModel> checkIn(String qrPayload) async {
    final index = state.indexWhere(
      (item) => item.qrCode == qrPayload,
    );

    if (index == -1) {
      throw Exception('QR Code tidak valid atau tidak ditemukan.');
    }

    final registration = state[index];

    if (registration.isCheckedIn) {
      throw Exception('Peserta sudah melakukan check-in.');
    }

    final updatedRegistration = registration.copyWith(
      isCheckedIn: true,
      checkedInAt: DateTime.now(),
    );

    final updatedList = [...state];
    updatedList[index] = updatedRegistration;
    state = updatedList;

    await _saveRegistrations();

    return updatedRegistration;
  }
}
