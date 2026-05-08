import 'dart:async';

import 'package:flutter/material.dart';

import '../services/parent_client.dart';
import '../services/settings_service.dart';
import '../widgets/level_meter.dart';

class ParentStationScreen extends StatefulWidget {
  const ParentStationScreen({super.key});

  @override
  State<ParentStationScreen> createState() => _ParentStationScreenState();
}

class _ParentStationScreenState extends State<ParentStationScreen> {
  final ParentClient _client = ParentClient();
  final TextEditingController _hostCtl = TextEditingController();
  final TextEditingController _portCtl = TextEditingController(text: '8088');
  bool _connecting = false;

  @override
  void initState() {
    super.initState();
    _portCtl.text = SettingsService.instance.serverPort.toString();
    _client.addListener(_onClient);
  }

  void _onClient() {
    if (mounted) setState(() {});
  }

  Future<void> _connect() async {
    final host = _hostCtl.text.trim();
    final port = int.tryParse(_portCtl.text.trim()) ?? 8088;
    if (host.isEmpty) return;
    setState(() => _connecting = true);
    _client.connect(host, port);
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() => _connecting = false);
  }

  @override
  void dispose() {
    _client.removeListener(_onClient);
    _client.disconnect();
    _hostCtl.dispose();
    _portCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connected = _client.connected;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Station'),
        actions: [
          if (connected)
            IconButton(
              icon: const Icon(Icons.link_off),
              tooltip: 'Disconnect',
              onPressed: _client.disconnect,
            ),
        ],
      ),
      body: SafeArea(
        child: connected ? _buildConnected() : _buildConnect(),
      ),
    );
  }

  Widget _buildConnect() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const SizedBox(height: 12),
        const Text('Connect to baby',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        const SizedBox(height: 6),
        Text(
          'Open BabyCam on the baby device, start the Baby Station and enter its address shown there.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), height: 1.4),
        ),
        const SizedBox(height: 24),
        _Field(
          label: 'Baby station IP',
          controller: _hostCtl,
          hint: '192.168.1.42',
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 12),
        _Field(
          label: 'Port',
          controller: _portCtl,
          hint: '8088',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _connecting ? null : _connect,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFFB4A2),
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: _connecting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                )
              : const Text('Connect',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        ),
        if (_client.error != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.redAccent, size: 18),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(_client.error!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 13))),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildConnected() {
    final s = _client.status;
    final settings = SettingsService.instance;
    final soundThr = settings.soundSensitivity / 100;
    final motionThr = settings.motionSensitivity / 100;
    final alert = s != null && (s.sound >= soundThr || s.motion >= motionThr);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                color: Colors.black,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_client.frame != null)
                      Image.memory(_client.frame!, fit: BoxFit.cover, gaplessPlayback: true)
                    else
                      const Center(
                        child: CircularProgressIndicator(color: Color(0xFFB7A6FF)),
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
                    if (alert)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB4A2),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.notifications_active, size: 12, color: Colors.black),
                            SizedBox(width: 6),
                            Text('ALERT',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: LevelMeter(
                  level: s?.sound ?? 0,
                  threshold: soundThr,
                  color: const Color(0xFFFFB4A2),
                  label: 'Sound',
                  icon: Icons.graphic_eq,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LevelMeter(
                  level: s?.motion ?? 0,
                  threshold: motionThr,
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
          child: Container(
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
                    color: Colors.greenAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.cloud_done_outlined,
                      color: Colors.greenAccent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s?.baby ?? 'Baby',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('Connected to ${_client.host}:${_client.port}',
                          style: TextStyle(
                              fontSize: 11, color: Colors.white.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  const _Field({required this.label, required this.controller, this.hint, this.keyboardType});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.7),
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 15, fontFamily: 'monospace'),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
            filled: true,
            fillColor: const Color(0xFF1B1828),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }
}
