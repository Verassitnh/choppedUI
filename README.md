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

## The bottom bar

Every app built on ChoppedUI has the same bottom bar. These are rules, not suggestions.

<img src="docs/images/tabBar.png" width="390" alt="Tab icons, outlined and filled">

1. **It is native.** Use SwiftUI's `TabView`, so the system draws the Liquid Glass, the selection and the accessibility. Never build a custom bar, or draw your own background, blur or selection over the native one. ChoppedUI has no bar component on purpose.
2. **Icons are outlines until selected.** Thin 1.5 pt lines, minimal detail, one idea per icon. Use `TabGlyph`, not SF Symbols.
3. **The selected icon is filled.** Same shape, filled in, in white. No accent color.
4. **It moves once when tapped.** Each icon has one small motion (`drop`, `swing`, `pop` or `grow`), under half a second. It never loops, and Reduce Motion turns it off.
5. **An icon can celebrate once.** When its tab reaches a goal, `TabCompletion` turns the icon into a filled white check, or a cross when it was missed, and it stays that way until the goal is open again.
6. **The main action stands apart.** If the app has one, such as Log food, give its tab the `.prominent` role on iOS 27 and `.search` before that. The system then draws it as a separate glass button. Leave it untinted.

`TabLabel` and `.choppedTabBar` do 2 to 4:

```swift
TabView(selection: $tab) {
    Tab(value: AppTab.meals) { Meals() } label: { TabLabel("Meals", glyph: .bowl, isSelected: tab == .meals) }
    Tab(value: AppTab.progress) { Progress() } label: { TabLabel("Progress", glyph: .bars, isSelected: tab == .progress) }
}
.choppedTabBar(selection: tab, tabs: [(.meals, .bowl), (.progress, .bars)])
```

List `tabs` in the order they appear. For a new icon, add a `TabGlyph` on the 24 pt grid: `outline` is always stroked, `solid` is filled when selected, and `cutout` is the detail kept clear inside the fill.

## What's inside

| Folder | Components |
|---|---|
| `Foundations` | `CH` and `ChartColor` tokens, `TrackerColor` palette, `Fmt` time formats, `Motion`, `.geist()` / `.geistMono()` / `.geistPixel()` text styles |
| `Glyphs` | `Glyph` and `GlyphView`, drawn from SVG paths |
| `Buttons` | `PlayButton`, `StopButton`, `SwapButton`, `CardActionButton`, `BreakSwitchControl`, `GlassCircleButton`, `LiquidGlassButton`, `GlassStopButton`, `CircleIconButton`, `BackButton`, `PrimaryButton`, `BlockButton`, `LinkButton`, `CapsButton`, `GlassPill`, `ChevronPill`, `.pressScale` |
| `Controls` | `SegmentedPicker`, `GlyphPicker`, `ColorSwatchPicker`, `MinuteWheel`, `ReadoutStepper`, `InlineStepper`, `DurationReadout`, `ValueWheel`, `ChatBubble`, `Waveform` |
| `Cards` | `TrackerCardView`, `BreakCardView`, `TrackerBezel`, `IconTile`, `SegmentStrip`, `DrainStrip`, `MeterCard`, `CheckCard`, `CheckButton`, `ActionCard` |
| `Charts` | `HeroTotal`, `ComparisonBars`, `ComparisonTable`, `TrendBars`, `GoalTrendBars`, `WeekStrip`, `DayBars`, `GoalCardView`, `GoalLineChart`, `Heatmap`, `StreakLanes`, `StreakBar`, `OutcomeRow`, `RankedBars`, `ProgressCapsule`, `StatColumns`, `HeroNumber`, `StackBar`, `TargetBars`, `TargetLineChart` |
| `Sheets` | `.choppedSheet()`, `.edgeToEdgeSheet()`, `SheetHeader`, `SheetHeading`, `SheetGrabber`, `FeatureRow`, `FormGroup`, `FormRow`, `FormToggleRow`, `FormButtonRow`, `FormSectionTitle`, `FormNote` |
| `TabBar` | `TabGlyph`, `TabLabel`, `TabCompletion`, `.choppedTabBar()`, `FlatTabBar` |
| `Loaders` | `ShimmerText` |
| `Text` | `BlurInText`, `SectionLabel`, `EntryRow`, `EntryDayHeader`, `EmptyState`, `CheckRow`, `RowLabel`, `CheckMark`, `HoldTitle`, `HoldArea` |
| `Surfaces` | `GlassSurface`, `LiveTimerText`, `TexturedSurface`, `TopPanel`, `SurfaceTone`, `GrainOverlay`, `.grainedBackground()`, `BlurCover`, `GripOverlay`, `.liquidGlass(in:)` |

```swift
import ChoppedUI

TrackerCardView(name: "Deep Work", glyph: .target, color: .blue,
                reading: .running(elapsed: 3001),
                detail: "Clocked in · 20:06 · 22:49 of 25h", goalProgress: 0.91,
                actions: .init(start: start, stop: stop))
```

The design is dark only, and text sizes are fixed so layouts match the artboards.

### Texture

Large areas of color can carry a fine film grain, and solid headers a faint diamond grip pressed into them. Both are off by default, so an app that doesn't ask looks the same as before.

<img src="docs/images/texture.png" width="260" alt="Textured headers and cards">

- Turn it on for a whole app with `.environment(\.surfaceGrain, 0.16)`. Set it to 0 to turn off the grain and the grip together.
- `TrackerBezel`, `ActionCard`, `CheckCard` and `MeterCard` pick up the grain. `.grainedBackground()` adds it to your own shapes.
- `TexturedSurface(.indigo)` is the header surface: soft light from the top right, grip and grain. Clip it to the header's shape. It also comes in `.red`, or make a `SurfaceTone`.
- `TopPanel(.indigo)` is the same surface reaching up under the status bar, with bottom corners that match the screen's own.

### Text buttons

`LinkButton` sets its title in Geist Mono capitals, 13 points with 0.08 tracking, like every text button in Chopped. Screen readers still get the title as you wrote it.

### Glass, blur and a flat tab bar

- `.liquidGlass(in: Capsule())` is real Liquid Glass on iOS 26 and later, and the older glass look before that.
- `BlurCover(amount: 0.5)` blurs what's behind it by any amount from 0 to 1, so a blur can follow a finger.
- `GripOverlay(strength: 0.3)` lays the diamond texture and grain over anything. Mask it to fade it out.
- `FlatTabBar` is a small row of icons for a screen that hides the native tab bar, such as a chat.

`CheckRow(open:)` splits the row: the check mark checks, and the rest opens.

### Text that streams in

`BlurInText(text, isComplete: false)` shows text while it is still arriving. Each word fades in from 4 points of blur over 300 ms, at an even pace however the text arrives. It reads `**bold**` and lines that start with `- `. Pass `animates: false` for text that was already there, and use `onFinished` to bring in what follows. With Reduce Motion on, words only fade.

`ShimmerText("Thinking")` is what to show until the first word: the words themselves, with light passing over them. Say what is happening when you know, such as "Looking through your log".

<img src="docs/images/conversation.png" width="260" alt="A reply whose last words are still coming into focus">

### Readable secondary text

`.environment(\.hasReadableSecondaryText, true)` darkens small text on color, and lightens section labels and unselected segments, to at least 4.5:1. New apps should turn it on.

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
