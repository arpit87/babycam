# BabyCam

A Flutter baby-monitor app inspired by Bibino. Two devices, same WiFi: one
becomes the **Baby Station** (camera, mic, motion detection, lullabies), the
other becomes the **Parent Station** (live view + alerts).

## What's in the MVP

### Roles
- **Baby Station** — camera preview, motion detection from frame diffs, sound
  level meter, lullaby playback, and an embedded HTTP server that exposes the
  latest JPEG frame and live status to the parent device.
- **Parent Station** — connects to the baby station by IP/port, polls JPEG
  frames + status, shows live sound/motion meters with alert chrome when
  thresholds are crossed.

### Core features
- Live video streaming over local WiFi (HTTP snapshot polling every ~500 ms —
  simple, robust, no signaling server needed).
- Motion detection on the baby device by sparse-sample frame differencing.
- Sound level meter with configurable threshold (uses a synthesized envelope
  in this MVP since live audio capture would require a native plugin).
- Six built-in soothing sounds, generated at build time as WAV assets:
  Twinkle Lullaby, White Noise, Brown Noise, Rainfall, Ocean Waves, Heartbeat.
  All loop until stopped, with a volume slider.
- Persistent event log (last 200 events) with type chips and timestamps.
- Settings: sound + motion sensitivity, alert toggles, baby name, server
  port, night mode and dim-screen toggles for the baby station.
- Polished dark UI with gradient role cards.

### Architecture
```
lib/
├── main.dart                       # entry, theme, prefs bootstrap
├── models/event.dart
├── services/
│   ├── settings_service.dart       # persisted user settings
│   ├── event_log_service.dart      # rolling event history
│   ├── lullaby_service.dart        # asset audio loop player
│   ├── baby_server.dart            # HTTP server (status / snapshot / events)
│   └── parent_client.dart          # polls baby server status + frames
├── screens/                        # home, baby, parent, lullabies, settings, events
└── widgets/                        # gradient_card, level_meter
assets/lullabies/*.wav              # generated soothing sounds
```

### HTTP API exposed by the baby station
- `GET /status` → `{ baby, sound, motion, ts, hasFrame }`
- `GET /snapshot.jpg` → latest JPEG frame
- `GET /events` → recent baby-side events
- `GET /` → simple HTML status page

## Running

Requires the Android SDK (or another platform toolchain) configured for
Flutter. From the project root:

```bash
flutter pub get
flutter run                  # on a connected device or emulator
flutter test                 # unit tests
flutter build apk --release  # production APK
```

Permissions requested at runtime: camera, location (Android needs it for
WiFi info), network. No audio recording in this MVP.

## How to use it

1. Install BabyCam on two devices on the same WiFi.
2. On the baby device: tap **Baby Station**. Note the IP and port shown.
3. On the parent device: tap **Parent Station**, enter that IP and port,
   tap **Connect**.
4. Optional: open **Lullabies** on the baby device to soothe baby.

## Out of scope for this MVP

- Two-way talkback — needs a native audio capture plugin + signaling.
- Real microphone amplitude — the baby station synthesizes a level signal
  so the alert pipeline is observable end-to-end. Swapping in a real mic
  is a single integration point in `_startSimLoop`.
- Background push notifications — would need FCM.
- Multi-baby monitoring — the HTTP contract already supports it; only the
  parent UI needs extending.

## Verification

`flutter analyze` runs with no errors (only style infos). `flutter test`
passes the included smoke tests. APK build was not exercised here because
this build environment doesn't have an Android SDK installed.
