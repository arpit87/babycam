import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class BabyStatus {
  final String baby;
  final double sound;
  final double motion;
  final DateTime ts;
  final bool hasFrame;
  BabyStatus({required this.baby, required this.sound, required this.motion, required this.ts, required this.hasFrame});
}

/// Polls the baby station for status and frames over HTTP.
class ParentClient extends ChangeNotifier {
  String host = '';
  int port = 8088;

  Timer? _statusTimer;
  Timer? _frameTimer;

  BabyStatus? status;
  Uint8List? frame;
  bool connected = false;
  String? error;

  void connect(String host, int port) {
    disconnect();
    this.host = host;
    this.port = port;
    error = null;
    _statusTimer = Timer.periodic(const Duration(seconds: 1), (_) => _pollStatus());
    _frameTimer = Timer.periodic(const Duration(milliseconds: 500), (_) => _pollFrame());
    _pollStatus();
    _pollFrame();
    notifyListeners();
  }

  void disconnect() {
    _statusTimer?.cancel();
    _frameTimer?.cancel();
    _statusTimer = null;
    _frameTimer = null;
    connected = false;
    status = null;
    frame = null;
    notifyListeners();
  }

  String get _base => 'http://$host:$port';

  Future<void> _pollStatus() async {
    try {
      final res = await http
          .get(Uri.parse('$_base/status'))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        status = BabyStatus(
          baby: j['baby'] as String? ?? 'Baby',
          sound: (j['sound'] as num?)?.toDouble() ?? 0,
          motion: (j['motion'] as num?)?.toDouble() ?? 0,
          ts: DateTime.fromMillisecondsSinceEpoch((j['ts'] as int?) ?? DateTime.now().millisecondsSinceEpoch),
          hasFrame: j['hasFrame'] as bool? ?? false,
        );
        connected = true;
        error = null;
      }
    } catch (e) {
      connected = false;
      error = 'Cannot reach $host:$port';
    }
    notifyListeners();
  }

  Future<void> _pollFrame() async {
    if (!connected) return;
    try {
      final res = await http
          .get(Uri.parse('$_base/snapshot.jpg'))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        frame = res.bodyBytes;
        notifyListeners();
      }
    } catch (_) {}
  }
}
