# PicCraft - Design Spec & Build Guide

Single source of truth for the PicCraft UI build. Every later prompt (A2, A3, B1, C1, ...) must read this file first.

---

## 1. Overview

| Item | Value |
| --- | --- |
| Product name | PicCraft: Image Editor & Tools (short: PicCraft) |
| Flutter package name | `piccraft` |
| Application ID / iOS bundle ID | `com.craftlineinteractive.piccraft` |
| Purpose | Open a photo, edit it with a tool dock, export it in a chosen format, keep a local history, and sell a PRO subscription |
| Target platform | Android-first (assumed: the Premium screen uses Google Play Billing and copy names Google Play). iOS is built but its billing is undecided - see Section 9 |
| Design source | 8 Google Stitch screens exported as Tailwind HTML into `pic craft mockup/`, each in light and dark mode |
| Strategy | UI first: build every screen with static mock data (B-series), then add logic (C-series). No logic inside widgets during the UI phase |
| Current state | UI series complete (B1 to B4): theme, router, shared widgets, fonts and mock photos are in place; Home, History, Settings, Premium and the Universal Editor are built; the export flow (Export Image, Image Processing, Export Complete) runs on in-memory state with a simulated progress timer and adds one History entry per export. Cross-screen QA is B4 |

### How to read this document

1. Section 3 lists the mockup files. Open the light file of a screen before you build it; the dark file only adds `class="dark"`.
2. Section 4 holds every design token. Never write a raw color, size, radius or duration in a widget - use a token from this section.
3. Section 5 is the per-screen specification. It is the checklist a screen prompt is judged against.
4. Sections 10 to 15 hold the folder layout, prompt template, code rules, commit rules and the device check. Copy them into every later prompt.

### Name note: the mockups say "Image Toolkit"

The app is **PicCraft**. Everywhere in this document the product is PicCraft, and the save folder is `Pictures/PicCraft`. The mockup files still say "Image Toolkit" in these places. Keep the layout, change the text:

| Screen | File | Text in mockup | Use instead |
| --- | --- | --- | --- |
| Home | `home/home_light_mode/code.html` | `Image Toolkit` (top bar title) | `PicCraft` |
| Home | same | `aria-label="Image Toolkit Pro"` | `aria-label="PicCraft PRO"` |
| Universal Editor, Image Processing | header | `Image Toolkit` | `PicCraft` |
| Settings | premium card heading | `Image Toolkit PRO` | `PicCraft PRO` |
| Settings | Processing rows | `Pictures/Image Toolkit` | `Pictures/PicCraft` |
| Settings | footer branding | `Image Toolkit` | `PicCraft` |
| Export Complete | file info | `Pictures/Image Toolkit` | `Pictures/PicCraft` |
| Premium | top bar title | `Image Toolkit PRO` | `PicCraft PRO` |
| All 16 files | `<title>` | `Image Toolkit — <Screen> (Light/Dark Mode)` | Not used in the app |

---

## 2. Project Baseline

Measured on this machine on 12 Dec 2026.

| Item | Value | Source |
| --- | --- | --- |
| Flutter | 3.50.1, channel stable, framework `ae9b586f34` | `flutter --version` |
| Dart | 3.14.0 | `flutter --version` |
| DevTools | 2.61.0 | `flutter --version` |
| Host | Windows 10 Pro 22H2 (19045.6466), locale en-IN | `flutter doctor -v` |
| Android SDK | 36.0.0, platform android-37.0, build-tools 36.0.0, all licenses accepted | `flutter doctor -v` |
| JDK | OpenJDK 25.0.4.1 (Android Studio JBR) | `flutter doctor -v` |
| Package name | `piccraft` | `pubspec.yaml` |
| Description | `PicCraft: Image Editor & Tools` | `pubspec.yaml` |
| SDK constraint | `^3.14.0` | `pubspec.yaml` |
| App version | `0.1.0+1` | `pubspec.yaml` |
| Direct dependency | `flutter` (SDK), `material_ui: ^1.1.0` | `pubspec.yaml` |
| Dev dependencies | `flutter_test` (SDK), `flutter_lints: ^6.0.0` | `pubspec.yaml` |
| Namespace | `com.craftlineinteractive.piccraft` | `android/app/build.gradle.kts` |
| applicationId | `com.craftlineinteractive.piccraft` | `android/app/build.gradle.kts` |
| minSdk | 24 | built APK badging |
| targetSdk | 36 | built APK badging |
| compileSdk | 36 (Flutter default, `flutter.compileSdkVersion`) | built APK badging |
| Android label | `PicCraft`, from `@string/app_name` | `android/app/src/main/AndroidManifest.xml`, `res/values/strings.xml` |
| MainActivity | `android/app/src/main/kotlin/com/craftlineinteractive/piccraft/MainActivity.kt` | file tree |
| iOS | `ios/` exists, bundle ID `com.craftlineinteractive.piccraft`, display name `PicCraft: Image Editor & Tools`, not buildable on this Windows host | `ios/Runner.xcodeproj/project.pbxproj`, `ios/Runner/Info.plist` |
| `lib/main.dart` | One `MainApp` widget, `MaterialApp` showing centered "Hello World!"; imports `package:material_ui/material_ui.dart` | `lib/main.dart` |
| `analysis_options.yaml` | includes `package:flutter_lints/flutter.yaml`, excludes `build/**`, `android/**`, `ios/**` | read |
| `test/` | Does not exist (created with `--empty`) | file system |
| `assets/` | Exists, empty | file system |
| `.gitignore` | Flutter default, present | file tree |
| Git branch | `main`, working tree clean, 1 commit `9cf7896 initial commit`, remote `github.com/craftlineinteractive/pic-craft` | `git status`, `git log` |
| Emulator | `Pixel_6_Pro`, Google, Android 17 (API 37), device id `emulator-5554`, boots | `flutter emulators`, `flutter devices` |
| Other devices | Windows desktop, Chrome, Edge | `flutter devices` |
| Baseline check | `flutter analyze` clean; `flutter build apk --debug` succeeds; `flutter run -d emulator-5554` launches the default screen without errors | commands run in A1 |

Baseline risks to settle in A2:

- `material_ui` is a direct dependency and `main.dart` imports it instead of `package:flutter/material.dart`. It is a hosted pub.dev package (`^1.1.0`). Confirm it is intended and that it exports the Material widgets the UI needs, or switch back to `flutter/material.dart`. Every later UI prompt depends on this.
- `test/` is absent, so no widget test can run until A2 creates it.

---

## 3. Mockup Inventory

16 files: 8 screens x 2 modes. All are `code.html` inside `<screen>/<screen>_<mode>_mode/`.

Light and dark are **one implementation with two themes**, not 16 screens. `diff` of each pair shows exactly two changed lines: the `class="dark"` attribute on `<html>` and the `<title>`. Build each screen once and read colors from the theme.

| # | Screen | File (under `pic craft mockup/`) | Mode | Proposed route | Bottom nav |
| --- | --- | --- | --- | --- | --- |
| 1 | Home | `home/home_light_mode/code.html` | Light | `/home` | Y |
| 2 | Home | `home/home_dark_mode/code.html` | Dark | `/home` | Y |
| 3 | Universal Editor | `universal_editor/universal_editor_light_mode/code.html` | Light | `/editor` | N |
| 4 | Universal Editor | `universal_editor/universal_editor_dark_mode/code.html` | Dark | `/editor` | N |
| 5 | Export Image | `export_image/export_image_light_mode/code.html` | Light | `/export` | N |
| 6 | Export Image | `export_image/export_image_dark_mode/code.html` | Dark | `/export` | N |
| 7 | Image Processing | `image_processing/image_processing_light_mode/code.html` | Light | `/export/processing` | N |
| 8 | Image Processing | `image_processing/image_processing_dark_mode/code.html` | Dark | `/export/processing` | N |
| 9 | Export Complete | `export_complete/export_complete_light_mode/code.html` | Light | `/export/complete` | N |
| 10 | Export Complete | `export_complete/export_complete_dark_mode/code.html` | Dark | `/export/complete` | N |
| 11 | History | `history/history_light_mode/code.html` | Light | `/history` | Y |
| 12 | History | `history/history_dark_mode/code.html` | Dark | `/history` | Y |
| 13 | Settings | `settings/settings_light_mode/code.html` | Light | `/settings` | Y |
| 14 | Settings | `settings/settings_dark_mode/code.html` | Dark | `/settings` | Y |
| 15 | Premium | `premium/premium_light_mode/code.html` | Light | `/premium` | N |
| 16 | Premium | `premium/premium_dark_mode/code.html` | Dark | `/premium` | N |

Shared facts of every file:

- Frame: `max-w-[430px]`, `min-h-[884px]`, centered (`mx-auto`), body background = background token.
- Stack: Tailwind Play CDN, Lucide icons from `unpkg.com/lucide@latest`, Google Fonts (Manrope 400/500/600/700/800, Fira Code 500), no build step, no component framework.
- Photos: remote `https://lh3.googleusercontent.com/...` URLs. They cannot be used at runtime. Local placeholders are required (see Section 10, `assets/images/mock/`).
- Interactivity is plain inline script, used to demo states only. Section 5 lists what each script does and what real logic must replace it.

---

## 4. Design System

Source: the `tailwind.config` block, byte-identical in all 16 files.

### 4.1 Color tokens

Light theme:

| Token | Hex |
| --- | --- |
| primary | `#111111` |
| on-primary | `#FFFFFF` |
| primary-container | `#EBEBEB` |
| on-primary-container | `#111111` |
| secondary | `#F4F4F5` |
| on-secondary | `#111111` |
| accent | `#B45309` |
| on-accent | `#FFFFFF` |
| background | `#FAFAFA` |
| on-background | `#111111` |
| surface | `#FFFFFF` |
| on-surface | `#111111` |
| surface-secondary | `#F4F4F5` |
| on-surface-secondary | `#52525B` |
| surface-elevated | `#FFFFFF` |
| on-surface-elevated | `#111111` |
| surface-selected | `#E4E4E7` |
| on-surface-selected | `#111111` |
| outline | `#E4E4E7` |
| outline-strong | `#D4D4D8` |
| text-secondary | `#52525B` |
| text-disabled | `#A1A1AA` |
| success | `#15803D` |
| on-success | `#FFFFFF` |
| warning | `#B45309` |
| on-warning | `#FFFFFF` |
| error | `#B91C1C` |
| on-error | `#FFFFFF` |

Dark theme:

| Token | Hex |
| --- | --- |
| primary | `#FFFFFF` |
| on-primary | `#111111` |
| primary-container | `#2E2E2E` |
| on-primary-container | `#FFFFFF` |
| secondary | `#242424` |
| on-secondary | `#FFFFFF` |
| accent | `#F59E0B` |
| on-accent | `#111111` |
| background | `#121212` |
| on-background | `#FFFFFF` |
| surface | `#1C1C1C` |
| on-surface | `#FFFFFF` |
| surface-secondary | `#1C1C1C` |
| on-surface-secondary | `#A1A1AA` |
| surface-elevated | `#242424` |
| on-surface-elevated | `#FFFFFF` |
| surface-selected | `#2E2E2E` |
| on-surface-selected | `#FFFFFF` |
| outline | `#2E2E2E` |
| outline-strong | `#3F3F46` |
| text-secondary | `#A1A1AA` |
| text-disabled | `#52525B` |
| success | `#4ADE80` |
| on-success | `#052E16` |
| warning | `#FBBF24` |
| on-warning | `#1C1917` |
| error | `#F87171` |
| on-error | `#450A0A` |

Note on dark values: in dark mode `surface` and `surface-secondary` are the same `#1C1C1C`. Altitude is shown by `surface-elevated` `#242424` and `surface-selected` `#2E2E2E`. Do not "fix" this; it is the design.

Semantic roles used by the app:

| Role | Light | Dark | Used for |
| --- | --- | --- | --- |
| primary / on-primary | `#111111` / `#FFFFFF` | `#FFFFFF` / `#111111` | Primary buttons, selected filter tab, progress fill, selected export format tab |
| primary-container / on-primary-container | `#EBEBEB` / `#111111` | `#2E2E2E` / `#FFFFFF` | Not used in any mockup; reserved for tonal chips (A3) |
| accent / on-accent | `#B45309` / `#FFFFFF` | `#F59E0B` / `#111111` | Slider value text, crown icon on Premium, "BEST VALUE" badge, focus ring |
| background / on-background | `#FAFAFA` / `#111111` | `#121212` / `#FFFFFF` | Page background, top bar background, screen titles |
| surface / on-surface | `#FFFFFF` / `#111111` | `#1C1C1C` / `#FFFFFF` | Bottom nav bar, bottom sheets, cards, media tiles, secondary buttons |
| surface-secondary / on-surface-secondary | `#F4F4F5` / `#52525B` | `#1C1C1C` / `#A1A1AA` | Select card, canvas background, secondary toolbar strip, inputs, benefits card |
| surface-elevated / on-surface-elevated | `#FFFFFF` / `#111111` | `#242424` / `#FFFFFF` | Unselected pill chips, unselected plan card, bottom sheet background (dark), inputs (dark) |
| surface-selected / on-surface-selected | `#E4E4E7` / `#111111` | `#2E2E2E` / `#FFFFFF` | Selected tool, selected sub-tool chip, active nav icon pill, selected plan card (light), slider track |
| outline | `#E4E4E7` | `#2E2E2E` | Default 1px borders and dividers |
| outline-strong | `#D4D4D8` | `#3F3F46` | Stronger borders, sheet drag handle, secondary button border |
| text-secondary | `#52525B` | `#A1A1AA` | Subtitles, metadata, section headers, inactive nav labels |
| text-disabled | `#A1A1AA` | `#52525B` | Disabled undo/redo (mockup uses `opacity-35` on on-background instead) |
| success / on-success | `#15803D` / `#FFFFFF` | `#4ADE80` / `#052E16` | Success check icon on Export Complete |
| warning / on-warning | `#B45309` / `#FFFFFF` | `#FBBF24` / `#1C1917` | Not used in any mockup; reserved for future alerts |
| error / on-error | `#B91C1C` / `#FFFFFF` | `#F87171` / `#450A0A` | "Delete from History", "Clear History" labels |

### 4.2 Typography

Families: **Manrope** (display, headline, title, body, label, tabular) and **Fira Code** (mono). Weights bundled: Manrope 400, 500, 600, 700, 800; Fira Code 500.

`height` = lineHeight / fontSize. `letterSpacing` is in logical pixels.

| Token | Size | Line height | Letter spacing | Weight | Flutter `height` | `TextStyle` |
| --- | --- | --- | --- | --- | --- | --- |
| display-lg | 32 | 38 | -0.5 | 800 | 1.1875 | `fontSize: 32, height: 1.1875, letterSpacing: -0.5, fontWeight: w800` |
| headline-lg | 24 | 30 | -0.3 | 700 | 1.25 | `24 / 1.25 / -0.3 / w700` |
| headline-md | 20 | 26 | -0.2 | 700 | 1.3 | `20 / 1.3 / -0.2 / w700` |
| title-lg | 18 | 24 | -0.1 | 600 | 1.3333 | `18 / 1.3333 / -0.1 / w600` |
| title-md | 16 | 22 | 0 | 600 | 1.375 | `16 / 1.375 / 0 / w600` |
| body-lg | 15 | 22 | 0 | 400 | 1.4667 | `15 / 1.4667 / 0 / w400` |
| body-md | 14 | 20 | 0 | 400 | 1.4286 | `14 / 1.4286 / 0 / w400` |
| label-lg | 14 | 18 | 0 | 600 | 1.2857 | `14 / 1.2857 / 0 / w600` |
| label-md | 12 | 16 | 0.1 | 600 | 1.3333 | `12 / 1.3333 / 0.1 / w600` |
| label-sm | 12 | 16 | 0.2 | 500 | 1.3333 | `12 / 1.3333 / 0.2 / w500` |
| tabular-md | 13 | 18 | 0 | 600 | 1.3846 | `13 / 1.3846 / 0 / w600`, `fontFeatures: [FontFeature.tabularFigures()]` |
| tabular-sm | 12 | 16 | 0.1 | 500 | 1.3333 | `12 / 1.3333 / 0.1 / w500`, tabular figures |
| mono-sm | 12 | 16 | 0 | 500 | 1.3333 | `12 / 1.3333 / 0 / w500`, family Fira Code |

Usage in the mockups: display-lg, headline-lg, body-lg and mono-sm are defined but not used by any screen. Keep them in `AppTypography`; do not invent uses.

Every `Text` takes `textAlign`, `overflow: TextOverflow.ellipsis` and `maxLines: 1` where the mockup uses `truncate` (file names, titles).

### 4.3 Spacing

| Token | Value | Flutter name | Used for |
| --- | --- | --- | --- |
| page-margin | 16 | `AppSpacing.pageMargin` | Left/right screen padding |
| gutter-xs | 4 | `AppSpacing.xs` | Tight gaps, icon-to-text in chips |
| gutter-sm | 8 | `AppSpacing.sm` | Gaps between cards, toolbar padding |
| gutter-md | 16 | `AppSpacing.md` | Card padding, standard gaps |
| gutter-lg | 24 | `AppSpacing.lg` | Card padding on Home, screen horizontal padding on centered screens |
| gutter-xl | 32 | `AppSpacing.xl` | Block padding (Home select card vertical, Export Complete top) |
| section | 48 | `AppSpacing.section` | Reserved; not used by any screen yet |

Bare Tailwind values also appear and are part of the design: `gap-0.5` (2), `gap-1` (4), `gap-1.5` (6), `gap-2` (8), `py-1.5` (6), `px-3` (12), `h-9` (36), `h-10` (40), `h-11` (44), `h-12` (48), `h-14`/`min-h-14` (56), `w-16`/`min-w-16` (64). Add them as named constants only if a widget needs them twice.

`gutter-2xl` appears once (`history` empty state, `py-gutter-2xl`) but is **not defined** in the config, so Tailwind renders no padding. Treat it as `32` (the next step in the scale) and record the deviation in the B2 summary.

### 4.4 Radius

| Token | Value | Used for |
| --- | --- | --- |
| xs | 4 | Checkbox corners |
| DEFAULT | 8 | Images, small chips (`rounded`) |
| md | 12 | Buttons, inputs, cards, tool buttons, thumbnails, nav pill |
| lg | 16 | Large cards (select card, plan card, confirmation dialog) |
| xl | 20 | Bottom sheet top corners (`rounded-t-xl`) |
| full | 9999 | PRO pill, filter chips, sub-tool pills, badges, progress bar, icon circles |

### 4.5 Touch target, layout baseline, motion

| Item | Value |
| --- | --- |
| Minimum touch target | 48 x 48 (token `touch-target`) |
| Page margin | 16 left and right on every screen |
| Content max width | 430 logical pixels, centered on wider screens |
| Design height | 884 logical pixels (a guide, not a fixed height; every screen must scroll or flex) |
| Top bar height | min 56 (28 icon + 6 + 6 padding + 1px border; icon buttons 40 to 44) |
| Bottom nav height | ~76 (4 top padding + 48 item + 16 bottom padding), 3 equal items |
| Photo preview heights | Editor: flexible; Export Image 200; Export Complete 200; Processing 180 |
| Motion: state change | 100 ms, `ease-out` (Curves.easeOut) - hovers, color swaps |
| Motion: toolbar switch | 180 ms, `cubic-bezier(0.2, 0, 0, 1)` (Curves.easeOutCubic is the closest built-in; use `Cubic(0.2, 0, 0, 1)`) - panel and sub-toolbar swap |
| Motion: surface enter | 240 ms, `cubic-bezier(0.2, 0, 0, 1)` - sheets and dialogs |
| Motion: surface exit | 160 ms, `cubic-bezier(0.3, 0, 1, 1)` (`Cubic(0.3, 0, 1, 1)`) |
| Motion delay | 0 for all four |

### 4.6 Icons

Set: **Lucide**. In Flutter map each name to a `lucide_icons` (or equivalent) constant; if no package is added, hand-pick Material icons that match - record the substitution in the prompt summary.

59 icons across the 16 files (26 appear twice, i.e. once per mode; all names occur an even number of times):

| Group | Icons |
| --- | --- |
| Navigation | `arrow-left`, `chevron-right`, `home`, `history`, `settings`, `more-vertical`, `ellipsis`, `x`, `check` |
| Editor tools | `crop`, `maximize-2`, `sliders-horizontal`, `sparkles`, `droplet`, `type`, `stamp`, `layers`, `pencil`, `eraser` |
| Editor actions | `undo-2`, `redo-2`, `share`, `rotate-ccw`, `link-2`, `maximize`, `minimize-2`, `image-plus` |
| Files and media | `images`, `image`, `file-image`, `file-text`, `folder`, `folder-open`, `download`, `scroll-text`, `receipt`, `tag`, `info` |
| Home and nav extras | `camera`, `vibrate`, `smartphone`, `sun-moon`, `languages`, `lock`, `map-pin-off`, `shield-check`, `mail`, `star`, `help-circle`, `ban`, `infinity`, `search`, `trash-2`, `credit-card`, `check-circle-2`, `arrow-up-narrow-wide`, `arrow-down-wide-narrow`, `crown`, `share-2` |

Icon sizes in the mockups: 12 (`w-3 h-3`, Fit), 14 (`w-3.5`, PRO pill, trust badges, reset), 16 (`w-4`, trailing chevrons, sheet rows, sub-toolbar, quick actions, benefits), 20 (`w-5`, tool icons, nav icons, top bar actions, CTA icons), 24 (`w-6`, empty-state and success circles), 28 (`w-7`, select card circle).

The app logo on Home and Image Processing is **not** a Lucide icon: it is an inline SVG (rounded square 18x18 at radius 3, a 1.5 radius circle at (9,9), a polyline from (21,15) to (16.5,10.5) to (7,20)) inside a 32x32 tile with radius 12. Recreate it as a small `PicCraftLogo` widget (Section 7).

### 4.7 Layout baseline

```
Center(maxWidth: 430)                       // on tablets and desktop
  Scaffold
    body: Column
      TopBar (min 56)
      Expanded(content)
      BottomNav (only on /home, /history, /settings, and drawn by the shell)
```

The mockups use `min-h-[884px]` only so a browser shows a phone-shaped frame. In Flutter the frame is the device; never set a fixed height. Every scrolling screen keeps `pageMargin` horizontally and lets content flex.

### 4.8 Flutter mapping rules

| Need | Flutter mechanism |
| --- | --- |
| Core roles | `ColorScheme` in `app_theme.dart`: `primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`, `secondary`, `onSecondary`, `tertiary` (= accent), `onTertiary`, `surface`, `onSurface`, `outline`, `error`, `onError` |
| Remaining tokens | `ThemeExtension<AppColorTokens>` with `surfaceSecondary`, `onSurfaceSecondary`, `surfaceElevated`, `onSurfaceElevated`, `surfaceSelected`, `onSurfaceSelected`, `outlineStrong`, `textSecondary`, `textDisabled`, `success`, `onSuccess`, `warning`, `onWarning` |
| Text styles | `ThemeData.textTheme` built from `AppTypography`, plus `ThemeExtension` or `TextTheme` slots for `labelSm`, `tabularMd`, `tabularSm`, `monoSm` |
| Spacing, radius, motion | Plain `abstract final class` constants (`AppSpacing`, `AppRadius`, `AppMotion`); no context lookups needed |
| Mode | `ThemeMode.light`, `ThemeMode.dark`, `ThemeMode.system`; the Settings sheet writes to the settings controller (C-series) |
| Fonts | Bundled in `assets/fonts/`, declared in `pubspec.yaml`; **no runtime Google Fonts download** (the mockups load them from the network, the app must not) |
| Never | Raw `Color(0x...)`, raw font sizes, raw `EdgeInsets` numbers, raw radius, raw `Duration` inside a widget |

Note: `color-scheme` mapping is not 1:1. Light `surfaceElevated` equals `surface` (`#FFFFFF`); dark `surfaceSecondary` equals `surface` (`#1C1C1C`). Keep the token names from the mockups so a spec line can be traced to a widget.

---

## 5. Screen Specifications

Common to all screens:

- Root: background token, `SafeArea` top only (bottom for the nav shell), content max width 430, centered.
- Top bar: background token, 1px bottom border in `outline` (except Image Processing, which has no border, and Export Complete, which has no top bar).
- Type and spacing come from Section 4 only.
- Total sample height 884; the layout must not overflow at 360x640, 412x915 or 430x932.

### 5.1 Home

File: `home/home_light_mode/code.html`. Route `/home`. Bottom nav: yes, Home active.

Status: **Implemented** in B1.1. See 5.9 for deviations.

Purpose: start point - pick an image, see recent edits, jump to camera or files.

Regions (top to bottom):

1. Top bar, min height 56, padding 16 horizontal, 6 vertical, bottom border.
   - Logo tile 32x32, radius 12, `surfaceSecondary` background, `outline` border, custom logo glyph 16.
   - Title `PicCraft` (mockup: "Image Toolkit"), `title-lg`, `onBackground`, tight tracking, truncated.
   - Right: PRO pill, height 28, padding 10 horizontal, `radius full`, `surfaceSecondary` background, `outline-strong` border, crown icon 14 + `PRO` in `label-sm`.
2. Main, padding 16 horizontal, 16 top, 24 bottom, children spread evenly with 16 gaps.
   - Select card: radius 16, `surfaceSecondary`, 1px `outline`, padding 24 horizontal / 32 vertical, centered, 16 gaps.
     - Circle 56x56, `surface` background, `outline` border, `image-plus` icon 28.
     - `Select an Image` (`title-lg`, `onSurface`), `Open any photo to edit, resize, or export` (`body-md`, `textSecondary`), 4 gap.
     - Buttons stack, 4 gap, 4 top padding:
       - Primary `Choose Image`: full width, height 44, radius 12, `primary`/`onPrimary`, `images` icon 20 + `label-lg`.
       - Secondary `Browse Files`: full width, height 40, radius 12, `surface` background, `outline` border, `folder-open` icon 16 + `label-md`.
   - Recent Images: header row with `Recent Images` (`title-md`) and `View All` (`label-sm`, `textSecondary`), 8 gap.
     - Grid 4 columns, 4 gap. Each tile is a link: square image (aspect 1:1, radius 12, `surfaceSecondary` background, `outline` border, cover fit), name (`label-sm`, truncated), meta (`tabular-sm`, `textSecondary`, truncated).
     - Empty state block (hidden by default): radius 12, `surfaceSecondary`, `outline` border, padding 16/24, centered, 4 gap: `No recent images` (`label-md`) and `Your edited images will appear here.` (`label-sm`, `textSecondary`).
   - Quick actions: 2 equal columns, 8 gap. `Camera` and `Browse`, each height 48, radius 12, `surface` background, `outline` border, icon 16 + `label-md`.
3. Bottom nav, fixed: `surface` background, top border `outline`, padding 8 horizontal, 4 top, 16 bottom. Three equal items, 4 gap. Each item min height 48, icon pill 48x28 radius full, icon 20, label `label-sm`.
   - Active: icon pill `surfaceSelected`, label and icon `onSurface`.
   - Inactive: no pill, `textSecondary`.

States:

| State | Behaviour |
| --- | --- |
| Recent populated | 4 tiles, as in the mockup |
| Recent empty | Show the empty block; hide the grid |
| PRO / free | Identical in the mockup. A real Pro state changes nothing visible yet (open decision) |
| Disabled | None |

Dialogs and sheets: none.

Sample strings: `Select an Image`, `Open any photo to edit, resize, or export`, `Choose Image`, `Browse Files`, `Recent Images`, `View All`, `No recent images`, `Your edited images will appear here.`, `Camera`, `Browse`, `PRO`. Tiles: `mountain.jpg` / `JPG · Edited`, `alpine.jpg` / `WebP · Export`, `concrete.png` / `PNG · Crop`, `ceramic.jpg` / `JPG · Resize`.

Interactions in the mockup: only `href="#..."` anchors.

Real logic needed later (C-series): open the system picker, open the camera, read history for the 4 most recent items, route to the editor with the chosen image, decide what the PRO pill does (open Premium).

### 5.2 Universal Editor

File: `universal_editor/universal_editor_light_mode/code.html`. Route `/editor`. Bottom nav: no.

Status: **Implemented** in B2 (UI + live preview). See 5.10 for deviations.

Purpose: the working surface - show the photo, pick a tool, set its value, undo or redo, export.

Regions (top to bottom):

1. Top bar, min height 56, padding 8 horizontal, 6 vertical, bottom border.
   - Back button 40x40, radius 12, `arrow-left` 20. Hover `surfaceSecondary`.
   - Title `Edit Image`, `title-lg`.
   - Right cluster, 4 gap: undo 36x36 (`undo-2` 16), redo 36x36 (`redo-2` 16), both disabled at start (`opacity 0.35`, no pointer); Export button height 36, padding 16 horizontal, radius 12, `primary`/`onPrimary`, `share` icon 16 + `Export` in `label-md`, 8 left margin.
2. Canvas, fills the space above the dock, `surfaceSecondary` background (dark: `surface`), padding 16 horizontal / 8 vertical, centered, clipped.
   - Photo, `contain` fit, radius 8.
   - Overlay row anchored 8 from the bottom, 12 from each side: dimension chip (`tabular-sm`, padding 2/8, radius 8, `surface` background, `outline` border, `textSecondary`) and a `Fit` button (same chrome, `maximize` icon 12 + `Fit`, `onSurface`).
3. Editing dock, bottom, top border `outline`, `background`, three stacked layers.
   - 3a Contextual panel: padding 16 horizontal / 4 vertical, bottom border, `surface` background.
     - Slider variant: label row (`Brightness` `label-sm`; value `0` `tabular-sm` in accent; reset `rotate-ccw` 14 in `textSecondary`), then a track 6 high, radius full, `surfaceSelected` background, accent thumb.
     - Resize variant: `W` label (`label-sm`, `textSecondary`) + number field (height 32, padding 8, radius 4, `outline-strong` border, `surfaceSecondary` background, `tabular-sm`) with value 4000; lock button 32x32, radius 4, `outline-strong` border, `surfaceSelected` background, `link-2` 14, pressed (`aria-pressed="true"`); `H` field with 3000. All in one row with 4 gaps, lock in the middle.
     - Panel hidden entirely when the active tool has no panel.
   - 3b Secondary toolbar: padding 8 horizontal / 6 vertical, bottom border, `surfaceSecondary` background, horizontal scroll without a scrollbar, 6 gap. Pills: height 32, padding 12 horizontal, radius full, `label-sm`. Selected: `surfaceSelected` background, `outline-strong` border, `onSurface`. Unselected: `surface`/`surfaceElevated` background, `outline` border, `textSecondary`.
   - 3c Primary toolbar: padding 4 horizontal / 6 vertical, `background`, horizontal scroll, 4 gap. Ten tool buttons, each min width 64, padding 8/6, radius 12, icon 20 above label `label-sm`, 4 gap. Selected: `surfaceSelected` background, `onSurface`. Unselected: `textSecondary`, no background.

Tool configuration (from the mockup script; this table is the contract for B5 and B6):

| Tool | Icon | Panel mode | Sub-tools |
| --- | --- | --- | --- |
| Crop | `crop` | none | Free, 1:1, 4:3, 3:4, 16:9, 9:16, Rotate, Flip |
| Resize | `maximize-2` | resize | Custom, Percentage, Presets, Aspect Lock |
| Adjust | `sliders-horizontal` | slider | Brightness, Contrast, Saturation, Exposure, Temperature, Tint, Sharpness |
| Filters | `sparkles` | none | Natural, Warm, Cool, Vintage, B&W, Sepia, Cinematic |
| Blur | `droplet` | slider | Normal, Background, Radial, Selective |
| Text | `type` | slider | Add Text, Font, Size, Color, Align, Opacity |
| Watermark | `stamp` | slider | Text, Logo, Position, Opacity, Size |
| Background | `layers` | none | Remove, Replace, Color, Blur, Eraser, Restore |
| Draw | `pencil` | slider | Pen, Highlighter, Eraser, Color, Size, Opacity |
| More | `ellipsis` | none | Border, Frame, Pixelate, Mosaic |

Slider ranges: -100 to 100 for every sub-tool of adjust, blur, text, watermark and draw, **except** Sharpness, which is 0 to 100 (the mockup ships these ranges as `data-min` / `data-max` on each pill).

Default state: Crop selected in the mockup? No - `Adjust` has `aria-pressed="true"`, the Adjust pills are rendered, and the slider shows `Brightness` at `0`. Undo and redo are disabled.

States:

| State | Behaviour |
| --- | --- |
| Default | Adjust active, slider panel open with Brightness 0, undo/redo disabled |
| Tool selected | That primary button gets `surfaceSelected`; the secondary strip re-renders with the first item selected; the panel switches per the panel-mode column |
| Panel hidden | Crop, Filters, Background, More: no panel; dock is two rows |
| Slider changed | Value text updates, undo becomes enabled |
| Resize | Panel replaces the slider; W/H are live numbers; lock toggles pressed style |
| Undo / redo | Disabled style at start; mockup enables undo only |
| Export | Button always enabled in the mockup |

Dialogs and sheets: none. No unsaved-changes prompt exists (gap - see Section 9).

Sample strings: `Edit Image`, `Export`, `4000 × 3000 · JPG`, `Fit`, `Brightness`, `0`, `W`, `H`, `4000`, `3000`, `Crop`, `Resize`, `Adjust`, `Filters`, `Blur`, `Text`, `Watermark`, `Background`, `Draw`, `More`.

What the script only simulates (must be replaced by real state in C-series):

- Only Brightness, Contrast, Saturation, Blur (Normal/Background), Rotate and Flip change the canvas. Exposure, Temperature, Tint, Sharpness, every filter preset, text, watermark, background and "More" do nothing.
- Filter is applied as a CSS `filter` string; there is no pipeline, no resolution change, no re-encode.
- The slider value is **not stored per sub-tool**: switching tools resets it to 0, and the canvas keeps the old CSS value.
- Undo only flips the disabled flag; redo is never wired. No history stack exists.
- `Fit` resets rotation and flip only. No zoom or pan.
- Crop, text, watermark and draw have no overlay or canvas gesture layer.

Real logic needed: an edit state object with one value per adjustment, an undo/redo stack, a render pipeline, overlays for crop/text/draw, and file output.

### 5.3 Export Image

File: `export_image/export_image_light_mode/code.html`. Route `/export`. Bottom nav: no.

Status: **Implemented** in B3.2 and wired to the export flow in B3.1. See 5.11 for deviations.

Purpose: choose format and file name, then start the export.

Regions:

1. Top bar (sticky), min height 56, padding 8 horizontal / 6 vertical, bottom border: back button 40x40 (`arrow-left` 20) and title `Export Image` (`title-lg`). Nothing on the right.
2. Preview block: padding 16, 16 vertical gap, `surfaceSecondary` background, bottom border. Photo height 200, `contain`, radius 8. Info line `JPG · 4000 × 3000 px · 4.8 MB` (`tabular-sm`, `textSecondary`).
3. Controls, padding 16 horizontal, 24 top, 24 gaps.
   - File Format: heading `File Format` (`label-md`), then 4 equal tabs with 6 gap. Tab height 40, radius 12, `label-sm`. Selected: `primary`/`onPrimary`. Unselected: `surfaceSecondary`/`surface` background, `outline` border, `onSurface`.
   - File Name: heading `File Name` (`label-md`), then a row with 6 gap: input (height 44, padding 8, radius 12, `outline-strong` border, `surfaceSecondary` background, `body-md`, value `mountain_landscape`) and an extension chip (height 44, padding 12, radius 12, `outline` border, `surfaceSecondary` background, `tabular-sm`, value `.jpg`).
4. Footer, padding 16 horizontal / 24 top, 32 bottom margin on the screen: primary button full width, height 48, radius 12, `primary`, `download` icon 20 + `Export Image` (`label-lg`).

States:

| State | Behaviour |
| --- | --- |
| Format selected | The tab becomes `primary`; the extension chip follows (`JPG` → `.jpg`, `PNG` → `.png`, `WebP` → `.webp`, `HEIC` → `.heic`) |
| Empty file name | No disabled style exists; real logic should disable the CTA (open decision) |
| Loading / error | Not designed (gap) |
| Disabled | None in the mockup |

Sample strings: `Export Image`, `JPG · 4000 × 3000 px · 4.8 MB`, `File Format`, `JPG`, `PNG`, `WebP`, `HEIC`, `File Name`, `mountain_landscape`, `.jpg`.

Simulated: tab switch plus extension text only. Real logic: build the output bytes, validate the name, handle overwrite, then navigate to processing.

### 5.4 Image Processing

File: `image_processing/image_processing_light_mode/code.html`. Route `/export/processing`. Bottom nav: no.

Status: **Implemented** in B3.3 with a simulated progress source. See 5.11 for deviations.

Purpose: blocking progress screen while the export runs.

Regions:

1. Header, min height 56, padding 16 horizontal / 6 vertical, **no border, no back button**: logo tile 32x32 (radius 12, `surfaceSecondary`, `outline`) and title `PicCraft` (`title-lg`).
2. Main, centered, padding 24 horizontal, 32 gaps:
   - Preview: photo height 180, `contain`, radius 12; below it (4 gap, centered) file name `mountain_landscape.jpg` (`label-md`) and `JPG · 4000 × 3000 px` (`tabular-sm`, `textSecondary`).
   - Status block, max width 320, centered, 16 gaps:
     - `Processing your image` (`title-lg`, balanced); `Please wait while we prepare your image.` (`body-md`, `textSecondary`), 4 gap.
     - Row: stage `Encoding output...` (`label-sm`, `textSecondary`) on the left, `65%` (`headline-md`, tabular) on the right, baseline aligned.
     - Progress track: height 8, radius full, `surfaceSelected` background; fill `primary`, width = percent, animated 180 ms with the toolbar-switch curve.
     - Caption `Exporting · JPG` (`label-sm`, `textSecondary`), centered.
3. Footer, padding 16 horizontal, 16 top, 32 bottom, centered: `Cancel Processing` button, height 44, padding 24 horizontal, radius 12, transparent, `outline-strong` border, `textSecondary` text (`label-md`); hover `surfaceSecondary` + `onBackground`.

States: stage text, percentage and bar width are the three changing values. No error, no success and no cancelled state is designed.

Sample strings: `Processing your image`, `Please wait while we prepare your image.`, `Encoding output...`, `65%`, `Exporting · JPG`, `Cancel Processing`, `mountain_landscape.jpg`, `JPG · 4000 × 3000 px`.

Simulated: nothing; the page is static. Real logic: drive progress from the encoder, allow cancel, and route to Export Complete or back (see Section 6 - the cancel destination is assumed).

### 5.5 Export Complete

File: `export_complete/export_complete_light_mode/code.html`. Route `/export/complete`. Bottom nav: no.

Status: **Implemented** in B3.4, including the in-memory History entry. See 5.11 for deviations.

Purpose: confirm the export, offer share, re-edit or finish.

Regions (screen padding 16 horizontal, 32 top, 24 bottom; no top bar):

1. Header, centered, 8 gaps, 16 top padding: circle 48x48, radius full, `surfaceSecondary` background, `outline` border, `check` icon 24 in `success` at stroke 2.25; then `Image Exported Successfully` (`headline-md`, balanced) and `Your image is ready.` (`body-md`, `textSecondary`), 4 gap.
2. Main, centered, 16 gaps, 16 vertical padding: photo height 200, `contain`, radius 12; file name `mountain_landscape.png` (`title-md`); `PNG · 4000 × 3000 px · 1.8 MB` (`tabular-sm`, `textSecondary`); path `Pictures/PicCraft` (`label-sm`, `textSecondary`; mockup: `Pictures/Image Toolkit`).
3. Footer, full width, 8 gaps, centered:
   - Primary `Share Image`: height 48, radius 12, `primary`, `share-2` icon 20 + `label-lg`.
   - Secondary `Edit Again`: height 48, radius 12, `surfaceSecondary` background, `outline-strong` border, `pencil` icon 20 + `label-lg`.
   - Text `Done`: height 40, padding 24 horizontal, radius 12, transparent, `textSecondary` `label-lg`.

States: success only. No failure, no "share in progress", no Pro upsell.

Sample strings: `Image Exported Successfully`, `Your image is ready.`, `mountain_landscape.png`, `PNG · 4000 × 3000 px · 1.8 MB`, `Pictures/PicCraft`, `Share Image`, `Edit Again`, `Done`.

Simulated: nothing. Real logic: share sheet, reopen editor with the source image, clear the editor stack, and refresh history.

### 5.6 History

File: `history/history_light_mode/code.html`. Route `/history`. Bottom nav: yes, History active.

Status: **Implemented** in B1.2. See 5.9 for deviations.

Purpose: browse, search, filter, sort and act on past edits and exports.

Regions:

1. Top bar (sticky), min height 56, padding 16 horizontal / 6 vertical, bottom border: title `History` (`title-lg`); right cluster 2 gap: search button 44x44, more button 44x44, both radius 12, icons 20 (`search`, `more-vertical`).
2. Search and filter block, padding 16 horizontal / 8 vertical, bottom border, 8 gaps:
   - Search field: height 40, padding-left 36, padding-right 36, radius 12, `outline` border, `surfaceSecondary` background, `body-md`, placeholder `Search images...` in `textSecondary`; `search` icon 16 at left 12; clear button 28x28 with `x` 16 at right 8 (hidden until text exists).
   - Filter tabs, horizontal scroll, 6 gap: `All`, `Edited`, `Exported`, `Favorites`, height 32, padding 12, radius full, `label-sm`. Selected `All`: `primary`/`onPrimary`. Unselected: `surfaceSecondary`/`surface` background, `outline` border, `textSecondary`.
3. List: bottom padding 24 for the nav.
   - Group header: padding 16 horizontal, 16 top, 4 bottom, `label-sm`, `textSecondary` (`Today`, `Yesterday`, `Earlier`).
   - Row: padding 16 horizontal / 8 vertical, 8 gaps, 1px divider `outline` between rows; hover `surfaceSecondary`.
     - Thumbnail 48x48, radius 12, cover, `outline` border.
     - Text column (4 gap): name (`title-md`, truncated), action + time (`label-sm`, `textSecondary`, truncated), format + size (`tabular-sm`, `textSecondary`).
     - Overflow button 40x40, `more-vertical` 16, `textSecondary`.
   - Empty state (hidden by default): padding 16 horizontal / 32 vertical (see the `gutter-2xl` note in 4.3), centered, 8 gap: circle 48x48 (`surfaceSecondary`, `outline`, `history` 24 in `textSecondary`), `No history yet` (`title-md`), `Your edited and exported images will appear here.` (`body-md`, `textSecondary`, max width 320).
4. Bottom nav: same as Home, History active.

Sample rows (these become the mock data for B2):

| Group | Name | Action and time | Format and size | Categories |
| --- | --- | --- | --- | --- |
| Today | `mountain_landscape.jpg` | `Compressed · Today, 4:30 PM` | `JPG · 1.2 MB` | exported |
| Today | `city_photo.png` | `Resized · Today, 2:15 PM` | `PNG · 850 KB` | edited |
| Yesterday | `portrait_image.webp` | `Converted · Yesterday` | `WebP · 420 KB` | exported, favorites |
| Earlier | `alpine_mist_raw.jpg` | `Edited · Dec 9` | `JPG · 2.4 MB` | edited, favorites |

Dialogs and sheets:

| Surface | Content | Layout |
| --- | --- | --- |
| Item sheet | File name as title + 5 rows: `Open in Editor` (`sliders-horizontal`), `Share` (`share-2`), `Save to Gallery` (`download`), `View Image Details` (`info`), `Delete from History` (`trash-2`, `error` colour) | Bottom sheet, full width (max 430), top radius 20, padding 24, drag handle 40x2 radius full in `outline-strong` with 16 bottom margin; header row title `title-md` + close 36x36 with `x` 20; rows height 44, icon 16 + `label-md`, 8 gap, dividers `outline` |
| Header sheet | Title `History Options` + `Sort by Newest` (`arrow-down-wide-narrow`), `Sort by Oldest` (`arrow-up-narrow-wide`), `Clear History` (`trash-2`, `error`) | Same sheet shell |
| Clear dialog | `Clear History?`, `This removes all entries from History. Exported files on your device will not be deleted.`, `Cancel` and `Clear` | Centered dialog, width = screen - 32, max 360, radius 16, padding 24, `outline` border; body `body-md` in `textSecondary` with 16 bottom margin; buttons height 36, padding 16, radius 12, `label-md`; `Cancel` bordered, `Clear` primary |

States:

| State | Behaviour |
| --- | --- |
| Default | 4 rows in 3 groups, `All` selected |
| Search | Rows filter by text; the clear button appears; no match shows nothing (no "no results" state designed) |
| Filter | `All`, `Edited`, `Exported`, `Favorites` filter by category flag; filter and search can be active together in real logic (the mockup's script lets the last action win) |
| Empty | The list hides and the empty block shows |
| After Clear | The mockup shows the empty block immediately; there is no undo |
| Disabled | None |

Simulated: text filter over `textContent`, category flags in `data-category`, sheets opened with `showModal`, and clear = hide list. Nothing is persisted, sorting does nothing, and no row action runs.

Real logic needed: storage, real timestamps and grouping, search matching, sort, per-item actions, clear with confirmation, empty state.

### 5.7 Settings

File: `settings/settings_light_mode/code.html`. Route `/settings`. Bottom nav: yes, Settings active.

Status: **Implemented** in B1.3. See 5.9 for deviations.

Purpose: theme, processing defaults, preferences, purchases, legal, support, about.

Regions:

1. Top bar (sticky), min height 56, padding 16 horizontal / 6 vertical, bottom border: title `Settings` (`title-lg`). No actions.
2. Premium card, padding 16 horizontal / 16 top / 8 bottom: radius 16, `surfaceSecondary`, `outline` border, padding 16/8, row with 8 gap.
   - Icon tile 36x36, radius 12, `surface` background, `outline` border, `crown` 16, 2 top offset.
   - Column: `PicCraft PRO` (`title-md`, mockup: `Image Toolkit PRO`) and `Unlock all premium features and enjoy an ad-free experience.` (`label-sm`, `textSecondary`), 2 gap.
   - Button `Manage Premium`: height 32, padding 12, radius 12, `primary`, `label-sm`.
3. Sections, each with a header and a divided list (1px `outline` dividers, `outline` top and bottom borders on the group):
   - Header: padding 16 horizontal / 16 top / 4 bottom, `label-sm`, `textSecondary`.
   - Row: min height 56, padding 16 horizontal / 4 vertical, leading icon 20 in `onSurface`, 8 gap.
     - Title `body-md`; optional description `label-sm` in `textSecondary`; trailing value (`label-sm` or `tabular-sm`, `textSecondary`) plus `chevron-right` 16, or a checkbox 20 radius 4 with `accent` fill, or nothing.
4. Sections and rows:

| Section | Row | Type | Trailing value | Icon |
| --- | --- | --- | --- | --- |
| Appearance | Theme | nav | `System Default` | `sun-moon` |
| Appearance | Language | nav | `English` | `languages` |
| Processing | Default Image Quality | nav | `90%` | `image` |
| Processing | Default Export Format | nav | `Original` | `file-image` |
| Processing | Preserve Metadata | switch | on | `camera` |
| Processing | Remove GPS Information | switch | off | `map-pin-off` |
| Processing | Save Location | nav | `Pictures/PicCraft` | `folder` |
| Processing | Confirm Before Overwrite | switch | on | `shield-check` |
| Preferences | Haptic Feedback | switch | on | `vibrate` |
| Preferences | Keep Screen Awake | switch | on | `smartphone` |
| Premium & Purchases | Manage Subscription | nav | - | `credit-card` |
| Premium & Purchases | Restore Purchases | nav | - | `rotate-ccw` |
| Premium & Purchases | Purchase History | nav | - | `receipt` |
| Privacy | Privacy Policy | nav | - | `file-text` |
| Privacy | Data & Permissions | nav | - | `lock` |
| Privacy | Ad Privacy Choices | nav | - | `sliders-horizontal` |
| Support | Contact Support | nav | - | `mail` |
| Support | Rate App | nav | - | `star` |
| Support | Share App | nav | - | `share-2` |
| Support | Frequently Asked Questions | nav | - | `help-circle` |
| About | App Version | static | `1.0.0` | `tag` |
| About | Terms of Service | nav | - | `scroll-text` |

Row descriptions present in the mockup: Preserve Metadata `Keep image information when exporting.`, Remove GPS Information `Remove location information from exported images.`, Haptic Feedback `Enable vibration for interactions.`, Keep Screen Awake `Prevent screen timeout during processing.`

5. Footer, padding 16 horizontal / 24 vertical, centered, 2 gap: `PicCraft` (`label-md`, `textSecondary`) and `Version 1.0.0` (`label-sm`, `textSecondary`). Mockup repeats the name and the version, which also appear in About.
6. Bottom nav: same as Home, Settings active.

Dialogs and sheets:

| Surface | Content | Layout |
| --- | --- | --- |
| Theme sheet | Title `Theme`; rows `Light`, `Dark`, `System Default` | Bottom sheet shell: full width max 430, top radius 20, padding 24, handle 40x2 in `outline-strong` with 16 bottom margin; rows height 48, `label-md`, divider `outline`; `check` icon 16 on the selected row (in the mockup: `System Default`) |

States: three switches on, one off (`Remove GPS Information`); the theme sheet marks the current choice. No "changed but unsaved" state; every control applies at once in the mockup.

Sample strings: `Settings`, `PicCraft PRO`, `Unlock all premium features and enjoy an ad-free experience.`, `Manage Premium`, `Appearance`, `Theme`, `System Default`, `Language`, `English`, `Processing`, `Default Image Quality`, `90%`, `Default Export Format`, `Original`, `Preserve Metadata`, `Remove GPS Information`, `Save Location`, `Pictures/PicCraft`, `Confirm Before Overwrite`, `Preferences`, `Haptic Feedback`, `Keep Screen Awake`, `Premium & Purchases`, `Manage Subscription`, `Restore Purchases`, `Purchase History`, `Privacy`, `Privacy Policy`, `Data & Permissions`, `Ad Privacy Choices`, `Support`, `Contact Support`, `Rate App`, `Share App`, `Frequently Asked Questions`, `About`, `App Version`, `1.0.0`, `Terms of Service`, `PicCraft`, `Version 1.0.0`.

Simulated: the theme sheet writes text into the row only; the page does not change theme. No other row acts.

Real logic: theme mode, all settings persisted, pickers for Language, Quality, Format and Save Location, external links and store actions, billing entries.

### 5.8 Premium

File: `premium/premium_light_mode/code.html`. Route `/premium`. Bottom nav: no.

Status: **Implemented** in B1.4. See 5.9 for deviations.

Status: **Implemented** in B1.4; price states added in B4.2. See 5.12.

Purpose: sell the PRO subscription with Google Play Billing.

Regions (padding 16 horizontal, 16 top, 32 bottom, 24 gaps):

1. Top bar (sticky), min height 56, padding 8 horizontal / 6 vertical, bottom border: back 40x40 (`arrow-left` 20) and title `PicCraft PRO` (`title-lg`, mockup: `Image Toolkit PRO`); right `Restore Purchases` text button, height 36, padding 10, radius 12, `label-sm`, `textSecondary`.
2. Intro, centered, 4 gaps: circle 48x48, `surfaceSecondary` background, `outline-strong` border, `crown` 24 in accent; `Unlock Your Creative Potential` (`title-lg`); `Get more control, more tools and an uninterrupted editing experience.` (`body-md`, `textSecondary`, max width 320).
3. Benefits: heading `Everything You Need` (`label-md`); card radius 16, `surfaceSecondary`, `outline`, padding 16, 2-column grid with 8 gaps.

| Icon | Title | Subtitle |
| --- | --- | --- |
| `infinity` | Unlimited Image Processing | No feature restrictions. |
| `minimize-2` | Advanced Compression | Quality & size controls. |
| `layers` | Bulk Processing | Batch-edit efficiently. |
| `sliders-horizontal` | Advanced Editing Tools | Full pro adjustments. |
| `eraser` | Background Tools | Remove & refine edges. |
| `sparkles` | Premium Filters & Effects | Unlock every preset. |
| `ban` | No Advertisements | Uninterrupted workflow. |
| `share` | Advanced Export Controls | Custom presets & EXIF. |

   Each entry: icon 16, 8 gap, title `label-sm` in `onSurface`, subtitle `label-sm` in `textSecondary`.
4. Plans: heading `Choose Your Plan` (`label-md`); radio group, 8 gaps. Card radius 16, padding 16, row with 8 gap, left column (name `title-md` + period `label-sm` in `textSecondary`) and right column (top line `title-md` tabular, sub `label-sm`), both truncated.
   - Selected: `surfaceSelected` background (dark: `surfaceElevated`), 2px `onSurface` border.
   - Unselected: `surfaceSecondary`/`surface` background, 1px `outline`.
   - Order on screen: Yearly, Monthly, Weekly. Yearly is selected by default and carries the `BEST VALUE` pill (padding 8/2, radius full, accent background, `label-sm`). Weekly carries a `Flexible Plan` pill (`surface` background, `outline` border, `label-sm`).

| Plan | Period line | Right column | SKU (mockup) |
| --- | --- | --- | --- |
| Yearly (default) | `Every year · Monthly equivalent via Play Billing` | `Google Play` / `Largest savings` | `pro_yearly` |
| Monthly | `Every month · Standard pricing` | `Google Play` / `Regular rate` | `pro_monthly` |
| Weekly | `Every 7 days` | `Google Play` / `Local currency` | `pro_weekly` |

5. Purchase block, 8 gaps:
   - CTA full width, height 48, radius 12, `primary`, `label-lg`: `Continue with PRO · Yearly`.
   - Disclosure `label-sm`, `textSecondary`, centered: `Billed every year via Google Play. Subscription automatically renews unless cancelled. You can manage or cancel your subscription through Google Play.`
   - Trust row, 16 gaps, centered, `label-sm` in `textSecondary`: `shield-check` 14 + `Secure Google Play Billing`, `check-circle-2` 14 + `Cancel anytime`.
   - Links row: `Restore Purchases` and `Manage Subscription`, `label-sm`, underlined, `textSecondary`.
   - Legal row: `Terms of Service` · `Privacy Policy`, `label-sm`, `textSecondary`.

States:

| State | Behaviour |
| --- | --- |
| Plan selected | Card restyles, CTA text becomes `Continue with PRO · <Plan>`, disclosure swaps the period word (`every year` / `every month` / `every 7 days`) |
| Prices loading | Not designed (gap) |
| Price error | Not designed (gap) |
| Purchasing | Not designed (gap) |
| Already PRO | Not designed (gap) |

Sample strings: as listed above, plus `BEST VALUE`, `Flexible Plan`, `Continue with PRO · Yearly`, `Every year · Monthly equivalent via Play Billing`, `Every month · Standard pricing`, `Every 7 days`, `Google Play`, `Largest savings`, `Regular rate`, `Local currency`, `Secure Google Play Billing`, `Cancel anytime`.

Simulated: plan selection swaps classes and CTA copy only. Prices are placeholders; no billing code.

Real logic: Play Billing product query, localized price and monthly-equivalent strings, purchase, restore, manage subscription, error handling.

### 5.9 Implemented deviations and additions (B1)

Everything below is built and visible in the app. Each line says whether it is a deviation from the mockup or an addition to it.

| # | Screen | Item | Type | Reason |
| --- | --- | --- | --- | --- |
| 1 | Home | Recent tiles show the History mock names (`mountain_landscape.jpg`, `city_photo.png`, `portrait_image.webp`, `alpine_mist_raw.jpg`) instead of the Home mockup names (`mountain.jpg`, `alpine.jpg`, `concrete.png`, `ceramic.jpg`) | Deviation | One data source: the four newest History entries feed Home |
| 2 | Home | `View All` switches to the History tab instead of the `#history` anchor | Deviation | Real tab navigation |
| 3 | Home | Body uses `spaceEvenly` inside a scroll view instead of the fixed 884 px frame | Deviation | The device height is not fixed |
| 4 | Home | The mockup's 96 px bottom padding is removed | Deviation | The shell draws the bottom navigation bar |
| 5 | Home | Recent empty block is shown when History is empty, including after Clear History | Deviation | Same data source as row 1 |
| 6 | History | Empty state uses 32 px vertical padding | Deviation | `gutter-2xl` is undefined in the mockup config |
| 7 | History | Each group keeps a divider under its last row | Deviation | Minor; the mockup uses `divide-y` inside a group |
| 8 | History | "No matching images" state for a search or filter with no result | Addition | The mockup shows a blank list |
| 9 | History | Sort applies immediately and the active order shows a check mark | Addition | The mockup rows did nothing |
| 10 | History | Three extra mock rows (`forest_trail.jpg`, `city_rooftop.png`, `ceramic_detail.jpg`) | Addition | Needed to check scrolling and the bottom inset |
| 11 | Settings | ~~Switches render as 20 px checkbox squares~~ - replaced in B2.0 by real Material switches styled from tokens | Deviation | The prompt asked for `SwitchThemeData`; kept in B1 only to match the mockup's default form controls. See 5.10 row 19 |
| 12 | Settings | Save Location is informational: no chevron, not tappable | Deviation | Decision D7 |
| 13 | Settings | Quality, format and language sheets | Addition | No picker is designed; see Section 9 |
| 14 | Premium | Plan cards show `Google Play` and a caption instead of a price | Deviation | Prices come from Play Billing later |
| 15 | Premium | `Restore Purchases` appears in the top bar and in the links row, as designed | Match | Kept for fidelity; see Section 9 row 8 |
| 16 | All | Mock photos are generated placeholders | Deviation | The Stitch `lh3.googleusercontent.com` URLs require a Google sign-in and cannot be downloaded |
| 17 | All | ~~Editor route shows a placeholder screen~~ - replaced in B2 by the real editor | Addition | Temporary target for navigation in B1 only |
| 18 | All | App version is the constant `1.0.0` | Deviation | Real version lookup comes later |

### 5.10 Implemented deviations and additions (B2 - Universal Editor)

| # | Screen | Item | Type | Reason |
| --- | --- | --- | --- | --- |
| 1 | Editor | Live preview covers only Brightness, Contrast, Saturation, Blur > Normal, Rotate and Flip | Match | Same six effects as the mockup script (decision E1) |
| 2 | Editor | Blur > Background gets no preview | Deviation | Blurring the whole image is wrong for a background blur (E4) |
| 3 | Editor | Every slider keeps its value across tool switches and shows the stored value | Deviation | The mockup resets the display to 0 and leaves the old CSS filter in place |
| 4 | Editor | Undo and redo are real, with a 50-step snapshot stack | Deviation | The mockup only flips the undo flag and never wires redo (E2) |
| 5 | Editor | Fit resets zoom and pan only, not rotate or flip | Deviation | The mockup resets rotate and flip, which loses work (E3) |
| 6 | Editor | Rotate uses `RotatedBox`, so a rotated photo still fits the canvas | Improvement | The mockup's CSS rotate can overflow the frame |
| 7 | Editor | Pinch zoom and pan, 1x to 5x | Addition | Not designed; the mockup has no zoom |
| 8 | Editor | "Discard changes?" dialog when back is pressed after an edit | Addition | No unsaved-changes prompt exists in the mockup (E7) |
| 9 | Editor | Resize > Percentage writes width and height from the source size | Addition | The mockup lists the pill but does nothing |
| 10 | Editor | Resize fields are digits-only, commit on Done or focus loss, and keep the ratio while the lock is on | Addition | The mockup's number fields change nothing |
| 11 | Editor | Selection-only sub-tools show a one-time coming-soon message | Addition | The mockup's pills select and do nothing silently |
| 12 | Editor | The size chip hides when the keyboard leaves the canvas under 140 px | Addition | Keeps the photo visible at 360x640 with the keyboard open |
| 13 | Editor | Canvas background is `surfaceSecondary` in light and `surface` in dark | Match | Same as the mockup |
| 14 | Editor | Dock respects the system navigation bar through `SafeArea` | Addition | Edge-to-edge would clip the tool labels |
| 15 | Editor | Image metadata is a constant 4000 x 3000 with the format taken from the file name | Deviation | Decision E9; real metadata arrives with the picker |
| 16 | Editor | Export shows the coming-soon message | Addition | The export flow is B3 (E8) |
| 17 | Editor | Slider track 6 dp, active accent, inactive `surfaceSelected`, accent thumb | Interpretation | Closest token match to the native range input (E10) |
| 18 | Editor | The app is locked to portrait | Addition | Decision E6 |
| 19 | Settings | Switches are real Material switches, off track outlined with `textSecondary` | Deviation | Replaces the B1 checkbox look (E5) |
| 20 | Editor | The resize lock is 32 px visual inside a 48 px tap area; the slider reset is 48 x 32 | Addition | 48 dp tap-target rule |

### 5.11 Implemented deviations and additions (B3 - Export flow)

| # | Screen | Item | Type | Reason |
| --- | --- | --- | --- | --- |
| 1 | Export Image | The preview line uses the mode size estimator: JPG quality 90, decimal MB, so 4000 x 3000 reads `4.8 MB` | Match | The mockup value is reproduced by decision F7 |
| 2 | Export Image | Format tabs are JPG, PNG and WebP only; HEIC is hidden | Deviation | Decision F6/ D5; no Dart HEIC encoder exists |
| 3 | Export Image | The file name field validates on submit and shows `Enter a valid file name` inline | Addition | The mockup has no error state (F14) |
| 4 | Export Image | The name defaults to the source file name without its extension | Addition | Decision F8 |
| 5 | Export Image | The output size follows the editor rotation (width and height swap) | Match | Decision F15 |
| 6 | Image Processing | Progress is simulated: about 3500 ms, 50 ms tick, injectable source | Deviation | UI phase only; no encoder exists yet (F9) |
| 7 | Image Processing | Cancel and the system back button both stop the source and return to Export Image | Deviation | The mockup has no cancel destination (Section 9 row 10) |
| 8 | Image Processing | Leaving the screen stops the timer; no setState after dispose | Addition | Device and widget tests cover it |
| 9 | Export Complete | One History entry is added per completed job, even after rebuilds | Addition | Decision F11 |
| 10 | Export Complete | History labels: `Edited` when there are edits, `Converted` when only the format changed, `Exported` otherwise; category `exported` plus `edited` when both apply | Addition | Decision F11; `HistoryAction.exported` was added for this |
| 11 | Export Complete | Share shows the coming-soon message | Addition | No share plugin in the UI phase (F12) |
| 12 | Export Complete | Edit Again returns to the existing editor screen with its edits and undo stack intact | Deviation | The mockup only defines a button; popping back keeps the work (F10) |
| 13 | Export Complete | Done and the system back button reset the flow and open Home | Deviation | The mockup's Done target is assumed (F10) |
| 14 | Export Complete | The result preview is the edited photo with the same rotation, flip and colour filters as the editor | Improvement | The mockup shows a plain image |
| 15 | Export routes | Export screens are top-level siblings of `/editor` (`/export`, `/export/processing`, `/export/complete`) and redirect to Home when no draft is open | Deviation | Decision F4; the mockup paths suggested nesting under the editor |
| 16 | Export routes | The flow state lives in a keep-alive controller that holds the draft and job, so a direct URL still works | Addition | Decision F5 |
| 17 | All three screens | Nothing is written, saved, shared or persisted; the job exists in memory only | Match | Scope of the B3 prompt |

### 5.12 Implemented deviations and additions (B4 - UI series close-out)

Premium plan prices (decisions H1 and H2):

| # | Item | Type | Reason |
| --- | --- | --- | --- |
| 1 | Plan prices have three states: loading, loaded, error | Addition | The mockup has no price model; H1 |
| 2 | The price source is injectable; the default is a MOCK with a 600 ms delay in `features/premium/data/mock` | Addition | The real billing prompt replaces the source only |
| 3 | Loaded cards show the price and a caption (`per year`, `per month`, `per week`) instead of `Google Play` and its caption | Deviation | H2; the Google Play wording stays in the trust row and disclosure |
| 4 | Yearly subtitle becomes `Every year · about $2.50 / month` when a monthly equivalent exists | Deviation | H2 |
| 5 | Loading shows static skeleton bars and a disabled purchase button at 35 percent opacity | Addition | H1; no animation in the UI phase |
| 6 | Error shows `Unavailable` in each card and an inline banner with Retry above the button | Addition | H1 |
| 7 | The skeleton uses a stronger bar colour on the selected card | Addition | At the default colour the bars were invisible on `surfaceSelected` |

Other B4 changes:

| # | Item | Type | Reason |
| --- | --- | --- | --- |
| 8 | Launcher label and app title are `PicCraft`, from `@string/app_name` | Deviation | H4 |
| 9 | Size literals replaced by role-matched tokens; 12 one-offs remain: ink ripple radii (20, 24), border widths (1, 2), a 2 px text gap, the 64 px tool width | Match | Pixel-identical golden comparison, H5 |
| 10 | Settings PRO card stacks its button under the text at large font scales | Addition | At scale 2.0 the button squeezed the text to one character per line |
| 11 | Premium list respects the bottom system inset | Addition | The purchase button sat under the navigation bar |
| 12 | Tap-target and label checks use a documented allowlist for mockup-mandated heights (36, 40, 44) | Deviation | The mockup fixes those heights; listed as accepted exceptions |

Accessibility results (B4.3):

- Automated checks pass on Home, History, Settings, Premium (loading, loaded, error), the editor, Export Image and the discard dialog, in light and dark.
- WCAG contrast: every text pair reaches 4.5 to 1. Two accepted exceptions: `outlineStrong/surface` (1.48 light, 1.63 dark; decorative border) and `textDisabled/surface` (2.56 light, 2.20 dark; disabled text is exempt). Token values did not change.
- Font scale 2.0: no overflow errors. All screens stay usable except the Settings PRO card, fixed above. The editor dock stays usable, so no text clamp was added (H9 not applied).

---

## 6. Navigation & Flow

Three tabs inside one shell, plus five full-screen pushes. Every arrow marked **Assumed** is not designed in the mockups.

```mermaid
flowchart TD
  Home["/home (tab)"]
  History["/history (tab)"]
  Settings["/settings (tab)"]
  Premium["/premium"]
  Editor["/editor"]
  ExportImg["/export"]
  Processing["/export/processing"]
  Complete["/export/complete"]

  Home -->|tab| History
  History -->|tab| Settings
  Settings -->|tab| Home
  Home -->|PRO pill, Assumed| Premium
  Settings -->|Manage Premium card, Assumed| Premium
  Settings -->|Manage Subscription / Restore, Assumed| Premium
  Premium -->|back| Settings
  Home -->|Choose Image / Browse Files / Browse / recent tile, Assumed| Editor
  History -->|row tap, item sheet Open in Editor, Assumed| Editor
  Editor -->|back, Assumed: discard guard| Home
  Editor -->|Export, Assumed| ExportImg
  ExportImg -->|back| Editor
  ExportImg -->|Export Image, Assumed| Processing
  Processing -->|success, Assumed| Complete
  Processing -->|Cancel Processing, Assumed| ExportImg
  Complete -->|Share Image, Assumed: system sheet| Complete
  Complete -->|Edit Again, Assumed| Editor
  Complete -->|Done, Assumed| Home
```

| Route | Path | In shell | Entry points | Exit points |
| --- | --- | --- | --- | --- |
| Home | `/home` | Y (index 0) | App start; bottom nav; Complete "Done" (Assumed) | Tabs; Premium; Editor (Assumed) |
| History | `/history` | Y (index 1) | Bottom nav; Home "View All" (mockup anchor) | Tabs; Editor via row or sheet (Assumed) |
| Settings | `/settings` | Y (index 2) | Bottom nav | Tabs; Premium (Assumed); pickers and external screens (Assumed) |
| Premium | `/premium` | N | Home PRO pill (Assumed); Settings premium card and purchases rows (Assumed) | Back to the opener |
| Editor | `/editor` | N | Home buttons and tiles, History row (Assumed) | Back (Assumed: discard guard); Export |
| Export Image | `/export` | N | Editor "Export" | Back to Editor; Export Image → Processing |
| Image Processing | `/export/processing` | N | Export Image CTA | Success → Complete; Cancel or back → Export Image |
| Export Complete | `/export/complete` | N | Processing success | Share (coming soon); Edit Again → Editor; Done or back → Home |

Rules:

- Tab state must survive tab switches (`StatefulShellRoute` with three branches).
- Editor and export routes take an image argument; the export routes also take a working image plus format settings.
- No route is deep-linkable in a meaningful way yet; all are internal.

---

## 7. Shared Component Catalog

All in `lib/core/widgets/`. Props are the minimum needed to render every mockup state.

| Widget | Props | Used by |
| --- | --- | --- |
| `PicCraftLogo` | `size` (default 32) | Home top bar, Image Processing header |
| `AppTopBar` | `title`, `leading`, `actions`, `showBorder` (default true), `pinned` | Every screen |
| `PrimaryButton` | `label`, `icon`, `onPressed`, `isLoading`, `expand` (default true), `height` (44/48) | Home, Editor (compact), Export Image, Export Complete, Premium |
| `SecondaryButton` | `label`, `icon`, `onPressed`, `expand` | Home (Browse Files), Export Complete (Edit Again) |
| `TextButtonAction` | `label`, `onPressed`, `tone` (secondary/error/accent) | Export Complete (Done), Processing (Cancel), Premium (links), Settings |
| `IconActionButton` | `icon`, `onPressed`, `size` (36/40/44), `tooltip`, `enabled` | Editor (back, undo, redo), History (search, more), Premium (back) |
| `ProPill` | `onTap` | Home top bar |
| `BottomNavItem` | `icon`, `label`, `selected`, `onTap` | The nav shell on Home, History, Settings |
| `PillChip` | `label`, `selected`, `onTap`, `variant` (filled/outlined/accent) | Editor sub-toolbar, History filters, Premium badges |
| `ToolButton` | `icon`, `label`, `selected`, `onTap` | Editor primary toolbar |
| `SettingsTile` | `icon`, `title`, `description`, `trailingLabel`, `onTap`, `showChevron` | Settings (all nav rows), About |
| `SwitchRow` | `icon`, `title`, `description`, `value`, `onChanged` | Settings (5 switches) |
| `SectionHeader` | `label` | Settings sections, History groups, Export Image field headings |
| `SectionCard` | `child`, `padding` | Home select card, Settings premium card, Premium benefits |
| `PrimaryButtonStack` | `children` (gap 4) | Home select card |
| `ImagePreview` | `height`, `radius`, `fit` (contain/cover), `aspectSquare` | Every screen with a photo |
| `ThumbnailTile` | `image`, `title`, `meta`, `width` (48 or flexible) | Home recent grid, History rows |
| `EmptyState` | `icon`, `title`, `message`, `compact` | Home recent (compact block), History (full) |
| `AppBottomSheet` | `title`, `children`, `onClose` | History item sheet, History options, Theme sheet |
| `SheetActionRow` | `icon`, `label`, `onTap`, `tone` | History sheets, Theme sheet |
| `ConfirmDialog` | `title`, `message`, `cancelLabel`, `confirmLabel`, `onCancel`, `onConfirm` | History Clear History |
| `SliderPanel` | `label`, `value`, `min`, `max`, `onChanged`, `onReset` | Editor (adjust, blur, text, watermark, draw) |
| `ResizePanel` | `width`, `height`, `onWidthChanged`, `onHeightChanged`, `lockRatio`, `onToggleLock` | Editor (resize) |
| `EditorDock` | `panel`, `secondaryBar`, `primaryBar` | Editor |
| `ProgressBar` | `value` (0..1), `height` (8) | Image Processing |
| `StatusPercentRow` | `stage`, `percent` | Image Processing |
| `PlanCard` | `name`, `periodLine`, `priceLine`, `priceSub`, `badge`, `selected`, `onTap` | Premium |
| `TrustBadge` | `icon`, `label` | Premium, (future) checkout |
| `FileFormatTabs` | `formats`, `selected`, `onSelected` | Export Image |
| `FileNameField` | `name`, `extension`, `onChanged` | Export Image |
| `NavTabShell` | `body`, `currentIndex`, `onTap` | Router shell |

Rules: no screen reaches into another screen's widgets; anything used twice goes here; every widget takes tokens from `Theme.of(context)` plus the extensions (Section 4.8).

---

## 8. Feature Inventory & Gaps

| Feature the UI promises | Where it appears | Designed screen exists | Needed in prompt |
| --- | --- | --- | --- |
| Pick image from gallery | Home `Choose Image` | Y | B1 (UI), C1 (logic) |
| Browse files | Home `Browse Files`, `Browse` | Y (two buttons, one action) | B1, C1 |
| Camera capture | Home `Camera` | Y (button only) | B1, C1 |
| Recent images grid | Home | Y | B1, C3 |
| Recent empty state | Home | Y | B1 |
| Tab navigation | Home, History, Settings | Y | A4 |
| Image canvas with fit | Editor | Y | B5 |
| 10 tools / ~60 sub-tools | Editor | Y (controls), N (overlays and results) | B5, B6, C3-C8 |
| Adjustment sliders | Editor | Y | B5, C4 |
| Crop, rotate, flip | Editor | Y (controls), N (crop overlay) | B6, C5 |
| Resize with aspect lock | Editor | Y | B6, C5 |
| Filters | Editor | Y (names only), N (preview thumbnails) | B6, C7 |
| Blur, incl. background and selective | Editor | Y (names only) | B6, C7 |
| Text overlay | Editor | Y (controls), N (canvas editor) | B6, C9 |
| Watermark | Editor | Y (controls), N (canvas) | B6, C9 |
| Background remove/replace | Editor | Y (controls), N (any result) | B6, C9 |
| Draw | Editor | Y (controls), N (canvas) | B6, C9 |
| Border, frame, pixelate, mosaic | Editor `More` | Y (names only) | B6, C9 |
| Undo / redo | Editor | Y (buttons), N (real stack) | B5, C3 |
| Export format choice (JPG, PNG, WebP, HEIC) | Export Image | Y | B7, C10 |
| File name with extension chip | Export Image | Y | B7, C10 |
| Export progress with percent | Image Processing | Y | B8, C11 |
| Cancel processing | Image Processing | Y (button), N (destination) | B8, C11 |
| Export success with size and path | Export Complete | Y | B9, C11 |
| Share exported image | Export Complete, History sheet | Y (buttons) | B9, C11 |
| Edit again | Export Complete | Y | B9 |
| History list, groups | History | Y | B2, C3 |
| History search | History | Y | B2, C3 |
| History filters incl. Favorites | History | Y | B2, C3 |
| History sort | History sheet | Y (rows) | B2, C3 |
| Item actions: open, share, save, details, delete | History sheet | Y (rows), N (details screen) | B2, C3 |
| Clear history with confirm | History sheet + dialog | Y | B2, C3 |
| History empty state | History | Y | B2 |
| Theme choice (Light/Dark/System) | Settings sheet | Y | B3, A3 (theme), C2 (persist) |
| Language choice | Settings | Y (row), N (picker) | B3, C2 |
| Default quality, default format | Settings | Y (rows), N (pickers) | B3, C2 |
| Metadata and GPS toggles | Settings | Y | B3, C2 |
| Save location | Settings | Y (row), N (picker) | B3, C2 |
| Confirm before overwrite | Settings | Y (toggle), N (dialog) | B3, C2 |
| Haptics, keep screen awake | Settings | Y | B3, C2 |
| Manage subscription, restore, purchase history | Settings, Premium | Y (rows), N (purchase history screen) | B3, B4, C13 |
| Privacy policy, data and permissions, ad privacy | Settings | Y (rows), N (screens) | B3, C15 |
| Support, rate, share app, FAQ | Settings | Y (rows), N (FAQ screen) | B3, C15 |
| App version, terms | Settings | Y | B3 |
| PRO benefits and plans | Premium | Y | B4 |
| Plan prices from Google Play | Premium | N (placeholders) | B4 (loading/error), C13 |
| Purchase CTA and disclosure | Premium | Y | B4, C13 |
| Compress | History action `Compressed`, Premium `Advanced Compression` | N | C10, C12 - undecided scope |
| Convert | History action `Converted` | N | C10 - undecided scope |
| Bulk processing | Premium `Bulk Processing` | N | C12 - undecided scope |
| Ads (implied by "No Advertisements" and "Ad Privacy Choices") | Premium, Settings | N (no ad slot anywhere) | C14 |
| Quality and size controls, EXIF presets | Premium `Advanced Export Controls` | N | C10, C12 |
| Export failure handling | None | N | B8/B9 (state), C11 |
| Unsaved-changes guard on editor back | None | N | B5 (dialog), C3 |
| Overwrite confirmation dialog | None | N | B7 (dialog), C10 |

---

## 9. Open Decisions & Risks

| # | Decision or risk | Why it matters | Recommended default | Decide before |
| --- | --- | --- | --- | --- |
| 1 | Name mismatch: mockups say "Image Toolkit", app is PicCraft | Copy, save folder and store listing must agree | Use PicCraft everywhere, per the note in Section 1 | A2 (strings), B1 (build) - decided here |
| 2 | Compress, convert and bulk have no screen, tool or entry point, yet History shows them and Premium sells them | Users pay for nothing, and History rows reference actions the app cannot do | Cut compress, convert and bulk from v1 UI copy; keep rows as read-only labels; revisit for PRO | A2 (scope), C12 |
| 3 | Ads are implied ("No Advertisements", "Ad Privacy Choices") but no ad slot exists | Play policy, consent, and a paid benefit need a real ad experience | No ads in v1; keep the two Settings entries as text rows and remove the benefit later if needed | A2, C14 |
| 4 | Undesigned destinations: crop overlay and handles; text, watermark, draw canvases; filter previews; background tools; More tools; Language/Quality/Format/Save Location pickers; Data & Permissions; Purchase History; FAQ; Contact Support; Terms/Privacy viewers; View Image Details; camera and photo permission flows; editor back guard; overwrite dialog; export-failed state | Each is a real user path with no specification | Design each as a B-series sub-prompt or an in-screen sheet; do not invent layouts inside B prompts | B5-B9, C1 |
| 5 | Export has no quality or size control, while Settings stores 90% and Premium sells "Quality & size controls" | The stored default cannot take effect and the PRO benefit is invisible | Add a quality slider on Export Image in B7 once the PRO gating rule is known | A2, B7 |
| 6 | HEIC export: HEIC is a tab, but common pure-Dart encoders do not write HEIC | A broken format tab ships as a bug | Hide HEIC behind a feature flag until a native Android encoder is verified; test before promising it | A2 (scope), C10 |
| 7 | Save location shows an editable path, but Android 10+ scoped storage writes to `Pictures/<App>` through MediaStore | Arbitrary folders need Storage Access Framework and extra permissions | Fixed `Pictures/PicCraft`; make the row informational in v1, SAF later | A2, C10 |
| 8 | Duplicated actions in the design: Home has three browse-style buttons; Premium shows "Restore Purchases" twice; Settings has "Manage Premium" plus a Premium & Purchases section; version appears twice | Confusing, and more test surface | Build as designed for fidelity; revisit in B10 | B10 |
| 9 | Premium prices are not designed; loading, error and monthly-equivalent states are missing | Billing must show a real price and handle failure | B4 builds skeleton and error placeholders; C13 fills values | B4 |
| 10 | Processing has no designed cancel destination | Cancel could lose work or strand the user | Return to Export Image and keep the chosen settings; mark "Assumed" in B8 | B8 |
| 11 | Mockup editor script is a toy: only brightness, contrast, saturation, blur, rotate and flip react; values are not stored per sub-tool; redo is never wired | Real editing needs per-adjustment state and history | C3 builds a command stack with one value per sub-tool; the UI must not depend on script behaviour | B5 |
| 12 | Scope risk: 10 tools and ~60 sub-tools, including background removal (ML model or paid API) and selective blur | This is months of work and a cost centre | Phase the C-series: ship adjust, crop, rotate, flip, resize, filters, export first. Defer background removal and selective blur until a model is chosen | A2 (scope), C3-C9 |
| 13 | Billing platform: Google Play Billing means Android-first | iOS needs StoreKit and a separate product set | Android-only release first; keep iOS building but hide Premium purchase behind a platform check | A2 |
| 14 | `material_ui` package is the Material source in `pubspec.yaml` and `main.dart` | Every widget choice depends on it | Verify it exports the Material 3 widgets used here; otherwise switch to `flutter/material.dart` in A2 | A2 |
| 15 | No `test/` folder exists | Widget smoke tests cannot run | Create `test/` in A2 with a build test per screen | A2 |
| 16 | Placeholder photos must be local | Remote Stitch URLs will not load offline or in screenshots | Add 5 to 8 local photos in `assets/images/mock/` and a shared `mock_images.dart` | A2 |
| 17 | Routing library choice | Router structure affects every B prompt | `go_router` with `StatefulShellRoute.indexedStack` for the 3 tabs | A4 |
| 18 | `gutter-2xl` is used once but undefined in the token config | The History empty state has no padding in the HTML | Use 32 and note the deviation | B2 |
| 19 | Icon package: Lucide names must map to Flutter icons | Icon fidelity and dependency count | Prefer a Lucide icon package; if none is adopted, map to Material Icons and record each swap | A2 |
| 20 | No "no search results" state in History | A search with no match shows a blank list | Add a small result-empty variant of `EmptyState` in B2 | B2 |

### 9.1 Decisions adopted in B1

| ID | Decision | Adopted answer |
| --- | --- | --- |
| D1 | Material import | `lib/core/ui/material_export.dart` re-exports `package:material_ui/material_ui.dart`; every file imports the barrel |
| D2 | Routing and state | `go_router` 18.2.0 with `StatefulShellRoute.indexedStack`; `flutter_riverpod` 3.5.0 with `Notifier` / `NotifierProvider`; no code generation |
| D3 | Icons | `lucide_icons_flutter` 4.0.5, all names mapped in `lib/core/constants/app_icons.dart`; no substitutions |
| D4 | Compress, convert, bulk | Not decided here; every string and benefit row is kept as designed |
| D5 | HEIC | Hidden; Export Format options are Original, JPG, PNG, WebP |
| D6 | Ads | None in B1; `Ad Privacy Choices` shows the coming-soon message |
| D7 | Save Location | Fixed text `Pictures/PicCraft`, informational, no chevron |
| D8 | Fonts and photos | Manrope and Fira Code variable TTFs with their OFL licences in `assets/fonts/`; four generated photos in `assets/images/mock/` |
| D9 | Naming | PicCraft everywhere; no visible "Image Toolkit" |
| D10 | Platform | Android only; `ios/` untouched |

This closes Section 9 rows 1, 2 (kept as designed), 3, 6, 7, 14, 15, 16, 17, 18, 19 and 20. Rows 4, 5, 8, 9, 10, 11, 12 and 13 stay open for the editor, export and billing prompts.

### 9.2 Decisions adopted in B4

| ID | Decision | Adopted answer |
| --- | --- | --- |
| H1 | Plan price states | `PlanPricesStatus` loading, loaded, error; injectable source; keep-alive controller; retry reloads; error only reachable through test overrides |
| H2 | Price display | Price and period caption replace the store column; yearly shows a monthly equivalent; mock prices `$29.99` / `$4.99` / `$1.99` |
| H3 | Accessibility | Tap target, label and contrast checks in tests; WCAG table for token pairs; no token changed; exceptions listed in 5.12 |
| H4 | Launcher label | `PicCraft` through `@string/app_name`; icon and splash stay open |
| H5 | Token refactor | Role-based mapping; temporary goldens proved zero pixel change; 12 one-offs listed |
| H6 | OS back | Verified with real key events and edge gestures in three-button and gesture navigation |
| H7 | Empty phase | No empty commits; every phase changed tracked files |
| H8 | C-series order | Rewritten to the vertical-slice order in Section 11 |
| H9 | Editor text clamp | Not applied: the dock stays usable at font scale 2.0 |

OS back, verified on emulator-5554 with `adb shell input keyevent KEYCODE_BACK` and edge swipes:

| From | Result | Three-button | Gesture |
| --- | --- | --- | --- |
| Home | App leaves the foreground | Pass | Pass |
| History tab | Home | Pass | not run |
| Settings tab | Home | Pass | not run |
| Premium | Home | Pass | not run |
| Editor, no edits | Previous screen | Pass | Pass |
| Editor with edits | Discard dialog, then the dialog closes and the editor stays | Pass | Pass |
| History item sheet | Sheet closes, History stays | Pass | not run |
| Export Image | Editor with edits intact | Pass | not run |
| Processing | Cancels to Export Image with format and name intact | Pass | Pass |
| Export Complete | Home, flow reset, new History entry | Pass | not run |

---

## 10. Target Architecture & Folder Structure

```
lib/
  main.dart                      runApp only; no UI, no theme
  app/
    app.dart                     MaterialApp.router, theme + themeMode wiring, root builder
    router/
      app_router.dart            go_router config, StatefulShellRoute for the 3 tabs
      routes.dart                route names and paths as constants
    theme/
      app_colors.dart            raw light/dark values from Section 4.1
      app_color_tokens.dart      ThemeExtension for tokens outside ColorScheme
      app_typography.dart        Section 4.2 TextStyles
      app_spacing.dart           Section 4.3 constants
      app_radius.dart            Section 4.4 constants
      app_motion.dart            Section 4.5 durations and curves
      app_theme.dart             buildLightTheme(), buildDarkTheme()
  core/
    widgets/                     shared, screen-agnostic components (Section 7)
    constants/                   strings, icon map, size constants
    utils/                       formatters (file size, date groups), extensions
  features/
    home/presentation/screens/   HomeScreen
    home/presentation/widgets/   select card, recent grid, quick actions
    editor/presentation/screens/ EditorScreen, plus the 10 tool panels' screens if split
    editor/presentation/widgets/ canvas, dock, slider panel, resize panel, toolbars
    export/presentation/screens/ ExportImageScreen, ImageProcessingScreen, ExportCompleteScreen
    export/presentation/widgets/ format tabs, file name field, progress block, success block
    history/presentation/screens/HistoryScreen
    history/presentation/widgets/ history row, group header, item sheet, options sheet, clear dialog
    settings/presentation/screens/SettingsScreen
    settings/presentation/widgets/settings row, premium card, theme sheet
    premium/presentation/screens/PremiumScreen
    premium/presentation/widgets/benefit grid, plan card, purchase block
    home/data/mock_data.dart     mock recent images (marked MOCK)
    history/data/mock_data.dart  mock history rows (marked MOCK)
    editor/data/mock_data.dart   mock tool and sub-tool config
    premium/data/mock_data.dart  mock plans
assets/
  fonts/                         Manrope (400,500,600,700,800), Fira Code (500)
  images/mock/                   local placeholder photos for the UI phase
```

| Folder | What goes in it |
| --- | --- |
| `lib/app` | App-level wiring only: root widget, router, theme. No feature UI |
| `lib/app/router` | Route constants and the `go_router` graph, including the tab shell |
| `lib/app/theme` | Every token and both themes. The only place raw hex values may appear |
| `lib/core/widgets` | Components from Section 7 that at least two features use |
| `lib/core/constants` | Strings that repeat, icon name map, fixed sizes (top bar 56, nav 76) |
| `lib/core/utils` | Pure helpers: byte formatting, date grouping (`Today`, `Yesterday`, `Earlier`), file name checks |
| `lib/features/<x>/presentation/screens` | One screen widget per file; thin, composes widgets, no logic |
| `lib/features/<x>/presentation/widgets` | Screen-specific widgets |
| `lib/features/<x>/data` | UI-phase mock data only, each file named `mock_data.dart` with a `// MOCK` header |
| Later `lib/features/<x>/domain`, `data` | Added by C prompts: models, services, repositories |

Rules: UI prompts must not put logic in widgets. No feature imports another feature's widgets; shared pieces move to `core/widgets`.

---

## 11. Prompt Roadmap

| ID | Title | Depends on | Deliverable |
| --- | --- | --- | --- |
| A1 | Mockup analysis + README (done) | - | This document |
| B1 | Foundation + Home, History, Settings, Premium (done; absorbs A2 to A5) | A1 | Theme, router, shared widgets, fonts, mock photos, four screens, tests |
| B2 | Universal Editor UI (done; absorbs the old B2 and B3) | B1 | Top bar, canvas with preview, dock, 10 tools, all panels, undo/redo, discard dialog |
| B3 | Export Image, Image Processing and Export Complete UI (done) | B2 | Three export screens: format and name, progress, success |
| B4 | Cross-screen UI QA: dark mode, small screens, spacing, accessibility | B1-B3 | Fixed defects, one QA report, no new screens |
| C1 | Settings and theme persistence | B4 | Store, read and apply all settings. Small, and it proves the persistence pattern |
| C2 | Image sources: photo picker and camera with permissions | C1 | Real sessions with real dimensions and format; the mock 4000x3000 constants go away |
| C3 | Real export v1 | C2 | Apply adjust, rotate, flip and resize; encode JPG, PNG and WebP; save to `Pictures/PicCraft` through MediaStore; real progress with cancel; real Share. Includes the encoding-approach decision (native Android versus Dart isolates) from a measured 12-megapixel prototype |
| C4 | History persistence with real files and thumbnails | C3 | Plus Save to Gallery, Delete and View Image Details |
| C5 | Crop | C2 | Overlay and engine |
| C6 | Filters | C3 | Filter pipeline with previews |
| C7 | Blur variants | C6 | Normal, background, radial, selective |
| C8 | Text and Watermark | C5 | Overlay editing and rendering |
| C9 | Draw | C8 | Canvas and strokes |
| C10 | Background tools | C9 | Scope decision first: removal needs an ML model or a paid API |
| C11 | More tools: Border, Frame, Pixelate, Mosaic | C9 | Remaining tools, or a documented cut |
| C12 | Billing (Google Play) | C3 | Replaces the mock plan prices source |
| C13 | Ads and consent | C12 | Only if ads are in v1 |
| C14 | Release | all C | Launcher icon, splash, store assets, signing, privacy policy, R8/proguard, performance on real devices |

Notes for the C-series:

- The export draft must not hold decoded bitmaps. Reset it when the editor is disposed.
- Compress, convert and bulk have no designed UI. Decide their scope before any C prompt includes them.
- HEIC stays hidden until a native encoder is verified.

A2 to A5 were absorbed into B1 because the four screens cannot be built without the foundation. The order of C1 onwards is proposed, not final.

---

## 12. Prompt Template

Every future prompt uses these headings, in this order.

1. **ID and Title** - example: "B1 - Home Screen UI"
2. **Goal** - one paragraph, in product language.
3. **Prerequisites** - prompt IDs that must already be committed.
4. **Scope** - "In scope" and "Out of scope" lists, explicit.
5. **Reference** - this README's sections and the exact mockup files to read first.
6. **Folder and File Plan** - tree of files to create or modify.
7. **Implementation Steps** - numbered, concrete, naming the tokens to use (for example "use `AppSpacing.pageMargin` and `title-lg`").
8. **Code Rules** - pointer to Section 13 plus prompt-specific rules.
9. **Verification on Virtual Device** - the checklist from Section 15 plus screen-specific checks.
10. **Final Summary Format** - what was built, files touched, assumptions, deviations from the mockup, known issues.
11. **Commit Text** - fixed text, printed by the agent, committed by the user after verification.

---

## 13. Engineering Conventions

- Dart null safety on. `const` constructors wherever possible. No `dynamic`.
- No hard-coded colors, font sizes, spacing or radii in widgets. Only theme tokens and `AppSpacing` / `AppRadius`.
- One widget per file for anything reused. Screens stay thin and compose widgets.
- File names `snake_case.dart`; classes `PascalCase`; private helpers prefixed with `_`.
- Keep a file under about 300 lines. Extract widgets before it grows past that.
- Minimum touch target 48 dp. Add `Semantics` or a tooltip to every icon-only button.
- The UI phase uses static sample data from one `mock_data.dart` per feature, marked `// MOCK`.
- `flutter analyze` must report zero issues at the end of every prompt.
- Must render without overflow at 360x640, 412x915 and 430x932 logical sizes, in light and dark.
- No new dependency without stating its name, purpose and pub.dev verification in the prompt summary.
- Icons come from one icon source; record every substitution.
- Strings that repeat move to `core/constants`. Product copy is written in sentence case, as in the mockups.

---

## 14. Git & Commit Conventions

- One commit per prompt ID, made only after device verification passes.
- Format: `<type>(<ID>): <short summary>`
- Types: `docs`, `chore`, `feat`, `fix`, `refactor`, `test`.
- Examples: `docs(A1): add mockup analysis and design-spec README`, `feat(B1): build Home screen UI`.
- Optional: tag each commit with its ID (`git tag A1`) so a prompt can be rolled back by tag.
- Never commit build output, `.dart_tool/`, or the mockup HTML changes.

---

## 15. Device Verification Protocol

Run for every prompt, in this order:

1. Cold start on the emulator: `flutter emulators --launch Pixel_6_Pro`, then `flutter run -d emulator-5554`. No red screen, no exception in the console.
2. `flutter analyze` clean.
3. Light mode visual check of the changed screen(s).
4. Dark mode visual check (Settings > Theme, or `ThemeMode` override during the UI phase).
5. Small screen check: 360 wide (emulator resize or a device definition). No overflow stripes.
6. Console: no overflow warnings, no "setState after dispose", no missing asset errors.
7. Every tappable element responds, including disabled states that must not respond.
8. Navigation in and out works; back button behaviour is correct.
9. Hot restart keeps the UI correct (mock data still loads, theme still correct).
10. Record screenshots or written observations in the final summary.

If the emulator cannot start or the app cannot launch, report exactly what failed. Do not claim success.
