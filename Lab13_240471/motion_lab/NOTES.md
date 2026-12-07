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

## Part 2 — Implicit and tween animations

**T4 — what `Curves.easeOutBack` adds.**
It is on the `AnimatedPadding` star. The padding runs slightly *past* its target and then settles
back, so the icon arrives with a small recoil instead of stopping dead. Measured over the curve:
`easeOutBack` reaches a maximum of 1.087, i.e. 8.7 % beyond the end value, while `linear`, `easeIn`,
`easeOutCubic` and `bounceOut` never exceed 1.0. It makes the motion read as physical without any
simulation; on a layout value such as padding it must be used carefully, because the overshoot can
push a child off screen.

**Interrupting an implicit animation (two quick taps).**
It neither jumps nor restarts: it **turns around from where it is**. Measured in a widget test —
300 ms into the 600 ms grow the box is 160 wide; the frame right after the second tap it is still
160.0, then 156.6, and it settles back at 100. So an implicit animation always starts at the value
currently on screen, never at some remembered "begin". That is the whole point of the family: the
widget owns the current value, you only ever hand it a new target.

**When `begin` is used and when it is ignored.**
`TweenAnimationBuilder` uses `begin` **only for the very first build** of that widget. With
`begin: 0.5` the screen opens by animating 0.5 → the current `end`. Every later tap changes `end`
only, and the animation runs from the value on screen, so `begin` is ignored from then on. Restart
the screen and it applies once more — it is an entry value, not a floor.

**Which curve goes past the end and comes back.**
`elasticOut` — maximum 1.275, so it overshoots by 27 %, swings back and rings down to 1.0.
(`bounceOut` never passes the end; it bounces *short* of it and lands.) It is still a plain tween
between two values: the `Tween` keeps `begin` and `end` fixed, and the curve is free to return a `t`
larger than 1, which `lerp` then extrapolates past `end`. That is also why `ColorTween` with
`elasticOut` can briefly produce a colour outside the grey→teal range.

**T5 — removing the `ValueKey(count)`.**
The transition disappears: the number changes instantly. `AnimatedSwitcher` compares the old and new
child with `Widget.canUpdate` — same runtime type and same key — so two unkeyed `Text` widgets look
like *the same* child with new text, and nothing is swapped. Checked in a test: one frame after the
tap the old value is already gone from the tree, with no outgoing child animating out. With
`ValueKey(count)` each number is a different child, so the old one fades and scales out while the
new one fades and scales in.

## Part 3 — Explicit, staggered and physics animations

**Leaving out `_controller.dispose()`.**
Press Repeat, comment the line out, go back to the home list, and the console shows a `FlutterError`
the moment the route is popped (reproduced in a test with a deliberately leaky `State`):

```
_ExplicitDemoState#9e69e(ticker active) was disposed with an active Ticker.
_ExplicitDemoState created a Ticker via its SingleTickerProviderStateMixin, but at the time
dispose() was called on the mixin, that Ticker was still active. The Ticker must be disposed
before calling super.dispose().
Tickers used by AnimationControllers should be disposed by calling dispose() on the
AnimationController itself. Otherwise, the ticker will leak.
```

The line that causes it is the field initialiser in `lib/demos/explicit_demo.dart`:
`late final AnimationController _controller = AnimationController(vsync: this, …)`. It creates a
ticker through `SingleTickerProviderStateMixin`, and `repeat()` keeps it running, so the mixin's own
`dispose()` finds a live ticker. In release there is no error at all — the ticker simply keeps
getting frames for a screen nobody can see, which is the actual leak.

**`damping: 12` against `damping: 30`.**
Measured on `SpringDescription(mass: 1, stiffness: 180, damping: …)` released at velocity −2:

| damping | spring type | maximum | overshoot | settles after |
| --- | --- | --- | --- | --- |
| 12 | underDamped | 1.2100 | yes, 21 % | 1.53 s |
| 26 | underDamped | 1.0000 | yes, below 0.01 % | 0.80 s |
| 26.8328 | underDamped (floating point) | 1.0000 | no | 0.90 s |
| 30 | overDamped | 1.0000 | no | 1.16 s |

With `damping: 12` the card shoots past the centre and swings back a few times before settling.
With `damping: 30` it slides into the centre and stops dead — no overshoot, but it feels heavy,
because an overdamped spring takes longer to arrive than a critically damped one.

Critical damping is 2 × √(stiffness × mass) = 2 × √180 = **26.83**. That is the smallest damping
with no overshoot at all and the fastest arrival. (Flutter still labels it `underDamped`, because
`SpringSimulation` only calls a spring critically damped when the discriminant is exactly zero, and
26.832815… is not exactly representable.)

**Which two parts of the staggered animation overlap.**
There are two overlaps, not one:

* `_width` on `Interval(0.25, 0.6)` and `_radius` on `Interval(0.5, 0.8)` share **0.50–0.60**, so the
  box is still growing while its corners are already rounding.
* `_radius` and `_color` on `Interval(0.75, 1.0)` share **0.75–0.80**.

Strictly one after another, with no overlap and no gap:

```dart
_opacity : Interval(0.00, 0.25)
_width   : Interval(0.25, 0.50, curve: Curves.easeOut)
_radius  : Interval(0.50, 0.75)
_color   : Interval(0.75, 1.00)
```

It reads as four separate steps instead of one flowing move — which is exactly why the sample
overlaps them.

**Why `AnimatedBuilder` and not `setState` in an `addListener`.**
`setState` marks the whole `State` dirty, so every frame rebuilds the entire `Scaffold`: app bar,
buttons, slider, everything, 60 times a second. `AnimatedBuilder` subscribes to the animation itself
and rebuilds only the subtree returned by its `builder`; anything passed as `child` is built once and
reused. Same with `RotationTransition` and the other `*Transition` widgets — they rebuild their own
subtree only.

The physics demo is the deliberate exception: it *does* use `setState` inside `addListener`, because
the value it changes (`_dragAlignment`) is also written by the drag handlers, so the State has to
own it either way.

## Part 4 — Hero, Material motion and animated lists

**Two Heroes with the same tag.**
Nothing happens while the screen sits still — the first build raises no error at all. The
`FlutterError` is thrown **the moment the flight starts**, i.e. on the `Navigator.push` that would
animate them (reproduced in a test):

```
There are multiple heroes that share the same tag within a subtree.
Within each subtree for which heroes are to be animated (i.e. a PageRoute subtree), each Hero must
have a unique non-null tag.
In this case, multiple heroes had the following tag: dup
```

The rule is one tag per route subtree, because the tag is the only thing `Hero` has to decide which
widget on the old route pairs with which on the new one. That is why the demo uses two families of
tags, `box-$i` for the colour and `title-$i` for the label, instead of one tag for both.

**Why `removeItem` needs a builder.**
Because the two parties disagree on purpose. Your `_items` list drops the element immediately — it
has to, or the next `insertItem`/`removeItem` index would be wrong — while `AnimatedList` still has
to paint that row for the 300 ms it spends fading and shrinking. The list cannot call the normal
`itemBuilder` for it: that builder works by index into `_items`, and the element is no longer there,
so the index would return the wrong row or throw a range error. So `removeItem` asks you to build
the departing row one last time, from the value you kept in a local variable. In the shopping list
that same builder is where `removing: true` swaps the ✕ button for the text `removing…`, which is
exactly how the figure shows a row on its way out.

**`FadeThroughTransition` or `SharedAxisTransition`.**
`SharedAxisTransition` is the one that says two screens are **next to each other in space**: both
the outgoing and incoming child slide along one axis and fade, so the user reads it as travelling
along a line. `FadeThroughTransition` deliberately has no direction — the old child fades out and
the new one fades in and scales up slightly, which says "unrelated content, no spatial relationship".

In this app: `FadeThroughTransition` switches the `NavigationBar` destinations (Inbox, Starred,
Onboarding are peers with no order), and `SharedAxisTransition` with
`SharedAxisTransitionType.horizontal` drives the three-step onboarding, where Back and Next really
are a line the user moves along — `reverse: _reverse` makes Back run the motion the other way.

**T14 · the same screen with `AnimatedGrid`.**
Four changes, all in `ShoppingGridDemo`:

1. `GlobalKey<AnimatedListState>` becomes `GlobalKey<AnimatedGridState>`; `insertItem` and
   `removeItem` keep the same signatures.
2. `AnimatedGrid` requires a `gridDelegate` —
   `SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)` for the two columns.
3. `SizeTransition` had to go. A grid cell's size is fixed by the delegate, so shrinking its height
   does nothing useful; the cell uses `ScaleTransition` + `FadeTransition` instead.
4. The row layout (`ListTile` with a trailing button) became a square cell (`Column` in a `Card`),
   because a cell is roughly as tall as it is wide.

The data handling did not change at all: change the list first, then tell the widget, with the same
index.

**One thing worth recording.** Both `AnimatedList` and `AnimatedGrid` must stay in the tree even
while the list is empty. Swapping them out for the "Nothing to buy yet" message disposes the state
the `GlobalKey` points at, and the first Add then crashes on `_listKey.currentState!`. The empty
message is drawn in a `Stack` above the list instead.
