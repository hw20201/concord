# proxy-ui-lab · Mist

A Flutter design lab for the **Concord / Chord proxy client UI**. It is a
living prototype, not the app: every screen is a mock with believable data, so
the visual language can be judged on a real device before it is ported.

## The Mist design language

Mist is built on a **Miuix / HyperOS** base with a quiet, dark palette:

- **Solid surfaces first.** Cards, rows, tool tiles, settings groups and the
  home core are flat `MistCard`s (`#16181F`, radius 18). Blur is the exception,
  not the rule.
- **Glass only as an accent.** `GlassAccent` is reserved for the search field
  and small controls, plus the bottom dock (a glass bar keeps page content from
  looking cut off behind it).
- **One blue accent** (`#3482FF`, Miuix blue). Jade / violet / amber / rose are
  semantic only: latency, status, per-tool tints.
- **No aurora.** The home background is a flat gradient with a faint blue tint
  and a vignette. The identity comes from components and the thread, not from
  colour blobs.
- **HyperOS-shaped controls.** 49×28 switch, chunky slider with a white thumb,
  capsule segmented control, icon-tile settings rows, labelled dock.

Palette (see `lib/mist/components.dart`):

| token | value | use |
| --- | --- | --- |
| `bg` | `#0B0C10` | app background |
| `surface` | `#16181F` | cards, dock tint |
| `surfaceHigh` | `#1F222B` | tracks, unchecked switch |
| `outline` | `#2A2E38` | hairline borders and dividers |
| `accent` | `#3482FF` | primary accent |
| `jade` / `violet` / `amber` / `rose` | semantic accents | latency, status, tool tints |

## Layout

```
lib/
  main.dart            ProxyLabApp -> MistApp
  common.dart          fonts, GlassPanel, StatusDot, Metric
  mist/
    components.dart    palette + all Mist widgets (card, switch, slider, dock...)
    background.dart    quiet backdrop (no fog, no blobs)
    home_page.dart     thread + core + speeds
    proxies_page.dart  search (glass), groups, nodes
    tools_page.dart    tool grid and last run
    settings_page.dart settings groups
    mist_app.dart      four tabs (IndexedStack) + dock
  variants/            earlier home concepts A-E (Aurora, Instrument, Paper, Glass, Mist)
  gallery.dart         variant gallery
test/
  mist_golden_test.dart  4 screen goldens + compact-phone overflow check
  home_golden_test.dart  variant goldens
  goldens/               committed golden PNGs
```

## Running and testing

The lab is pinned to Flutter 3.50.1 in this workspace. On a host where the
default pub cache is not writable, set `PUB_CACHE` first:

```sh
export PUB_CACHE=/home/museops/dsh-workspace/.pub-cache
flutter test                 # 11 tests, includes goldens
flutter test --update-goldens # after an intentional visual change
flutter run                  # device or emulator
```

## Building

Cloud builds are preferred from now on (GitHub Actions on the concord repo).
For a local debug build:

```sh
flutter build apk --debug
```

A release APK needs an AOT snapshot. On an ARM64 Linux host the bundled
`gen_snapshot` is an x86_64 binary that may crash under qemu; the workaround
used on 2026-12-04 was to run `gen_snapshot` natively on an x86 machine and
feed the resulting `app.so` back into `flutter build apk --release`.

## Status (2026-12-04)

- Four screens (Home / Proxies / Tools / Settings) on the Mist language.
- 11 tests passing; goldens committed.
- Verified on an Android 14 arm64 emulator (720×1280).
- Core integration is intentionally out of scope: this is a UI lab.
