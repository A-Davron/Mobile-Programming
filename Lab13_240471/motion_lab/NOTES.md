# Motion Lab — Lab 13 notes

App: `motion_lab` — a home list with one screen per animation family.
Each part of the lab sheet replaces one `Placeholder` in `HomeScreen.demos` with a real demo.

## Asset sources and licences

| File | Source | Licence |
| --- | --- | --- |
| `assets/lottie/…` | *(added in Part 5)* | *(added in Part 5)* |
| `assets/rive/…` | *(added in Part 5)* | *(added in Part 5)* |

## Part 1 — Setup and the ten types

**The decision tree's first question.**
On <https://docs.flutter.dev/ui/animations>, the decision tree ("I want a Flutter animation!",
by Emily Fortuna) opens with:

> Is my animation more like a drawing? Does my animation involve layout movement far beyond
> standard primitives like rows and columns?

"Yes" leads towards a design-tool framework (Lottie/Rive) or a `CustomPainter`; "no" leads into the
text / implicit / explicit branches.

**Which rows of the T2 table are really a controller underneath.**
Three rows are explicit animations even though you never create an `AnimationController` yourself:

1. **3 · Pre-canned** — `OpenContainer` and `FadeThroughTransition` from the `animations` package
   own a controller internally and drive the Material motion pattern with it.
2. **8 · Shared element** — `Hero` reuses the route transition's own `AnimationController` to fly the
   widget between the two rectangles.
3. **10 · Animated list** — `AnimatedList` creates one controller per inserted or removed item and
   hands you its `Animation<double>` in the item builder.

(Row **1 · Tween** is the borderline case: `TweenAnimationBuilder` also hides a controller, but a
plain `Tween` on its own is just a mapping from 0–1 to values and has no controller at all.)

**What else became slow with `timeDilation = 5.0`.**
The page transition of `MaterialPageRoute` — the slide-and-fade that runs when a list tile is
tapped — which nobody wrote in this project. Checked in a widget test: with `timeDilation = 5.0`
the 300 ms transition is still running 400 ms after the tap. The `ListTile` ink ripple and the
`AppBar` title/back-button fade slow down the same way: `timeDilation` scales every `Ticker` in the
app, including the framework's own.
