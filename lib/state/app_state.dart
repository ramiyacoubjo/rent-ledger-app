import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../models/accounting.dart';
import '../models/ledger.dart';

class AppState extends ChangeNotifier {
  AppState({ApiClient? client}) : api = client ?? ApiClient();

  final ApiClient api;
  Account? account;
  LedgerData? ledger;
  List<MonthSummary> months = const [];
  bool booting = true;
  bool loading = false;
  String? error;
  int year = DateTime.now().year < 2026 ? 2026 : DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  bool get isLoggedIn => account != null;

  MonthSummary? get currentMonthSummary {
    if (months.isEmpty) return null;
    final index = (selectedMonth - 1).clamp(0, months.length - 1);
    return months[index];
  }

  Future<void> bootstrap() async {
    booting = true;
    error = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      api.sessionId = prefs.getString('sessionId');
      api.csrf = prefs.getString('csrf');
      final session = await api.get('session');
      await _persistSession();
      if (session['account'] is Map) {
        account = Account.fromJson(Map<String, dynamic>.from(session['account'] as Map));
        await loadLedger();
      } else {
        account = null;
        ledger = null;
        months = const [];
      }
    } catch (e) {
      account = null;
      ledger = null;
      months = const [];
      error = e.toString();
    } finally {
      booting = false;
      notifyListeners();
    }
  }

  Future<void> login(String username, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await api.get('session');
      final result = await api.post('login', {
        'username': username.trim(),
        'password': password,
      });
      final accountJson = result['account'];
      if (accountJson is! Map) {
        throw ApiException('رد الدخول غير مكتمل من الخادم.');
      }
      account = Account.fromJson(Map<String, dynamic>.from(accountJson));
      await _persistSession();
      notifyListeners();
      await loadLedger();
    } catch (e) {
      account = null;
      ledger = null;
      months = const [];
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await api.post('logout');
    } catch (_) {}
    account = null;
    ledger = null;
    months = const [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('sessionId');
    await prefs.remove('csrf');
    notifyListeners();
  }

  Future<void> loadLedger({int? forYear}) async {
    loading = true;
    error = null;
    if (forYear != null) year = forYear;
    notifyListeners();
    try {
      final json = await api.get('ledger', {'year': '$year'});
      ledger = LedgerData.fromJson(json);
      months = buildAccounting(ledger!);
      if (ledger!.currentPeriod ~/ 100 == year) {
        selectedMonth = ledger!.currentPeriod % 100;
      }
      if (json['account'] is Map) {
        account = Account.fromJson(Map<String, dynamic>.from(json['account'] as Map));
      }
      await _persistSession();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void selectMonth(int month) {
    selectedMonth = month.clamp(1, 12);
    notifyListeners();
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (api.sessionId != null) await prefs.setString('sessionId', api.sessionId!);
    if (api.csrf != null) await prefs.setString('csrf', api.csrf!);
  }
}
