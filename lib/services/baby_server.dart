import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../models/event.dart';

/// Minimal HTTP server that exposes baby station status and the latest
/// camera frame as JPEG so a parent device on the same WiFi can poll it.
///
/// Endpoints:
///   GET /status        -> JSON { sound, motion, ts, baby }
///   GET /snapshot.jpg  -> latest JPEG frame
///   GET /events        -> JSON list of recent events
class BabyServer extends ChangeNotifier {
  HttpServer? _server;
  Uint8List? _latestJpeg;
  double _soundLevel = 0;
  double _motionLevel = 0;
  String _babyName = 'Baby';
  int _port = 8088;
  String? _ip;
  final List<Map<String, dynamic>> _events = [];

  bool get isRunning => _server != null;
  String? get ip => _ip;
  int get port => _port;

  Future<void> start({required int port, required String babyName, String? ip}) async {
    if (_server != null) return;
    _port = port;
    _babyName = babyName;
    _ip = ip;
    _server = await HttpServer.bind(InternetAddress.anyIPv4, port, shared: true);
    _server!.listen(_handle, onError: (_) {});
    notifyListeners();
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    notifyListeners();
  }

  void updateFrame(Uint8List jpeg) {
    _latestJpeg = jpeg;
  }

  void updateLevels({double? sound, double? motion}) {
    if (sound != null) _soundLevel = sound;
    if (motion != null) _motionLevel = motion;
  }

  void pushEvent(EventType type, String message) {
    _events.add({
      't': DateTime.now().millisecondsSinceEpoch,
      'k': type.index,
      'm': message,
    });
    if (_events.length > 50) _events.removeAt(0);
  }

  Future<void> _handle(HttpRequest req) async {
    try {
      final p = req.uri.path;
      req.response.headers.add('Access-Control-Allow-Origin', '*');
      if (p == '/status') {
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode({
          'baby': _babyName,
          'sound': _soundLevel,
          'motion': _motionLevel,
          'ts': DateTime.now().millisecondsSinceEpoch,
          'hasFrame': _latestJpeg != null,
        }));
      } else if (p == '/snapshot.jpg') {
        if (_latestJpeg == null) {
          req.response.statusCode = 404;
        } else {
          req.response.headers.contentType = ContentType('image', 'jpeg');
          req.response.add(_latestJpeg!);
        }
      } else if (p == '/events') {
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode(_events));
      } else if (p == '/') {
        req.response.headers.contentType = ContentType.html;
        req.response.write('<html><body style="background:#111;color:#fff;font-family:sans-serif;padding:24px">'
            '<h1>👶 BabyCam Station</h1>'
            '<p>Baby: $_babyName</p>'
            '<p>Use the BabyCam app on another device — connect to <code>${_ip ?? "this device"}:$_port</code></p>'
            '<img src="/snapshot.jpg" style="max-width:100%;border-radius:12px"/>'
            '</body></html>');
      } else {
        req.response.statusCode = 404;
      }
    } catch (_) {
      try {
        req.response.statusCode = 500;
      } catch (_) {}
    } finally {
      await req.response.close();
    }
  }
}
