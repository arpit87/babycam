enum EventType { motion, sound, lullaby, connection, info }

class MonitorEvent {
  final DateTime time;
  final EventType type;
  final String message;

  MonitorEvent({required this.time, required this.type, required this.message});

  Map<String, dynamic> toJson() => {
        't': time.millisecondsSinceEpoch,
        'k': type.index,
        'm': message,
      };

  factory MonitorEvent.fromJson(Map<String, dynamic> j) => MonitorEvent(
        time: DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
        type: EventType.values[j['k'] as int],
        message: j['m'] as String,
      );
}
