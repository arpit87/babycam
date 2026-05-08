import 'package:babycam/services/lullaby_service.dart';
import 'package:babycam/models/event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lullaby catalog has entries', () {
    expect(kLullabies, isNotEmpty);
    expect(kLullabies.any((l) => l.id == 'lullaby'), isTrue);
  });

  test('event roundtrips through json', () {
    final e = MonitorEvent(
      time: DateTime.fromMillisecondsSinceEpoch(1_000_000),
      type: EventType.sound,
      message: 'hi',
    );
    final j = e.toJson();
    final e2 = MonitorEvent.fromJson(j);
    expect(e2.time, e.time);
    expect(e2.type, e.type);
    expect(e2.message, e.message);
  });
}
