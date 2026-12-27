# Verbier on Prism 4.6.0

[Prism](https://github.com/stoplightio/prism) 4.6.0 (November 2021) started refusing requests that have a `Content-Type` header but no body ([#1939](https://github.com/stoplightio/prism/issues/1939)). This tests whether requests suggested by Claude help [Verbier](https://github.com/pantalldev/verbier) catch a bug like that.

**Result: the suggestions got the release blocked, but for a deliberate change next to the bug. The reported bug itself was missed.** A [second attempt](#second-attempt) missed it too.

| Requests | Replayed | Differences | Verbier's decision |
|---|---|---|---|
| Prism's documented examples only | 17 | 0 | Release allowed |
| With Claude's suggestions | 77 | 1 | Release blocked |
| 4.5.0 compared with itself | 77 | 0 | Release allowed |

The one difference: a plain text body sent to `POST /no_auth/pets` used to get a 422 and now gets a 415. Prism's changelog lists that as an intended change. The bug has the same cause, but it needs a request with a JSON content type and no body, and none of the 60 suggestions was one.

So a reviewer would have been stopped and pointed at the right part of the app, with no example of the bug. That is better than nothing and is not a catch.

## Second attempt

Verbier later gained a feature in which Claude reads a change and writes requests aimed at it. Here Claude read 4.6.0 and its differences from 4.5.0, and wrote 25 requests, which are in `verbier/aimed.json` unedited.

**It missed the bug again.** The release was blocked with 5 differences, all of them the same deliberate change: a body in an unsupported format now gets a 415. Two requests came close, with an empty body and an unsupported format. None sent a JSON content type with no body to an address that worked before, which is what the bug needs.

That is despite an advantage. The general instructions Claude gets were written after the first miss was known, and one of the things they mention is headers sent without a body.

## How it was set up

1. `verbier/recording.json` has all 18 requests to a single Prism server in the `curl` examples of the 4.5.0 docs. One asks for a random reply, so Verbier left it out: it gets a different answer each time from the same version.
2. `verbier/suggested.json` has 60 requests from Claude (`claude-opus-5-6`), made once with `npm run suggest` in Verbier and not edited. That Claude could read 4.5.0's source and nothing else, and wasn't told that a bug existed.
3. Everything was [committed before the first run](https://github.com/pantalldev/verbier-prism/commits/main).
4. Both versions are Prism's official images, pinned by digest, with only the example API and the requests added.
5. `confirm.sh` triggers the bug directly: 4.5.0 answers 200 and 4.6.0 answers 415. It is separate from Verbier's test.

## What this doesn't show

- It's one release, chosen because its bug was already known, so it isn't a catch rate.
- Claude may have seen Prism's public issues in training. If so, it didn't help here.
- The person choosing the test knew about the bug. The instructions Claude gets are general and mention headers and body formats, among other things.

[The first run](https://github.com/pantalldev/verbier-prism/actions/runs/52016581309) and [the second attempt](https://github.com/pantalldev/verbier-prism/actions/runs/52036725157) have the full logs, and `results/` has the saved output. `PRISM-LICENSE` covers `petstore.oas3.yaml`, which comes from Prism.
