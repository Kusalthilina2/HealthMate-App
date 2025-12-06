import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/health_record.dart';

class HealthProvider with ChangeNotifier {
  List<HealthRecord> _records = [];
  List<HealthRecord> get records => [..._records];

  // Load all records from DB
  Future<void> loadAll() async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query(DatabaseHelper.tableHealth, orderBy: 'date DESC');
    _records = maps.map((m) => HealthRecord.fromMap(m)).toList();
    notifyListeners();
  }

  Future<void> insert(HealthRecord record) async {
    final db = await DatabaseHelper.instance.database;
    final id = await db.insert(DatabaseHelper.tableHealth, record.toMap());
    record.id = id;
    _records.insert(0, record);
    notifyListeners();
  }

  Future<void> update(HealthRecord record) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(DatabaseHelper.tableHealth, record.toMap(),
        where: 'id = ?', whereArgs: [record.id]);
    final idx = _records.indexWhere((r) => r.id == record.id);
    if (idx >= 0) {
      _records[idx] = record;
      notifyListeners();
    }
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete(DatabaseHelper.tableHealth, where: 'id = ?', whereArgs: [id]);
    _records.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  List<HealthRecord> searchByDate(String isoDate) {
    return _records.where((r) => r.date == isoDate).toList();
  }

  int todayWater() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final rec = _records.firstWhere(
        (r) => r.date == today,
        orElse: () => HealthRecord(date: today, steps: 0, calories: 0, water: 0));
    return rec.water;
  }

  int todaySteps() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final rec = _records.firstWhere(
        (r) => r.date == today,
        orElse: () => HealthRecord(date: today, steps: 0, calories: 0, water: 0));
    return rec.steps;
  }

  int todayCalories() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final rec = _records.firstWhere(
        (r) => r.date == today,
        orElse: () => HealthRecord(date: today, steps: 0, calories: 0, water: 0));
    return rec.calories;
  }
}
