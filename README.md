# ChoppedUI

The shared SwiftUI component library behind [Chopped: Time Tracker](https://github.com/Verassitnh/chopped) and [Hulk](https://github.com/Verassitnh/hulk).

| Cards | Controls | Charts |
|---|---|---|
| <img src="docs/images/cards.png" width="260" alt="Tracker cards"> | <img src="docs/images/controls.png" width="260" alt="Buttons, pickers and form rows"> | <img src="docs/images/charts.png" width="260" alt="Charts"> |

Components take plain values (names, colors, seconds, closures). They know nothing about any app's store, sync, App Intents or ActivityKit, so they work the same in every app, its widgets and Live Activities. A change that one app needs goes in as a new component or an extra parameter with a default, so the other apps keep looking the same.

## Install

Needs iOS 17 and Xcode 16 or later. In Xcode, choose File, Add Package Dependencies, and enter `https://github.com/Verassitnh/choppedUI`. Or in a `Package.swift`:

```swift
.package(url: "https://github.com/Verassitnh/choppedUI", from: "1.0.0")
```

### Fonts

Geist, Geist Mono and Geist Pixel ship inside the package and register themselves the first time a component draws text. Apps and widget extensions should also list them under `UIAppFonts`, so the system can load them when it draws a widget or Live Activity outside your process:

```xml
<string>ChoppedUI_ChoppedUI.bundle/Geist-Regular.ttf</string>
```

`GeistFont.missing` lists any that failed to load.

## What's inside

| Folder | Components |
|---|---|
| `Foundations` | `CH` and `ChartColor` tokens, `TrackerColor` palette, `Fmt` time formats, `Motion`, `.geist()` / `.geistMono()` / `.geistPixel()` text styles |
| `Glyphs` | `Glyph` and `GlyphView`, drawn from SVG paths |
| `Buttons` | `PlayButton`, `StopButton`, `SwapButton`, `CardActionButton`, `BreakSwitchControl`, `GlassCircleButton`, `GlassStopButton`, `CircleIconButton`, `BackButton`, `PrimaryButton`, `BlockButton`, `LinkButton`, `CapsButton`, `GlassPill`, `ChevronPill`, `.pressScale` |
| `Controls` | `SegmentedPicker`, `GlyphPicker`, `ColorSwatchPicker`, `MinuteWheel`, `ReadoutStepper`, `InlineStepper`, `DurationReadout`, `ValueWheel`, `ChatBubble`, `Waveform` |
| `Cards` | `TrackerCardView`, `BreakCardView`, `TrackerBezel`, `IconTile`, `SegmentStrip`, `DrainStrip`, `MeterCard`, `CheckCard`, `CheckButton`, `ActionCard` |
| `Charts` | `HeroTotal`, `ComparisonBars`, `ComparisonTable`, `TrendBars`, `GoalTrendBars`, `WeekStrip`, `DayBars`, `GoalCardView`, `GoalLineChart`, `Heatmap`, `StreakLanes`, `StreakBar`, `OutcomeRow`, `RankedBars`, `ProgressCapsule`, `StatColumns`, `HeroNumber`, `StackBar`, `TargetBars`, `TargetLineChart` |
| `Sheets` | `.choppedSheet()`, `.edgeToEdgeSheet()`, `SheetHeader`, `SheetHeading`, `SheetGrabber`, `FeatureRow`, `FormGroup`, `FormRow`, `FormToggleRow`, `FormButtonRow`, `FormSectionTitle`, `FormNote` |
| `Text` | `SectionLabel`, `EntryRow`, `EntryDayHeader`, `EmptyState`, `CheckRow`, `CheckMark`, `HoldTitle`, `HoldArea` |
| `Surfaces` | `GlassSurface`, `LiveTimerText` |

```swift
import ChoppedUI

TrackerCardView(name: "Deep Work", glyph: .target, color: .blue,
                reading: .running(elapsed: 3001),
                detail: "Clocked in · 20:06 · 22:49 of 25h", goalProgress: 0.91,
                actions: .init(start: start, stop: stop))
```

The design is dark only, and text sizes are fixed so layouts match the artboards.

### Still frames

Two environment values make snapshots repeatable: `skipsEntranceMotion` draws charts fully grown, and `timersAreFrozen` makes `LiveTimerText` show its `now` instead of ticking.

## Working on it

Open `Package.swift` in Xcode and use the previews in `ComponentGallery.swift` to see everything.

To try a change inside Chopped before releasing it, open `Chopped.xcodeproj` and drag this folder into the project navigator. Xcode then uses your local copy instead of the released one. Remove it again before committing.

Run the tests, and redraw the images above, with:

```sh
TEST_RUNNER_GALLERY_OUTPUT="$PWD/docs/images" xcodebuild test -scheme ChoppedUI -destination 'platform=iOS Simulator,name=iPhone 17'
```

To release, tag the commit with the next [semantic version](https://semver.org) and push the tag. Chopped picks up minor and patch releases through File, Packages, Update to Latest Package Versions.

## Fonts license

Geist by Vercel is licensed under the [SIL Open Font License 1.1](Sources/ChoppedUI/Resources/Geist-OFL.txt).
