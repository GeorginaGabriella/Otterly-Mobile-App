import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lost_found_model.dart';

final lostFoundProvider =
    NotifierProvider<LostFoundNotifier, List<LostFoundModel>>(
  LostFoundNotifier.new,
);

class LostFoundNotifier extends Notifier<List<LostFoundModel>> {
  static const String _storageKey = 'otterly_lost_found_reports';

  @override
  List<LostFoundModel> build() {
    return [];
  }

  Future<void> loadReports() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getStringList(_storageKey) ?? [];

    state = savedData
        .map((item) => LostFoundModel.fromJson(jsonDecode(item)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _saveReports() async {
    final prefs = await SharedPreferences.getInstance();
    final data = state.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_storageKey, data);
  }

  Future<void> addReport(LostFoundModel report) async {
    state = [report, ...state];
    await _saveReports();
  }

  Future<void> updateReport(LostFoundModel report) async {
    state = [
      for (final item in state)
        if (item.id == report.id) report else item,
    ];
    await _saveReports();
  }

  Future<void> deleteReport(String id) async {
    state = state.where((item) => item.id != id).toList();
    await _saveReports();
  }

  Future<void> updateStatus(String id, String status) async {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(status: status) else item,
    ];
    await _saveReports();
  }
}
