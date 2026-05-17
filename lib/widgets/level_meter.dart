import 'package:flutter/material.dart';

class LevelMeter extends StatelessWidget {
  final double level; // 0..1
  final double threshold; // 0..1
  final Color color;
  final String label;
  final IconData icon;

  const LevelMeter({
    super.key,
    required this.level,
    required this.threshold,
    required this.color,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final triggered = level >= threshold;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1828),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: triggered ? color : Colors.white.withValues(alpha: 0.04),
          width: triggered ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500)),
              const Spacer(),
              Text('${(level * 100).round()}',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Stack(
                children: [
                  Container(
                      height: 8, color: Colors.white.withValues(alpha: 0.06)),
                  FractionallySizedBox(
                    widthFactor: level.clamp(0.0, 1.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color.withValues(alpha: 0.6), color],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: constraints.maxWidth * threshold,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: Colors.white.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
