import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/client.dart';
import '../models.dart';
import '../notifications.dart';
import 'auth_state.dart';

class AdminState extends ChangeNotifier {
  AdminState(this._api, this._auth) {
    _auth.addListener(_onAuth);
  }

  final ApiClient _api;
  final AuthState _auth;

  AdminOverview? overview;
  List<StoreOrder> orders = const [];
  List<StaffAlert> alerts = const [];
  int unreadCount = 0;
  String? orderStatus;
  bool loadingOverview = false;
  bool loadingOrders = false;
  bool loadingAlerts = false;
  String? error;
  Timer? _timer;
  bool _started = false;

  void _onAuth() {
    if (_auth.isAdmin) {
      start();
    } else {
      stop();
    }
  }

  Future<void> start() async {
    if (!_auth.isAdmin) return;
    if (!_started) {
      _started = true;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 15), (_) => refreshAlerts(notify: true));
    }
    await Future.wait([loadOverview(), loadOrders(), refreshAlerts(notify: true)]);
  }

  void stop() {
    _started = false;
    _timer?.cancel();
    _timer = null;
    overview = null;
    orders = const [];
    alerts = const [];
    unreadCount = 0;
    error = null;
    notifyListeners();
  }

  Future<void> loadOverview() async {
    if (!_auth.isAdmin) return;
    loadingOverview = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.get<Map<String, dynamic>>('/v1/reports/overview');
      overview = AdminOverview.fromJson(data);
    } catch (err) {
      error = err.toString();
    } finally {
      loadingOverview = false;
      notifyListeners();
    }
  }

  Future<void> loadOrders({String? status}) async {
    if (!_auth.isAdmin) return;
    if (status != null) orderStatus = status.isEmpty ? null : status;
    loadingOrders = true;
    notifyListeners();
    try {
      final data = await _api.get<List<dynamic>>(
        '/v1/orders',
        query: orderStatus == null ? null : {'status': orderStatus!},
      );
      orders = [
        for (final item in data)
          if (item is Map<String, dynamic>) StoreOrder.fromJson(item),
      ];
    } catch (err) {
      error = err.toString();
    } finally {
      loadingOrders = false;
      notifyListeners();
    }
  }

  Future<void> refreshAlerts({bool notify = false}) async {
    if (!_auth.isAdmin) return;
    loadingAlerts = true;
    try {
      final data = await _api.get<Map<String, dynamic>>('/v1/staff/alerts');
      unreadCount = (data['unreadCount'] as num?)?.toInt() ?? 0;
      alerts = [
        for (final item in data['items'] as List? ?? [])
          if (item is Map<String, dynamic>) StaffAlert.fromJson(item),
      ];
      if (notify) await _notifyNew(alerts.where((item) => item.unread).toList());
    } catch (_) {
    } finally {
      loadingAlerts = false;
      notifyListeners();
    }
  }

  Future<void> markRead(String id) async {
    await _api.post('/v1/staff/alerts/$id/read');
    await refreshAlerts();
  }

  Future<void> markAllRead() async {
    await _api.post('/v1/staff/alerts/read-all');
    await refreshAlerts();
  }

  Future<void> _notifyNew(List<StaffAlert> unread) async {
    if (unread.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey('notifiedAlerts')) {
        await prefs.setStringList('notifiedAlerts', [for (final item in unread) item.id]);
        return;
      }
      final seen = {...(prefs.getStringList('notifiedAlerts') ?? const <String>[])};
      final fresh = unread.where((item) => !seen.contains(item.id)).toList();
      if (fresh.isEmpty) return;
      for (final alert in fresh.take(5)) {
        await OrderNotifier.show(
          id: alert.id.hashCode & 0x7fffffff,
          title: alert.title,
          body: alert.body,
        );
        seen.add(alert.id);
      }
      final stored = seen.toList();
      await prefs.setStringList(
        'notifiedAlerts',
        stored.length > 200 ? stored.sublist(stored.length - 200) : stored,
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuth);
    _timer?.cancel();
    super.dispose();
  }
}
