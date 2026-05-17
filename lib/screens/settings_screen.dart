import 'package:flutter/material.dart';

import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = SettingsService.instance;
  late TextEditingController _nameCtl;
  late TextEditingController _portCtl;

  @override
  void initState() {
    super.initState();
    _nameCtl = TextEditingController(text: _settings.babyName);
    _portCtl = TextEditingController(text: _settings.serverPort.toString());
    _settings.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _settings.removeListener(_onChange);
    _nameCtl.dispose();
    _portCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _section('Detection'),
          _sliderTile(
            icon: Icons.graphic_eq,
            label: 'Sound sensitivity',
            value: _settings.soundSensitivity,
            color: const Color(0xFFFFB4A2),
            onChanged: (v) => _settings.update(soundSensitivity: v),
          ),
          _sliderTile(
            icon: Icons.directions_run,
            label: 'Motion sensitivity',
            value: _settings.motionSensitivity,
            color: const Color(0xFFB7A6FF),
            onChanged: (v) => _settings.update(motionSensitivity: v),
          ),
          const SizedBox(height: 8),
          _section('Notifications'),
          _switchTile(
            icon: Icons.volume_up,
            label: 'Alert on sound',
            value: _settings.notifyOnSound,
            onChanged: (v) => _settings.update(notifyOnSound: v),
          ),
          _switchTile(
            icon: Icons.directions_run,
            label: 'Alert on motion',
            value: _settings.notifyOnMotion,
            onChanged: (v) => _settings.update(notifyOnMotion: v),
          ),
          const SizedBox(height: 8),
          _section('Baby station'),
          _switchTile(
            icon: Icons.nightlight_outlined,
            label: 'Night mode (boost preview)',
            value: _settings.nightMode,
            onChanged: (v) => _settings.update(nightMode: v),
          ),
          _switchTile(
            icon: Icons.brightness_low,
            label: 'Dim screen while monitoring',
            value: _settings.dimScreen,
            onChanged: (v) => _settings.update(dimScreen: v),
          ),
          _textTile(
            icon: Icons.child_friendly,
            label: 'Baby name',
            controller: _nameCtl,
            onSubmit: (s) => _settings.update(babyName: s),
          ),
          _textTile(
            icon: Icons.lan_outlined,
            label: 'Server port',
            controller: _portCtl,
            keyboardType: TextInputType.number,
            onSubmit: (s) {
              final p = int.tryParse(s);
              if (p != null && p > 1024 && p <= 65535) {
                _settings.update(serverPort: p);
              }
            },
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'BabyCam · v1.0 · MVP',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String s) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
        child: Text(s.toUpperCase(),
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: Colors.white.withValues(alpha: 0.5))),
      );

  Widget _sliderTile({
    required IconData icon,
    required String label,
    required double value,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1828),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Expanded(
                child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
            Text('${value.round()}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.2),
            ),
            child: Slider(min: 0, max: 100, value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1828),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.85)),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
        Switch(value: value, onChanged: onChanged),
      ]),
    );
  }

  Widget _textTile({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onSubmit,
    TextInputType? keyboardType,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1828),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.85)),
          const SizedBox(width: 10),
          SizedBox(
              width: 110,
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              textAlign: TextAlign.right,
              onSubmitted: onSubmit,
              onEditingComplete: () => onSubmit(controller.text),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
              ),
              style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
