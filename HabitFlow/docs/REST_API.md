# REST API integration

Endpoint authored: `GET https://dummyjson.com/quotes/random`. Public HTTPS endpoint; no API key. Service availability and terms must be checked locally before submission. The endpoint was not called during authoring.

Expected response shape (illustrative schema, not a captured live response):
```json
{"id": 1, "quote": "A quote supplied by the API", "author": "Author name"}
```

`Quote.fromJson` validates an integer id and nonempty string quote/author. Invalid types/empty values throw FormatException. The domain property `text` maps to JSON field `quote`.

`QuoteService.daily`:
1. Parse any saved quote safely.
2. Reuse it if the persisted date equals today's local date unless forced refresh.
3. Issue GET with Accept: application/json and a 10-second timeout.
4. Require HTTP 200 and a JSON object with the validated schema.
5. Cache successful payload before cache-date metadata.
6. On timeout, network/HTTP/parse failure return an older cached quote or local `Quote.fallback` and an honest offline message.
7. Cache-write failure does not discard a successfully fetched quote.

Habit data is never sent to this API. The HTTP request reveals ordinary network metadata such as the client's IP to the service. SQLite operation remains independent of the API. A client injected into QuoteService allows mock HTTP tests without network access. HabitProvider exposes loading state and a refresh action. The loading indicator does not block the habit list.
