# CORRECTION: `v12/discover` returns HTTP **200** carrying an S3 `NoSuchKey` error — the status code lies

**Evidence class: OBSERVED.** 2026-11-28, live GB account, 780G + Instinct.
Owner-authorised read-only probing.

**Requests: 4 of a 10 cap** for this specific correction (three version reads on
`clcloud`, one host comparison). ≥2 s between requests to the same host, enforced
by the harness. Methods: `GET`. No token exchange.

**This file exists because the finding beside it in this directory was wrong and
the wrong version must remain visible.** See §4.

---

## 1. The observation

`GET https://clcloud.minimed.eu/connect/carepartner/v{v}/discover/android/3.6`
with a **valid** bearer token:

| version | status | bytes | body |
|---|---|---|---|
| **v11** | 200 | 20,345 | `{"config":"android,3.6","supportedCountries":[…]}` — a real document |
| **v12** | **200** | **282** | **`<Error><Code>NoSuchKey</Code>…` — an S3 error** |
| **v13** | 200 | 20,256 | a real document |

**`v12/discover` does not exist, and the server says so in XML while returning
HTTP 200.**

```
<?xml version="1.0" encoding="UTF-8"?>
<Error><Code>NoSuchKey</Code>
<Message>The specified key does not exist.</Message>
<Key>android/3.6</Key>
<RequestId>…</RequestId><HostId>…</HostId></Error>
```

**OBSERVED.** The status is 200; the payload is an object-store miss.

## 2. Why this matters beyond one document

This is a **status-code oracle failure on the `clcloud.*` data leg**, and the repo
has already established elsewhere that `clcloud.*` status codes are not
trustworthy (`docs/09` Oracle A: the 403 line there is uniform and carries
`x-amzn-errortype` instead). This adds a second, sharper case:

> **A `200` from `clcloud.*` does not mean the route resolved or the object
> exists. It can mean the origin returned the request to a bucket that has no such
> key, and S3 answered with an error document at HTTP 200.**

**Any future pass that scores a `clcloud.*` route by status alone is unsound.**
The discriminator is the **body**, not the code: a real `discover` document is
~20 KB of JSON beginning `{"config":"android,`, and anything under ~1 KB or
beginning `<?xml` is a miss.

## 3. The host matters, and conflating the two hosts produces a false negative

The same path on the **metadata** host is a flat 404:

| host | v12/discover | meaning |
|---|---|---|
| `clcloud.minimed.eu` | **200** + S3 NoSuchKey XML | object miss at the origin, status lies |
| `carelink.minimed.eu` | **404**, empty body | route not served on the metadata host |

Neither is "the document exists". Both are "it does not". **But they are different
answers, and a pass that reads only one host can draw the wrong conclusion about
the other.** See §4 — that is exactly what happened.

## 4. ⚠ The correction: the finding beside this one called it a 404 and stopped

`findings-log/2026-11-28-account-gated-closures/FINDINGS.md` §3 records:

> `v12/discover/android/3.6` → **404**. … It is not token-blocked: with a valid
> token the document **does not exist** at v12.

**The verdict is right and the evidence is wrong.** That probe requested the path
on `carelink.minimed.eu` — the country-settings and identity host — instead of
`clcloud.minimed.eu`, which is where `discover` lives. A 404 from the metadata
host says nothing about the data host.

It was also **not a 10-request sweep**: two extra reads were spent establishing
that the difference is `200`-with-an-error-body on one host and `404` on the
other. The earlier file's request count is therefore understated by two.

**This is the second wrong-host error the same day.** An earlier pass sent
`GET /connect/carepartner/v2/users/me` and got 403; the correct path is
`/patient/users/me` on `carelink.minimed.eu`. Both errors share one cause: the two
hosts serve different halves of the same API and are easy to swap.

**Rule worth recording for the next pass:** `carelink.*` carries
`/patient/*` (identity, config, monitor, m2m); `clcloud.*` carries
`/connect/carepartner/*` (the data legs and `discover`). A 4xx from the wrong half
is not evidence about the right half.

## 5. What this closes and what it does not

**Closes:** the `docs/10` row "The `v12/discover` document's contents — block on a
token". It is not token-blocked and there are no contents; it does not exist.

**Does not close:** why the versions split this way. v11 and v13 both serve a real
document, v12 serves an object miss. Whether that is a deployment gap, a
rollback, or a deliberate removal is **UNKNOWN** — the payload carries an S3 host
ID but no version or build stamp that would date it.

**Does not change:** the version-axis finding for `display/message`, where v11,
v12 and v13 all serve data. Those are different route families and this file says
nothing about them.

## 6. Not established

- Whether the `NoSuchKey` is stable across time or was mid-deployment when read.
- Whether v12/`discover` is served on the `-trials` host (not probed).
- Whether the same 200-with-error-body pattern affects other `clcloud` paths —
  **this is worth a bounded sweep**, because it would invalidate status-only
  scoring of the whole data leg.

[source: findings-log/2026-11-28-account-gated-closures/CORRECTION-v12-discover.md]
