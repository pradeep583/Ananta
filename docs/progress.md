# Akhada progress

## Phase 1: research and spike (2026-12-14)

Code: `flutter/`. Research: [research-flutter.md](research-flutter.md).
Status: **waiting for numbers from a real phone.** Nothing below is a phone measurement.

### Toolchain
- Flutter 3.50.3 (Dart 3.14.3) in `C:\Users\USER\flutter-3.50`. The older 3.24.5 is untouched.
- Build with the new SDK first on `PATH`, or Rive's build step picks up the old Dart:

```powershell
$env:PATH = "C:\Users\USER\flutter-3.50\flutter\bin;$env:PATH"
```

- The first build added Android NDK 28.2 (2.2 GB) and CMake 3.22.1 to the Android SDK.
- Rive CLI 1.14.1 in `C:\Users\USER\.rive` (PATH not changed, analytics off).

### Libraries added
| Library | Licence | Use | Effect on arm64 APK |
|---|---|---|---|
| `rive` 0.14.11 + `rive_native` 0.1.11 | MIT | comparison only | +7.9 MB |
| `flutter_lints` 6 (dev, from the template) | BSD-3 | lint | none |

`material_ui` and `cupertino_icons` from the new-project template were removed.

### Release APK size (`--release --split-per-abi`, debug signing)
| APK | without Rive | with Rive |
|---|---|---|
| arm64-v8a | 15,128,605 B | 23,040,040 B |
| armeabi-v7a | 12,535,649 B | 19,629,818 B |
| x86_64 (emulator) | 16,249,667 B | 24,698,523 B |

The figure file `figure.riv` is 50,029 B (both exercises).

### CustomPainter and Rive, same figure
Both are drawn from the same shapes and poses (`lib/figure/scene.dart`, `pose.dart`).
`tool/make_rive.dart` turns them into Rive markup with Rive's own SVG converter and adds keyframes.
Rive's docs advise against generating markup by script; done here so the two cannot drift apart.

| | CustomPainter | Rive |
|---|---|---|
| Extra size (arm64) | none | +7.9 MB |
| Follows light and dark | yes | no: colours are baked in without data binding |
| Account | none | needed to save a `.riv`; 50 publishes a month on the free plan |
| Splash screen | none | yes on the free plan |
| Half speed, pause | done | not wired in the spike |

### Changing the Rive figure
```powershell
dart run tool/make_rive.dart
C:\Users\USER\.rive\bin\rive.exe rive --publish
Copy-Item rive\build\figure.riv assets\rive\figure.riv
```

### Measuring on a phone
The app measures itself (no cable): open it, close it fully and reopen three times, scroll to the
bottom, **Spike: measure this phone** > **Run measurements** (about 100 s), **Copy results**.

### Performance budget (provisional)
Size limits come from the APKs above. Time limits are placeholders from outside guidance until the
phone numbers arrive.

| Metric | Target | Fails above | Basis |
|---|---|---|---|
| Release APK, arm64 | 20 MB | 25 MB | measured 15.1 MB without Rive |
| Cold start to first frame | 1.5 s | 2.5 s | placeholder |
| Frames over budget while the figure loops | under 1% | 5% | placeholder |
| Frame build / raster, p90 | 8 ms / 8 ms | 16 ms | 60 fps needs 16.7 ms |
| Memory while looping | to be set | | phone number needed |

### Emulator run (checks the measuring screen works; its timings are meaningless)
The headless emulator renders without a GPU.

```
Akhada spike, release build
phone: Google sdk_gphone64_x86_64, Android 13 (API 33), x86_64
screen: 1080x2337 px at 2.625x, 60 Hz
cold start ms, newest last: 4041,5296,3065,2288,7366,7971
frame budget: 16.7 ms; times are median/p90/p99/worst
idle (nothing moving): 0 frames, CPU 0.1% of one core, memory 76 MB
CustomPainter squat: 244 frames, 22.4 fps, build ms 0.6/1.4/9.1/19.4, raster ms 41.2/69.9/114.0/146.5, over budget 88.9%, CPU 73.6%, memory 76 MB
CustomPainter bench: 235 frames, 20.8 fps, build ms 0.6/1.5/26.1/40.6, raster ms 42.0/76.2/119.8/250.5, over budget 94.5%, CPU 79.7%, memory 76 MB
Rive renderer squat: 100 frames, 6.1 fps, build ms 74.9/118.4/216.0/296.9, raster ms 21.8/45.4/128.7/369.5, over budget 100.0%, CPU 102.5%, memory 85 MB
Rive renderer bench: 47 frames, 4.9 fps, build ms 137.6/305.8/790.6/790.6, raster ms 22.5/54.3/332.7/332.7, over budget 100.0%, CPU 101.3%, memory 85 MB
Rive via Flutter renderer squat: 188 frames, 18.3 fps, build ms 0.9/1.8/21.8/37.1, raster ms 48.3/80.9/121.3/162.8, over budget 96.3%, CPU 63.6%, memory 83 MB
Rive via Flutter renderer bench: 240 frames, 22.0 fps, build ms 0.8/1.1/5.3/50.5, raster ms 42.9/65.1/88.5/114.2, over budget 95.0%, CPU 81.0%, memory 83 MB
```

### Checks run
- `flutter analyze`: no issues. `flutter test`: 11 of 11 passed.
- Emulator screenshots in `flutter/screenshots/`: light, dark, text at 200%, animations off, logged sets,
  muscle map, bench press, measuring screen.
- Anti-slop checklist: passed after fixing a hidden divider and bench press taking the squat's weight.
  Calm mode, game off and offline states are not built yet.

### Unverified
- Everything on a real phone: speed, cold start, feel of the haptic, ₹ fallback (no ₹ on screen yet).
- Screen reader, sunlight, keyboard entry of weight on a phone.
- Whether the Rive splash screen shows in this build (none appeared in the screenshots).
- Flutter web, Compose, Lottie: not built or measured.
