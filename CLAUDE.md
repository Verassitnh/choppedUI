# ChoppedUI

Shared SwiftUI components for Chopped and Hulk. Read [README.md](README.md) first.

- **Bottom bars are native.** Always use SwiftUI's `TabView` with `TabLabel`, `TabGlyph` and `.choppedTabBar`. Icons are thin outlines, filled in white when selected, with one short motion on tap. Never build a custom bar. The full rules are in the README under "The bottom bar".
- **Solid headers are textured.** Use `TexturedSurface` or `TopPanel`, never a flat fill or a one-off gradient. The app decides with `surfaceGrain`.
- **Small text stays readable.** New apps set `hasReadableSecondaryText`.
- **Changes are additive.** Add a component, or a parameter with a default, so every other app keeps looking the same.
- Components take plain values and know nothing about an app's store or sync.
