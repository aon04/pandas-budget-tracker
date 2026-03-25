import 'dart:convert';

import 'package:panda_budget_tracker/models/budget_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const _userKey = 'local_user';
  static const _entriesKey = 'budget_entries';
  static const _monthlyBudgetKey = 'monthly_budget';
  static const _darkModeKey = 'always_dark';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? getUsername() => _prefs.getString(_userKey);

  Future<void> saveUsername(String username) async {
    await _prefs.setString(_userKey, username.trim());
  }

  Future<void> logout() async {
    await _prefs.remove(_userKey);
  }

  List<BudgetEntry> getEntries() {
    final raw = _prefs.getStringList(_entriesKey) ?? [];
    return raw
        .map((e) => BudgetEntry.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> saveEntries(List<BudgetEntry> entries) async {
    final raw = entries.map((e) => jsonEncode(e.toJson())).toList();
    await _prefs.setStringList(_entriesKey, raw);
  }

  double getMonthlyBudget() => _prefs.getDouble(_monthlyBudgetKey) ?? 15000;

  Future<void> saveMonthlyBudget(double value) async {
    await _prefs.setDouble(_monthlyBudgetKey, value);
  }

  bool getDarkMode() => _prefs.getBool(_darkModeKey) ?? true;

  Future<void> saveDarkMode(bool value) async {
    await _prefs.setBool(_darkModeKey, value);
  }
}
