import 'package:flutter/material.dart';

import '../services/lullaby_service.dart';

class LullabiesSheet extends StatefulWidget {
  const LullabiesSheet({super.key});

  @override
  State<LullabiesSheet> createState() => _LullabiesSheetState();
}

class _LullabiesSheetState extends State<LullabiesSheet> {
  final _svc = LullabyService.instance;

  @override
  void initState() {
    super.initState();
    _svc.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _svc.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lullabies & soothing sounds',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Loops until you stop them',
                style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6))),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final l in kLullabies)
                  _LullabyChip(
                    lullaby: l,
                    selected: _svc.current?.id == l.id && _svc.isPlaying,
                    onTap: () {
                      if (_svc.current?.id == l.id && _svc.isPlaying) {
                        _svc.stop();
                      } else {
                        _svc.play(l);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(Icons.volume_down, size: 18),
                Expanded(
                  child: Slider(
                    value: _svc.volume,
                    onChanged: (v) => _svc.setVolume(v),
                  ),
                ),
                const Icon(Icons.volume_up, size: 18),
              ],
            ),
            if (_svc.isPlaying)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB7A6FF).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.music_note, color: Color(0xFFB7A6FF)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Now playing • ${_svc.current?.title ?? ""}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.stop_circle, color: Color(0xFFB7A6FF)),
                        onPressed: _svc.stop,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LullabyChip extends StatelessWidget {
  final Lullaby lullaby;
  final bool selected;
  final VoidCallback onTap;
  const _LullabyChip({required this.lullaby, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFB7A6FF) : const Color(0xFF1B1828),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(lullaby.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lullaby.title,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: selected ? Colors.black : Colors.white)),
                  Text(lullaby.subtitle,
                      style: TextStyle(
                          fontSize: 11,
                          color: selected
                              ? Colors.black.withValues(alpha: 0.6)
                              : Colors.white.withValues(alpha: 0.5))),
                ],
              ),
              const SizedBox(width: 8),
              Icon(selected ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  color: selected ? Colors.black : const Color(0xFFB7A6FF), size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
