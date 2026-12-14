# Motion Lab — Lab 13 notes

App: `motion_lab` — a home list with one screen per animation family.
Each part of the lab sheet replaces one `Placeholder` in `HomeScreen.demos` with a real demo.

## Asset sources and licences

| File | Source | Licence |
| --- | --- | --- |
| `assets/lottie/like_button.json` | "Like Button" on LottieFiles, <https://lottiefiles.com/free-animation/like-button-ax754LrkZ0>, creator listed on that page as Bilal Naseer. Downloaded as dotLottie from `https://assets-v2.lottiefiles.com/a/ea177132-a4a2-11ee-a0b7-2786277bf488/BIkRThbZMk.lottie`; the `.lottie` is a zip, and `animations/68b92849-….json` inside it is the file committed here. | **Lottie Simple License (FL 9.12.2020)**, as stated on the animation's page: free to use, including commercially, without attribution. |
| `assets/rive/skills.riv` | Rive's own public sample, `https://cdn.rive.app/animations/skills.riv`, the file used in Rive's Flutter documentation for state-machine inputs. | Rive publishes it on its own CDN for use with the runtimes; Rive states that **Community and Marketplace files are shared under CC BY 4.0** (<https://rive.app/docs/community/community-overview>). Rive publishes no separate licence text for the CDN samples, so credit is given to Rive here. |

Both files were downloaded on 7 December 2026.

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

## Part 5 — Custom and designer-made animations

**Removing `super(repaint: progress)`.**
The wave freezes — and so do the three dots, which use the same trick. The painter still exists and
`progress.value` still changes 60 times a second, but nothing asks the canvas to be painted again,
so the last frame stays on screen.

Setting `shouldRepaint` to `true` does not fix it, because the two do completely different jobs.
`shouldRepaint` is only consulted when the **widget** is rebuilt with a *new painter object*; it
answers "this is a different painter, must I repaint?". Frames produced by an animation never pass
through it. `repaint:` is the listener: `CustomPainter` subscribes to that `Listenable` and marks
itself dirty on every tick. No listener, no ticks, no repaint — whatever `shouldRepaint` returns.

Measured with a counting painter over 30 frames:

| painter | paints after first build | paints after 30 frames |
| --- | --- | --- |
| `super(repaint: progress)` | 1 | 31 |
| no `repaint:`, `shouldRepaint => true` | 1 | 1 |

**`fr`, `ip` and `op` in the Lottie JSON.**
`assets/lottie/like_button.json` has `"fr": 30`, `"ip": 0`, `"op": 41` — frame rate 30 fps, in-point
frame 0, out-point frame 41. Length = (op − ip) / fr = 41 / 30 = **1.3667 s**.

`composition.duration` reports `0:00:01.366000`, and `composition.endFrame` is 40.99. The tiny
difference is because the out-point is the first frame *after* the animation, so the last drawn
frame is 40.99, and 40.99 / 30 = 1.366 s. That is why the duration has to be read in `onLoaded`:
only the JSON knows these three numbers, and `AnimationController` has no duration until it is told.

**One thing a Rive state machine can do that a Lottie file cannot.**
React to the app at runtime. A state machine has typed **inputs** — booleans, numbers and triggers —
and it decides on its own which state to be in and blends between them. In `designer_demo.dart` the
`Level` number input of the `Designer's Test` state machine is set to 0, 1 or 2 from three Flutter
buttons, and the file animates between the three skill levels, including the transition from
whatever state it was already in. A Lottie file is a fixed timeline: the most it can do is be
played, reversed, scrubbed or cut into segments. Any "logic" has to live in Dart, and there is no
blending between two arbitrary points.

**When a `CustomPainter` beats a Lottie file.**

* **File size.** `like_button.json` is 28 KB and `skills.riv` is 77 KB, both shipped in the app
  bundle. `RingPainter` and `DotsPainter` together are about 80 lines of Dart and add nothing to the
  assets.
* **Theme colours.** A painter is handed the colours at build time, so it can take
  `Theme.of(context).colorScheme.primary` and follow light and dark mode or a brand palette for
  free. Colours in a Lottie or Rive file are baked in by the designer; changing them means editing
  the file, a value delegate, or a Rive colour input.
* **Drawing from data.** The ring's sweep *is* a number from the app — 0.75 here, but just as easily
  a download percentage; `DotsPainter` draws `count` dots from a loop. A designer file has a fixed
  number of shapes and no idea what the data is.

The other way round: anything illustrated — a character, a confetti burst, hand-drawn easing — is
far cheaper to receive as a file than to reproduce with `Path` and `Canvas`.

## Checkpoint questions

**1 · One frame of the explicit demo, from the screen refresh to the rotated logo.**

| Step | Object | Where it is created |
| --- | --- | --- |
| The screen is ready for a new frame | the platform's vsync signal, handed to `SchedulerBinding` | Flutter framework |
| The frame callback fires | `Ticker`, created through `SingleTickerProviderStateMixin` and passed to the controller as `vsync: this` | `lib/demos/explicit_demo.dart`, `_ExplicitDemoState` |
| Elapsed time becomes a number from 0 to 1 | `AnimationController` (`_controller`, 2 s, linear in time) | `lib/demos/explicit_demo.dart`, field initialiser |
| That linear value is reshaped | `CurvedAnimation(parent: _controller, curve: Curves.easeInOut)` → `_turns` | `lib/demos/explicit_demo.dart`, field initialiser |
| The listener on `_turns` marks its element dirty | `RotationTransition` (an `AnimatedWidget`) | `lib/demos/explicit_demo.dart`, `build` |
| Only that subtree rebuilds, producing a new matrix | `RenderTransform` (the render object under `Transform.rotate`) | Flutter framework |
| The layer tree is painted and sent to the GPU | `TransformLayer` | Flutter framework |

The `Scaffold`, the app bar and the five buttons are not rebuilt at any point: the only things listening
to the animation are `RotationTransition` and the two `AnimatedBuilder`s.

**2 · Implicit or explicit, one demo each.**

*Implicit* — `ImplicitDemo` (`lib/demos/implicit_demo.dart`). One `_big` flag drives an
`AnimatedContainer`, `AnimatedOpacity`, `AnimatedPadding`, `AnimatedAlign` and
`AnimatedDefaultTextStyle`. The screen only ever needs to go from the current look to a new look, it
never has to reverse, repeat or scrub, and it must handle being interrupted halfway — which an
implicit widget does by itself, starting from whatever value is on screen.

*Explicit* — `ExplicitDemo` (`lib/demos/explicit_demo.dart`). Forward, reverse, repeat, stop and a
slider that sets `_controller.value` by hand. None of that is possible without owning the controller,
and the percentage text and the status line both need the raw value.

Switch from implicit to explicit as soon as you need to control *when* and *how far*: a loop, a
reverse on a second tap, a scrub, a status listener, or several properties on one shared timeline
(the staggered demo). Switch the other way when all of that machinery exists only to move one widget
from A to B — the dispose, the ticker and the `AnimatedBuilder` are then pure cost.

**3 · What a `Tween` decides and what a `Curve` decides.**
The `Tween` decides *which values*: it maps 0 → `begin` and 1 → `end` and interpolates between them,
in whatever type it is (`double`, `Color`, `BorderRadius`, `Offset`). The `Curve` decides *how fast*:
it maps the controller's linear time 0 → 1 onto a different 0 → 1, so the same two endpoints are
reached on a different schedule.

For `Tween<double>(begin: 100, end: 200)` at half the duration (measured, not estimated):

| Curve | `transform(0.5)` | Value |
| --- | --- | --- |
| `Curves.linear` | 0.5000 | **150.00** |
| `Curves.easeIn` | 0.3164 | **131.64** |
| `Curves.easeOut` | 0.6836 | 168.36 |

So with `easeIn` the value is **smaller** — 131.64 against 150. `easeIn` starts slowly and
accelerates, so at the halfway point in *time* it has covered less than half the *distance*; it makes
up the rest in the second half.

**4 · What `Hero` needs, and what `AnimatedList` needs.**

`Hero` needs a **matching `tag` on both routes**, and that tag must be unique within each route
subtree. Flutter looks up the tag on the route being pushed and on the one below it, and flies the
widget between the two rectangles. Without a match there is no error and no flight — the widget
simply appears in its new place, which looks like an ordinary page transition and is easy to
misdiagnose. With two Heroes sharing one tag on the same screen there *is* an error, thrown as the
flight starts: `There are multiple heroes that share the same tag within a subtree.`

`AnimatedList` needs its **own item count kept in step with your data**: change the list first, then
call `insertItem` or `removeItem` with the same index, reaching its state through the
`GlobalKey<AnimatedListState>`. It never reads your list; it only counts. Let the two drift and the
list builds the wrong row or throws a range error, because `itemBuilder` indexes into data that no
longer has that many elements. A second trap, found while building the shopping list: taking the
`AnimatedList` out of the tree for an empty state disposes the state the key points at, and the next
insert crashes on `_listKey.currentState!`.

**5 · Why dispose, and why `vsync`.**

**Dispose** because an `AnimationController` owns a `Ticker`, and a ticker is registered with
`SchedulerBinding` to be called on every frame. If the `State` goes away while the ticker still runs,
nothing unregisters it: in release it keeps receiving frames and holding the closure, the state and
whatever that captures — a leak that grows each time the screen is opened. In debug the framework
catches it for you:

```
_ExplicitDemoState#9e69e(ticker active) was disposed with an active Ticker.
… The Ticker must be disposed before calling super.dispose().
```

**`vsync`** because the ticker has to come from something that knows whether this widget is visible.
The `TickerProvider` gives the controller a ticker tied to this `State`'s position in the tree, which
lets Flutter **mute** it when the screen is covered or the route is inactive. Without it, every
animation in every pushed-away screen would keep computing frames and draining the battery, and
`repeat()` on a hidden screen would run forever. It also ties the ticker's lifetime to the `State`,
which is what makes the dispose error above possible in the first place.
