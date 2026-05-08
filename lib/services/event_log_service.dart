import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';

class EventLogService extends ChangeNotifier {
  EventLogService._();
  static final EventLogService instance = EventLogService._();

  static const _key = 'eventLog';
  static const int _maxEvents = 200;

  late SharedPreferences _prefs;
  final List<MonitorEvent> _events = [];

  List<MonitorEvent> get events => List.unmodifiable(_events.reversed);

  Future<void> load(SharedPreferences prefs) async {
    _prefs = prefs;
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _events
        ..clear()
        ..addAll(list.map((e) => MonitorEvent.fromJson(e as Map<String, dynamic>)));
    } catch (_) {/* ignore corrupt log */}
  }

  Future<void> add(EventType type, String message) async {
    _events.add(MonitorEvent(time: DateTime.now(), type: type, message: message));
    if (_events.length > _maxEvents) {
      _events.removeRange(0, _events.length - _maxEvents);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> clear() async {
    _events.clear();
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _prefs.setString(_key, jsonEncode(_events.map((e) => e.toJson()).toList()));
  }
}
