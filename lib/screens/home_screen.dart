import 'package:flutter/material.dart';

import '../widgets/gradient_card.dart';
import 'baby_station_screen.dart';
import 'parent_station_screen.dart';
import 'settings_screen.dart';
import 'events_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB7A6FF), Color(0xFFFFB4A2)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.child_care, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'BabyCam',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                'Pick a role',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Use two devices on the same WiFi —\none watches, the other listens.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withValues(alpha: 0.6),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              GradientCard(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6F5FCB), Color(0xFFB7A6FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BabyStationScreen()),
                ),
                child: _RoleCardContent(
                  emoji: '👶',
                  title: 'Baby Station',
                  body: 'Place this device near the crib. It streams the camera, listens for sound and detects motion.',
                  cta: 'Start watching',
                ),
              ),
              const SizedBox(height: 16),
              GradientCard(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE57F75), Color(0xFFFFB4A2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ParentStationScreen()),
                ),
                child: _RoleCardContent(
                  emoji: '👀',
                  title: 'Parent Station',
                  body: 'Keep this with you. Watch the live feed, get sound and motion alerts in real time.',
                  cta: 'Connect to baby',
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: _MiniTile(
                      icon: Icons.event_note_outlined,
                      label: 'Event log',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EventsScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MiniTile(
                      icon: Icons.tune,
                      label: 'Settings',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCardContent extends StatelessWidget {
  final String emoji;
  final String title;
  final String body;
  final String cta;
  const _RoleCardContent({
    required this.emoji,
    required this.title,
    required this.body,
    required this.cta,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 38)),
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 8),
          Text(body,
              style: TextStyle(
                  fontSize: 14, height: 1.4, color: Colors.white.withValues(alpha: 0.85))),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(cta,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
            ]),
          ),
        ],
      ),
    );
  }
}

class _MiniTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MiniTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B1828),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(icon, color: Colors.white.withValues(alpha: 0.85)),
              const SizedBox(height: 8),
              Text(label,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}
