# Lab 11 — Fetch, Parse, Emit: Notes

## Part 1 — Setup and your first request

`dart run bin/peek.dart` output:

```
200
Essence Mascara Lash Princess
_Map<String, dynamic>
```

### In `product.json`, find a number, a list of strings, a nested object and a list of objects

| Kind | Field | Example |
|---|---|---|
| Number | `price` (also `rating`, `stock`, `weight`) | `9.99`; note `weight` is `4`, an integer |
| List of strings | `tags` (also `images`) | `["beauty", "mascara"]` |
| Nested object | `dimensions` (also `meta`) | `{"width": 15.14, "height": 13.08, "depth": 22.99}` |
| List of objects | `reviews` | `[{"rating": 3, "comment": "...", "date": "...", "reviewerName": "...", "reviewerEmail": "..."}, ...]` |

### What does `/products/0` return?

Status **404 Not Found**, with a JSON body:

```json
{"message":"Product with id '0' not found"}
```

The error response is still valid JSON. That is why the status code must be checked before parsing: otherwise this body would be passed to `Product.fromJson` and crash on missing keys.

## Part 2 — Models from JSON

All four models (`Dimensions`, `Product`, `Review`, `ProductPage`) are written by hand in `lib/models/`.

**Decision for missing `tags` (T6):** a missing `tags` key becomes an **empty list** (`?? const []`). "No tags" and "empty tags" mean the same thing to the UI, so the field stays a non-nullable `List<String>` and widgets never need a null check. The same rule is used for `reviews`. A missing `brand` becomes `null`, because there is no sensible default brand.

### What happens with `json['price'] as double` when the server sends `10`?

`jsonDecode` turns `10` into an `int`, and an `int` is not a `double` in Dart. The cast throws
`TypeError: type 'int' is not a subtype of type 'double' in type cast`.
The error is found at **run time**, not compile time: `json['price']` is `dynamic`, so the compiler cannot know what the server will send. It works for `9.99` and crashes only for products whose price is a whole number. The fix is `(json['price'] as num).toDouble()`, which accepts both.

### Why test `fromJson` with a saved file instead of a live request?

- **Repeatable:** the file never changes, so the expected values (title, price, 3 reviews) stay true. Live data can change at any time.
- **Isolated:** a failure means the parser is wrong, not that the network, the server or DummyJSON was down.
- **Fast and offline:** it runs in milliseconds, works in CI and on a plane, and puts no load on the server.
- **Edge cases on demand:** a hand-written map can test missing or odd fields that the live server may never send.

## Part 4 — A Cubit for the list

- `lib/cubit/products_state.dart` / `products_cubit.dart`: sealed `ProductsLoading`,
  `ProductsError`, `ProductsLoaded` (with `hasMore`, `isLoadingMore`,
  `loadMoreError`). `load()` (also Retry), `refresh()` (pull to refresh, keeps
  the list on screen) and `loadMore()`.
- **Load more guard (T11):** `loadMore()` returns early unless the state is
  `ProductsLoaded`, `hasMore` is true and `isLoadingMore` is false. It emits
  `isLoadingMore: true` *synchronously* before the request, so a second tap in
  the same frame already sees the flag and sends nothing. A failed page keeps
  the products already shown and shows the error as a snack bar.
- `lib/cubit/details_state.dart` / `details_cubit.dart` (T12): their own sealed
  states; the details screen creates the Cubit with `BlocProvider`, so it is
  closed when the screen is popped.
- `main.dart` wraps the app in one `RepositoryProvider<ProductApi>`; every
  Cubit gets the API through `context.read<ProductApi>()`.
- Tests (T13) in `test/products_cubit_test.dart`: success, failure, load more
  with a double tap (only one request leaves), and the details Cubit.
  `test/products_screen_test.dart` checks the row text, *Load more (1 of 194)*,
  the thumbnail error icon and the Retry state.

### Q: Add `?delay=3000` to the list request. Leave the screen during the wait: what would happen without the `isClosed` check?

When the user leaves, `BlocProvider` calls `close()` on the Cubit. The request
is still running, and three seconds later the `await` returns and the Cubit
tries to `emit(ProductsLoaded(...))` on a closed Cubit. That throws
`StateError: Cannot emit new states after calling close`. Nothing on screen
breaks — the screen is already gone — but the error lands in the console as an
unhandled exception in the zone, and in a test or with error reporting it
counts as a crash. With `if (isClosed) return;` the late answer is simply
dropped. (The HTTP request itself is not cancelled; only its result is ignored.)

### Q: Why does the test use `isA<…>()` instead of `ProductsLoaded([...])`? What would you add to the state class to compare by value?

Dart compares objects by identity unless `==` is overridden. The Cubit builds
a new `ProductsLoaded` and a new `List<Product>` every time, so
`ProductsLoaded([...]) == ProductsLoaded([...])` is false even with identical
data, and `expect` would fail. `isA<ProductsLoaded>()` checks only the type,
and `.having(...)` checks the fields we care about.

To compare by value, override `operator ==` and `hashCode` in every state
(and in `Product`, because the list holds products), comparing lists with
`listEquals` — or extend `Equatable` from the `equatable` package and list the
fields in `props`. A `const` state with no fields (like `ProductsLoading`) is
already equal to itself because `const` instances are canonical.

## Part 5 — A Bloc for search

- `lib/bloc/search_event.dart`: `SearchSubmitted(query)`, `SearchCleared`.
- `lib/bloc/search_state.dart` (T14): five sealed states — `SearchIdle`,
  `SearchLoading`, `SearchResults(products)`, `SearchEmpty(query)`,
  `SearchError(message)`.
- `lib/bloc/search_bloc.dart`: `on<SearchSubmitted>(…, transformer: restartable())`.
- `lib/screens/search_screen.dart`: a `TextField` in the app bar that adds
  `SearchSubmitted` on submit, a clear button that adds `SearchCleared`, and one
  designed view per state (hint for idle, spinner, `ProductTile` list, "No
  products match …" for empty, message + Retry for error). Opened from the
  search icon on the Products screen; tapping a result opens the details screen.

### T15 — proving the cancel

`ProductApi.search` takes an optional `delay`, sent as DummyJSON's `delay`
parameter (checked: `/products/search?q=phone&delay=3000` answers after ~4 s).
For the demo set `t15SearchDelay` in `lib/bloc/search_bloc.dart` to
`Duration(seconds: 3)`, search **phone**, then immediately **laptop**, and put it
back to `null` afterwards.

**What we saw** (web build in Chrome, live DummyJSON, delay 3 s):

| Time after submitting "phone" | Screen |
| --- | --- |
| ~0.5 s | Field "phone", spinner |
| ~1.0 s — "laptop" submitted | Field "laptop", spinner |
| ~4.4 s — the phone answer arrives over the network | nothing changes |
| ~6.5 s and ~10.5 s | Field "laptop", only the 5 laptop results: Apple MacBook Pro 14 Inch Space Grey, Asus Zenbook Pro Dual Screen Laptop, Huawei Matebook X Pro, Lenovo Yoga 920, New DELL XPS 13 9300 Laptop |

The phone results never appeared, not even briefly. The same run against the
live API from a test logged `4 ms SearchLoading` and then only
`4419 ms Results: Apple MacBook Pro 14 Inch … New DELL XPS 13 9300 Laptop`.

Expected and proven in `test/search_bloc_test.dart` ("restartable: a slow
"phone" is cancelled by "laptop""): the spinner stays up, then only the laptop
results appear (Apple MacBook Pro 14 Inch, Asus Zenbook Pro, Huawei Matebook X
Pro …). The phone answer still arrives over the network, but its handler was
cancelled, so its `emit` is ignored and it never replaces the laptop list.

## Checkpoint questions

### 1. Trace one product from the HTTP response to a row on screen.

| Step | Type | File |
| --- | --- | --- |
| `_client.get(uri)` returns the response | `http.Response`, body is a JSON `String` | `lib/data/product_api.dart` (`_get`) |
| Status checked, then `jsonDecode(response.body)` | `Map<String, dynamic>` | `lib/data/product_api.dart` (`_get`) |
| `ProductPage.fromJson` → `Product.fromJson` for each item | `ProductPage` holding `List<Product>` | `lib/models/product_page.dart`, `lib/models/product.dart` |
| `getProducts()` returns it to the Cubit | `Future<ProductPage>` | `lib/data/product_api.dart` |
| `emit(ProductsLoaded(page.products, total: …))` | `ProductsState` (`ProductsLoaded`) | `lib/cubit/products_cubit.dart` |
| `BlocBuilder` + `switch (state)` picks the list | `List<Product>` | `lib/screens/products_screen.dart` |
| One `ProductTile(products[i])` | `Product` → `Text('$9.99 · ★ 2.6')`, `Image.network(thumbnail)` | `lib/screens/widgets/product_tile.dart` |

### 2. Which errors can `getProducts` meet, and which state does the user see for each?

Every one becomes an `ApiException`, and the Cubit turns it into
`ProductsError(message)` — the error view with **Retry** (for `loadMore`, the
list stays and the message appears as a snack bar instead):

| Error | Message the user sees |
| --- | --- |
| No answer within 10 s (`TimeoutException`) | "The server is taking too long to answer. Please try again." |
| No network / DNS failure (`http.ClientException`) | "No internet connection. Check your network and try again." |
| Status 404 | "Nothing was found (error 404)." |
| Status 5xx | "The server has a problem right now (error N). Please try again later." |
| Other non-200 status | "The server answered with error N." |
| Body is not JSON, or not a JSON object (`FormatException`) | "The server sent an answer the app cannot read." |
| JSON with the wrong shape — missing key, wrong type (`TypeError` in `fromJson`) | "The server sent data in an unexpected format." |

### 3. When would you choose a Cubit and when a Bloc?

**Cubit** when the UI calls methods and each call simply produces new states:
the product list has `load()`, `refresh()` and `loadMore()`, called one at a
time by buttons; there is nothing to gain from events, and the double-tap case
is handled with one flag in the state.

**Bloc** when the inputs are a stream of events whose *timing* matters, and you
want to control how overlapping events are handled. Search is exactly that:
the user can submit a new query while the old one is still loading, and
`restartable()` cancels the old handler with one line. Doing the same in a
Cubit means tracking a request id or a cancel token by hand. A Bloc also gives
a log of named events (`SearchSubmitted('phone')`), which helps debugging and
testing.

### 4. What does `restartable()` do, and what would the user see with the default transformer instead?

`restartable()` (from `bloc_concurrency`) cancels the running handler of an
event type as soon as a new event of that type arrives, and starts the new
one. The cancelled handler's later `emit` calls are ignored, so an old answer
can never overwrite a newer one.

The default transformer is `concurrent()`: every event gets its own handler and
all of them run in parallel. Search "phone" (slow), then "laptop" (fast): the
user would see the laptop results first, then — when the slow phone answer
finally arrives — the list would **switch to phone results** while the field
still says "laptop". Which list is left on screen depends on which answer
arrives last, not on what the user typed last.

### 5. Why must widgets never call `http.get` or read a `Map` directly? Give two reasons.

1. **Errors and states in one place.** Status codes, timeouts, no network and
   bad JSON are handled once in `ProductApi`, and loading/data/empty/error once
   in the Cubit or Bloc. A widget that calls `http.get` has to repeat all of
   that, and usually forgets a case — which ends in a red error screen or a
   spinner that never stops. It would also fire the request again on every
   rebuild.
2. **Type safety and one place to change.** A `Map` has no types: a typo like
   `json['prise']` or an `int` where a `double` is expected compiles fine and
   crashes at run time in the middle of a `build`. With models, the compiler
   checks every field, and if the server renames a key only `fromJson` changes,
   not every widget that shows it.
3. (Bonus) **Testability.** With the API behind a class with an injected
   `http.Client`, the models, the service and the Cubit/Bloc are all tested
   without a network or a device — 18 tests here. Logic inside widgets can only
   be tested with widget tests against a real or faked server.
