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
