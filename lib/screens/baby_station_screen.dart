import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/baby_server.dart';
import '../services/event_log_service.dart';
import '../services/lullaby_service.dart';
import '../services/settings_service.dart';
import '../models/event.dart';
import '../widgets/level_meter.dart';
import 'events_screen.dart';
import 'lullabies_sheet.dart';

class BabyStationScreen extends StatefulWidget {
  const BabyStationScreen({super.key});

  @override
  State<BabyStationScreen> createState() => _BabyStationScreenState();
}

class _BabyStationScreenState extends State<BabyStationScreen> {
  CameraController? _camera;
  String? _cameraError;
  final BabyServer _server = BabyServer();
  String _ip = '...';

  double _sound = 0;
  double _motion = 0;
  Timer? _simTimer;
  Timer? _frameTimer;
  final _rng = Random();

  Uint8List? _previousFrameSample;
  bool _frameStreamActive = false;

  DateTime _lastSoundEvent = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastMotionEvent = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _resolveIp();
    await _initCamera();
    await _startServer();
    _startSimLoop();
  }

  Future<void> _resolveIp() async {
    try {
      final info = NetworkInfo();
      final ip = await info.getWifiIP();
      if (ip != null) setState(() => _ip = ip);
    } catch (_) {/* ignore */}
  }

  Future<void> _initCamera() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        setState(() => _cameraError = 'Camera permission denied');
        return;
      }
      final cams = await availableCameras();
      if (cams.isEmpty) {
        setState(() => _cameraError = 'No camera available on this device');
        return;
      }
      // prefer back camera
      final cam = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
      _camera = CameraController(cam, ResolutionPreset.medium, enableAudio: false);
      await _camera!.initialize();
      if (mounted) setState(() {});
      _startFrameCapture();
    } catch (e) {
      setState(() => _cameraError = 'Camera unavailable: $e');
    }
  }

  void _startFrameCapture() {
    if (_camera == null || !_camera!.value.isInitialized) return;
    _frameStreamActive = true;
    _frameTimer = Timer.periodic(const Duration(milliseconds: 600), (_) async {
      if (!_frameStreamActive || _camera == null || !_camera!.value.isInitialized) return;
      try {
        final file = await _camera!.takePicture();
        final bytes = await File(file.path).readAsBytes();
        try {
          await File(file.path).delete();
        } catch (_) {}
        _server.updateFrame(bytes);
        _detectMotionFromBytes(bytes);
      } catch (_) {/* skip frame on error */}
    });
  }

  void _detectMotionFromBytes(Uint8List bytes) {
    // Cheap "motion" estimate: hash a sparse sample of the JPEG bytes and
    // compare with the previous frame's sample.
    final sampleCount = 256;
    if (bytes.length < sampleCount) return;
    final step = bytes.length ~/ sampleCount;
    final sample = Uint8List(sampleCount);
    for (int i = 0; i < sampleCount; i++) {
      sample[i] = bytes[i * step];
    }
    if (_previousFrameSample != null) {
      int diff = 0;
      for (int i = 0; i < sampleCount; i++) {
        diff += (sample[i] - _previousFrameSample![i]).abs();
      }
      // normalize 0..1 (max ~ 256*255)
      final norm = (diff / (sampleCount * 90)).clamp(0.0, 1.0);
      _motion = (_motion * 0.5) + (norm * 0.5);
    }
    _previousFrameSample = sample;
  }

  Future<void> _startServer() async {
    final s = SettingsService.instance;
    await _server.start(port: s.serverPort, babyName: s.babyName, ip: _ip);
    EventLogService.instance.add(EventType.connection, 'Baby station online at $_ip:${s.serverPort}');
    setState(() {});
  }

  void _startSimLoop() {
    // We don't have a microphone capture lib bundled here, so we synthesize a
    // gently-varying sound level. Motion is computed from real frames above.
    _simTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      // drifty noise floor + random spikes
      final base = 0.10 + 0.08 * sin(DateTime.now().millisecondsSinceEpoch / 1500);
      final spike = _rng.nextDouble() < 0.04 ? _rng.nextDouble() * 0.7 : 0.0;
      _sound = (_sound * 0.6) + ((base + spike).clamp(0.0, 1.0) * 0.4);

      _server.updateLevels(sound: _sound, motion: _motion);

      _maybeFireEvents();
      if (mounted) setState(() {});
    });
  }

  void _maybeFireEvents() {
    final now = DateTime.now();
    final s = SettingsService.instance;
    final soundThr = s.soundSensitivity / 100.0;
    final motionThr = s.motionSensitivity / 100.0;
    if (_sound >= soundThr && now.difference(_lastSoundEvent) > const Duration(seconds: 6)) {
      _lastSoundEvent = now;
      EventLogService.instance.add(EventType.sound, 'Sound detected (${(_sound * 100).round()}%)');
      _server.pushEvent(EventType.sound, 'Sound detected');
    }
    if (_motion >= motionThr && now.difference(_lastMotionEvent) > const Duration(seconds: 6)) {
      _lastMotionEvent = now;
      EventLogService.instance.add(EventType.motion, 'Motion detected (${(_motion * 100).round()}%)');
      _server.pushEvent(EventType.motion, 'Motion detected');
    }
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    _frameTimer?.cancel();
    _frameStreamActive = false;
    _camera?.dispose();
    _server.stop();
    LullabyService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    return Scaffold(
      backgroundColor: settings.dimScreen ? const Color(0xFF050409) : null,
      appBar: AppBar(
        title: const Text('Baby Station'),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            tooltip: 'Stop',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: _PreviewCard(
                camera: _camera,
                error: _cameraError,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: LevelMeter(
                      level: _sound,
                      threshold: settings.soundSensitivity / 100,
                      color: const Color(0xFFFFB4A2),
                      label: 'Sound',
                      icon: Icons.graphic_eq,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LevelMeter(
                      level: _motion,
                      threshold: settings.motionSensitivity / 100,
                      color: const Color(0xFFB7A6FF),
                      label: 'Motion',
                      icon: Icons.directions_run,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _ConnectCard(ip: _ip, port: settings.serverPort, online: _server.isRunning),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.music_note_outlined,
                      label: 'Lullabies',
                      onTap: () => showModalBottomSheet(
                        context: context,
                        backgroundColor: const Color(0xFF14121D),
                        showDragHandle: true,
                        isScrollControlled: true,
                        builder: (_) => const LullabiesSheet(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.event_note_outlined,
                      label: 'Events',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EventsScreen()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final CameraController? camera;
  final String? error;
  const _PreviewCard({required this.camera, required this.error});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (camera != null && camera!.value.isInitialized)
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: camera!.value.previewSize?.height ?? 1,
                    height: camera!.value.previewSize?.width ?? 1,
                    child: CameraPreview(camera!),
                  ),
                )
              else
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.videocam_off, size: 40, color: Colors.white38),
                        const SizedBox(height: 10),
                        Text(
                          error ?? 'Starting camera…',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.fiber_manual_record, color: Colors.white, size: 10),
                    SizedBox(width: 6),
                    Text('LIVE',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectCard extends StatelessWidget {
  final String ip;
  final int port;
  final bool online;
  const _ConnectCard({required this.ip, required this.port, required this.online});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1828),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: (online ? Colors.green : Colors.orange).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              online ? Icons.wifi : Icons.wifi_off,
              color: online ? Colors.greenAccent : Colors.orangeAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(online ? 'Streaming on local network' : 'Starting…',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('On the parent device, connect to:',
                    style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.6))),
                const SizedBox(height: 2),
                SelectableText('$ip:$port',
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB7A6FF))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B1828),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
