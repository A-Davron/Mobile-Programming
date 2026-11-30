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
