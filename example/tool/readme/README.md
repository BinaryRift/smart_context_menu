# Record README videos

Run the commands from the repository root. The recorder starts the example
with Glass and Show touches enabled, navigates to the target, then records
full-screen gestures. Use portrait orientation, English and default text size.

## Setup

Install Python 3, Flutter and FFmpeg with ffprobe and libx264. For iOS use
Xcode with an installed simulator runtime. For Android install the SDK
emulator and platform tools and put `adb` and `emulator` on PATH.

Resolve the dependencies once so the Android build can use the offline pub
cache. Check the available scene IDs for each platform.

```sh
flutter pub get
(cd example && flutter pub get)
python3 example/tool/readme/capture.py --help
```

## Release media

The scripts use the first release heading in `CHANGELOG.md` to choose
`0_docs/raw_media/<version>/videos/`. Each release has its own directory.
Keep its screenshots in `screenshots/` and alternate takes in `retakes/`
alongside `videos/`. Git ignores these working files.

A successful take replaces the file for that scene. Pass `--out DIR` to
both scripts to work in a different directory, for example to compare
takes without replacing the selected videos.

## iOS Simulator

Choose a simulator with `xcrun simctl list devices available`. The debug
recording build replaces the installed example on that simulator.

```sh
udid="YOUR_SIMULATOR_UDID"
xcrun simctl bootstatus "$udid" -b
python3 example/tool/readme/capture.py ios "$udid"
```

After recording, restore the standard example and shut down the simulator
if you started it for this session.

```sh
(cd example && flutter build ios --simulator --debug --no-pub -t lib/main.dart)
xcrun simctl install "$udid" example/build/ios/iphonesimulator/Runner.app
xcrun simctl shutdown "$udid"
```

## Android emulator

Choose an ARM64 virtual device with `emulator -list-avds`. Start a temporary
instance in a separate terminal. The release build uses an application ID
ending in `.readme` so it can coexist with the standard example.

```sh
emulator -avd "YOUR_AVD_NAME" -gpu host -read-only -no-snapshot
```

After boot, find its serial with `adb devices`. Use the full serial,
including the `emulator-` prefix.

```sh
serial="YOUR_EMULATOR_SERIAL"
python3 example/tool/readme/capture.py android "$serial"
```

Run `adb -s "$serial" emu kill` when you finish recording.

## Record selected scenes

Append one or more scene IDs after the device identifier. To retry before
cleanup, set `scene` to an ID from `--help` and `takes` to a new directory.
Reuse the installed recording build on the same device with `--installed`.
Omit that flag after changing the example or the gestures in [record.dart](record.dart).

```sh
python3 example/tool/readme/capture.py ios "$udid" "$scene" --installed --out "$takes"
python3 example/tool/readme/review.py --out "$takes"
```

## Review

Run `python3 example/tool/readme/review.py` for the release directory or
use the same `--out DIR` as for capture. Open `index.html` in that directory.
The gallery links to the original variable-frame-rate MOV and MP4 files.
The smaller playback copies in `preview/` hold the last frame for one extra
second because system recorders can omit idle frames.
