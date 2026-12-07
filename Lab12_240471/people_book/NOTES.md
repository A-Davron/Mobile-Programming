# Lab 12 — People Book: Lab Notes

## Part 1 — Setup and your first request

**Run `peek.dart` twice. Are the three people the same? Remove `seed` and run it twice more. What changed, and why does a seed matter for paging and for tests?**

With `seed=lab12` both runs printed the same three people (Douglas, Ibralina, ایلیا) and
`info` echoed `seed: lab12`. Without a seed every run returned different people
(e.g. Amelia, Liam, Wendolin, then Quim, Barış, Amber) and `info.seed` was a new random
string each time (`f4a73e363548340d`, `ae8dc693fc61184a`). The seed is what ties pages
together: `page=2` only means "the next 20 after page 1" if both requests use the same
seed — otherwise every page is a fresh random set and duplicates/gaps are possible. For
tests, a seed makes the response repeatable, so a saved fixture and assertions on names
stay valid.

**In `people.json`, find an object nested two levels deep, a number that is sent as a string, and a value you could use as a unique id for a person.**

- Nested two levels deep: `location.street` (`{"number": 3167, "name": "W 6th St"}`),
  also `location.coordinates` and `location.timezone`.
- Number sent as a string: `location.coordinates.latitude` / `longitude`
  (e.g. `"87.3217"`, `"-113.9607"`).
- Unique id: `login.uuid` (e.g. `42f5dc11-3943-49d6-8f79-581949b5c22f`). `id.value` is not
  usable — for some nationalities it is `null` (the Iranian person has
  `{"name": "", "value": null}`).

**Request `results=20` with `nat=us,gb,nl` and print the `runtimeType` of every `postcode`. Which types do you see?**

Both `int` and `String`. US postcodes come back as numbers (`42973`), GB and NL postcodes
as strings (`"EH5 2SL"`, `"7032 UG"`). So the model cannot use `as int` or `as String`;
it must accept both (e.g. `.toString()`).

**Add `gender=female` to the seeded request. Is the filter respected together with a seed? Record what you saw.**

No. With `seed=lab12&gender=female` the API returned the same three people as before,
including two males (Douglas — male, Ibralina — female, ایلیا — male). The seed fully
determines the result, and filters like `gender` are ignored when a seed is given.

**Look at `info`. There is no `total`. What does that mean for a Load more button?**

`info` only has `seed`, `results`, `page` and `version`. Without a total we cannot know
when the list ends or show "20 of N" — the generator has no end. So "Load more" just asks
for `page + 1` with the same seed and can always be shown; the label can only show how
many people are loaded so far (e.g. "Load more (20 shown)").

## Part 2 — Models and the API service

**`coordinates.latitude` arrives as `"-69.8246"`. What happens with `as double`? What is the right call?**

`as double` is a cast, not a conversion. The value is a `String`, so it throws at runtime:
`type 'String' is not a subtype of type 'double' in type cast`. The right call is to parse
it: `double.parse(value)`. `Person._toDouble` also accepts a `num` in case the API ever
sends a real number, and turns anything else into a `FormatException`, which `PeopleApi`
reports as an `ApiException`.

**The response also contains `login.password` and its hashes. Your model ignores them. Why is ignoring every key you do not need the right default?**

- Safety: passwords, salts and hashes are secrets. A key the model never reads cannot be
  logged, shown or saved to the database in Part 5 by mistake.
- Robustness: every key you read is one more place the app can crash when the API changes
  a type or drops a field. Unused keys can change without breaking the app.
- Size: `inc` already asks the server for fewer fields, and the flat model plus the
  database row stay small, holding only what the screens show.

## Part 3 — A Cubit for the people list

**Retry keeps the seed and pull to refresh changes it. Why is that the right behaviour for each?**

- Retry answers "the request failed, try the same thing again". The user did not ask for
  different people, so the list after a retry must be the one they were about to see.
  Keeping the seed also keeps paging consistent: page 2 still continues page 1.
- Pull to refresh means "show me something new". With the same seed the API would return
  exactly the same people, so refresh would look broken. A new seed
  (`DateTime.now().millisecondsSinceEpoch`) gives a new random set and starts again at
  page 1.

**Lab 11 needed a second request for details and this lab does not. What in the two APIs explains the difference?**

The Lab 11 API (dummyjson) has a "get one by id" endpoint (`/products/{id}`), so the list
only needed a summary of each item and the details screen fetched the full record by id
with its own request. randomuser.me has no "get by id"
endpoint at all, and every list response already contains the complete person (name,
email, phone, location, dob, pictures, ...). So the `Person` from the list already holds
everything the details screen shows, and it is simply passed to the screen.

## Part 4 — Settings with shared_preferences

**What belongs in shared_preferences and what does not.**

| Value | Belongs? | Reason |
| --- | --- | --- |
| The theme (`darkMode`) | **Yes** | One boolean, needed synchronously before the first frame is built, and harmless if someone reads it. |
| A login token | **No** | `shared_preferences` is a plain file with no encryption — on Android it is readable XML, and it can end up in a cloud backup. A credential belongs in `flutter_secure_storage` (Keystore / Keychain). |
| 500 favourite people | **No** | Structured records that must be searched, counted, sorted and updated one at a time. Preferences have no queries: the whole list would have to be encoded, rewritten and re-parsed on every single change. That is SQLite's job. |
| The last seed | **Yes** | One short string, read once at startup, with a sensible default if it is missing. |

**Misspelling the key in one getter only.**
The compiler says nothing — a key is just a `String`, and `'page_siz'` is as valid as `'page_size'`.
What the user sees depends on which side is wrong: the setter writes `page_size` while the getter
reads `page_siz`, finds nothing, and falls back to the default. So the setting appears to work until
the screen is rebuilt from the store, and after a restart it is always back to 20. Nothing is logged
and nothing throws; the value is simply written to one key and read from another. That is exactly
why the keys here are `static const` fields — a typo in a constant *name* is a compile error.

**Where the values are stored.**
On Android: `/data/data/<applicationId>/shared_prefs/FlutterSharedPreferences.xml` — the file name
comes from `SHARED_PREFERENCES_NAME = "FlutterSharedPreferences"` in the plugin. It is plain XML,
one element per value, typed by tag. Every key is written with the plugin's prefix, `flutter.`
(`_prefix = 'flutter.'` in `shared_preferences_legacy.dart`), so the four keys of this app appear as:

```xml
<boolean name="flutter.dark_mode" value="true" />
<int name="flutter.page_size" value="50" />
<string name="flutter.seed">mxdi3jem</string>
<set name="flutter.nationalities">…</set>   <!-- a List<String> -->
```

On iOS the same values land in `NSUserDefaults`, in
`Library/Preferences/<bundle id>.plist`, with the same `flutter.` prefix.

**Uninstall, then install again.**
Everything is gone: the theme is back to light, the page size to 20, no nationalities are selected
and a brand-new seed is generated on the first read, so the app shows a different set of people.
Uninstalling removes the whole app data directory, and the preferences file with it. (The one
exception is Android Auto Backup, which can restore `shared_prefs` from the cloud on reinstall —
another reason not to keep a token there.)

**What changed in the list.** `PeopleCubit` now takes the `SettingsStore`. `load()` sends the stored
page size and nationalities and the saved seed; `refresh()` writes a new seed before loading, so the
new people survive a restart too. Verified with a `MockClient` that records the URL:

```
https://randomuser.me/api/1.4/?seed=mxdi3jem&page=1&results=50&inc=…&nat=us%2Cgb
```

and the same seed, page size and nationalities come back from a second `SettingsStore` built after
a simulated restart.
