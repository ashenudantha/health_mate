import 'package:flutter/material.dart';
import '../models/health_record.dart';
import '../data/database_helper.dart';

class HealthProvider with ChangeNotifier {
  List<HealthRecord> _records = [];
  List<HealthRecord> _filteredRecords = [];
  bool _isLoading = false;

  List<HealthRecord> get records =>
      _filteredRecords.isNotEmpty ? _filteredRecords : _records;
  bool get isLoading => _isLoading;

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();
    _records = await DatabaseHelper.instance.readAllHealthRecords();
    _filteredRecords = []; 
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addRecord(HealthRecord record) async {
    await DatabaseHelper.instance.create(record);
    await loadRecords();
  }

  Future<void> updateRecord(HealthRecord record) async {
    await DatabaseHelper.instance.update(record);
    await loadRecords();
  }

  Future<void> deleteRecord(int id) async {
    await DatabaseHelper.instance.delete(id);
    await loadRecords();
  }

  void filterRecords(String query) {
    if (query.isEmpty) {
      _filteredRecords = [];
    } else {
      _filteredRecords = _records.where((record) {
        return record.date.contains(query);
      }).toList();
    }
    notifyListeners();
  }

  // For Dashboard
  int get totalStepsToday {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return _records
        .where((r) => r.date == today)
        .fold(0, (sum, item) => sum + item.steps);
  }

  int get totalCaloriesToday {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return _records
        .where((r) => r.date == today)
        .fold(0, (sum, item) => sum + item.calories);
  }

  int get totalWaterToday {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return _records
        .where((r) => r.date == today)
        .fold(0, (sum, item) => sum + item.water);
  }
}
