# Area CS — third-party consumer reads of the nine unread `lastAlarm` members, and offline `version` / `pnpId` semantics

**Claim:** #334 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

## 0. Accounting, stated before the finding

**0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS lookup, no fetch of any
kind, no token, no browser session. The only I/O was reading local source files and
writing this log. There is **no `results.jsonl` in this directory on purpose** — a
zero-request pass has no request ledger. No capture or binary body is committed with
this log.

**Delay:** none applies — with **0 requests** there is no same-host pair, so the
repo's `≥2 s` spacing rule is vacuous here and no delay was measured or claimed.

The repository's mandatory PR gate separately re-runs the pinned 05 suite; those
harness requests are **not** part of this research pass's cap and support no claim
here.

## 1. Scope, commits, and evidence class

This is an audit of **two local third-party consumer working trees**. BO §6 named
exactly these two consumer trees and no other: carelink-bridge and xDrip
[source: findings-log/2026-12-15-area-bo-lastalarm-members/FINDINGS.md §6].

| consumer | local checkout | commit id (git resolved) | tree state at audit |
|---|---|---|---|
| carelink-bridge | local checkout (path omitted per §7 scrub convention) | `0491d6c48e833964ef15b6d75d6743f737a98bdf` | `git rev-parse --verify HEAD` resolved; tracked files match HEAD (`git diff --exit-code HEAD -- src/types/carelink.ts src/last-alarm.ts` exited 0); 3 untracked `scratch-*.ts` files present and excluded (they declare none of the nine members) |
| xDrip | local checkout outside this repository (path omitted per §7 scrub convention) | `366c97a8de5fe644b20910ab008da98a07391c7b` | `git rev-parse --verify HEAD` resolved; `git status --porcelain` empty; all audited files tracked |

Two files are in the `git ls-files` set of carelink-bridge (`src/types/carelink.ts`,
`src/last-alarm.ts`, `src/types/nightscout.ts`) and four xDrip model files are tracked
(`Alarm.java`, `Notification.java`, `ActiveNotification.java`,
`ClearedNotification.java`).

**Evidence class: SOURCE-OBSERVED, consumer-side.** Every claim below is a static
reading of consumer source at the commit ids above. It is **evidence about those
consumers only**, not about Medtronic's wire, not a vendor definition, and not
OBSERVED of any live response. The checkout paths are local working-tree facts;
both commit ids were resolved by `git rev-parse --verify HEAD` in the respective
checkout, so the ids are cited; no claim here is made about an uncommitted state of
any tracked file.

## 2. Counting rule, fixed before the count

A member is **READ** only where tracked consumer source at the cited commit accesses
it as a property of the consumer's `lastAlarm` object — in carelink-bridge
`alarm.<field>` (where `alarm` is `CareLinkAlarm`) or `n.<field>` on a matched
notification only when paired with an `alarm.<field>` read; in xDrip
`alarm.<field>` / `recentData.lastAlarm.<field>` where the object is `Alarm` — or
where an accessor on that model returns the field.

**A declaration is not a read.** A type or field declaration (`version: number;`,
`public long version;`) records the field's name and type only; it is not an access
to a value and is never counted as READ. A same-named field on another model is
counted separately and is not a `lastAlarm` read: carelink-bridge's `sgs[]`,
`markers[]`, `notificationHistory[]`, `CareLinkSG`, `CareLinkActiveInsulin`,
`CareLinkBgLimit` and `CareLinkMedicalDeviceInformation`; xDrip's `SensorGlucose`,
`Marker`, `RecentData`, `ConnectData`, `ActiveInsulin`, `Limit`,
`DisplayMessageMetadata`, `Notification`, `ActiveNotification`,
`ClearedNotification`. Deserialization (Gson / `JSON.parse`) populates fields; it is
not a read under this rule. The one accessor found is xDrip
`Notification.getMessageId()` (reads `Notification.messageId`, not `Alarm.messageId`).

**Default value.** No explicit initializer or default value is written for any of
the nine in either consumer's models. carelink-bridge is TypeScript: absent optional
fields are `undefined`; required fields (`version: number`) have no runtime default
in the type. xDrip is Java: fields without initializers carry only the language's
implicit default (`0` / `0L` / `null`), not an authored value or sentinel.

Static property-access grep cannot see reflection or a dynamically computed key
(INFERRED); no consumer code was executed and no runtime observation was made.

## 3. Declaration files and asserted digests

### 3.1 carelink-bridge (`0491d6c48e833964ef15b6d75d6743f737a98bdf`)

| file | sha256 | role / declared members |
|---|---|---|
| `src/types/carelink.ts` | `7ba592a31bc25dbb970c3240e4450e9b8739a8ad81deea96bc1753bb79b07c73` | CareLink alarm/notification/device models. `CareLinkAlarm` declares `version: number` `:56`, `messageId?: string` `:93`, `referenceGUID?: string` `:95`, `instanceId?: number` `:97`, `sg?: number` `:106`, `pumpDeliverySuspendState?: boolean` `:119`, `alertSilenced?: boolean` `:120`. `CareLinkNotification` (notificationHistory entry, not `lastAlarm`) declares `referenceGUID: string` `:130`, `instanceId: number` `:137`, `messageId: string` `:138`, `sg?: number` `:140`, `alertSilenced?: boolean` `:141`, `pumpDeliverySuspendState?: boolean` `:142`, `relativeOffset?: number` `:143`. `CareLinkSG` declares `sg: number` `:2`, `version: number` `:9`, `relativeOffset?: number` `:43`. `CareLinkActiveInsulin` declares `version: number` `:63`. `CareLinkBgLimit` declares `version?: number` `:369`. `CareLinkMedicalDeviceInformation` declares `pnpId?: string` `:444`. `CareLinkData` declares `lastAlarm?: CareLinkAlarm` `:315`. |
| `src/types/nightscout.ts` | `b415baf4f4e3be4ec1df7a54656081fc9c083c3acc28677a07832983d41887fe` | Nightscout output annotation, **not** a CareLink alarm model: declares `sg?: number` `:51` on `NightscoutLastAlarmAnnotation`. Recorded for completeness; not counted as a `lastAlarm` declaration. |

Declaration line numbers in the BO log for the bridge are **stale against this
checkout**: BO §6 records `pnpId` at `:437` and the `CareLinkAlarm` members at
`:86`, `:88`, `:90`, `:99`, `:112`, `:113`; at commit `0491d6c4` the same fields are
at `:444`, `:93`, `:95`, `:97`, `:106`, `:119`, `:120` respectively (the file is
tracked and matches HEAD). This log uses the checked-out lines.

### 3.2 xDrip (`366c97a8de5fe644b20910ab008da98a07391c7b`)

The `lastAlarm` field in xDrip is typed **`Alarm`**, not `Notification`:
`RecentData.java:123` (`public Alarm lastAlarm;`) and `ConnectData.java:46`
(`public Alarm lastAlarm;`). `Notification` is the `notificationHistory` entry
model (`ActiveNotification extends Notification`, `ClearedNotification extends
Notification`; `NotificationHistory.java:7–8`). BO §6 cited `Notification.java`
for the xDrip fields; it did not list `Alarm.java`, which is the class that models
the `lastAlarm` object and declares six of the nine names (`version`, `instanceId`,
`messageId`, `sg`, `pumpDeliverySuspendState`, `referenceGUID`).

All paths below are under
`app/src/main/java/com/eveningoutpost/dexdrip/cgm/carelinkfollow/message/` unless
shown otherwise.

| file | sha256 | role / declared members |
|---|---|---|
| `Alarm.java` | `af72856752c41fda3dea2a32c4d08ee930c1b1716993dad5f9bb81232da4bd87` | **`lastAlarm` model.** Declares `long version` `:24`, `Integer instanceId` `:25`, `String messageId` `:26`, `Integer sg` `:27`, `Boolean pumpDeliverySuspendState` `:28`, `String referenceGUID` `:29`. Also declares non-nine `code` `:17`, `datetime` `:19`, `type` `:21`, `flash` `:22`, `kind` `:23`. |
| `Notification.java` | `b577c875042126be538ec548223a9c31538b0eabe3321ed8ce68f9aa307db3d6` | notificationHistory entry model (not `lastAlarm`). Declares `int instanceId` `:14`, `String messageId` `:15`, `String pumpDeliverySuspendState` `:16`, `String pnpId` `:17`, `int relativeOffset` `:18`; accessor `getMessageId()` `:20–27` returns `messageId` or `faultId`. |
| `ActiveNotification.java` | `7af0fe30a2fc7c283fb50705d28bfac49a050b48297665c8193846b78ec49c7d` | extends `Notification`; declares `Boolean alertSilenced` `:12`. |
| `ClearedNotification.java` | `b8c521937ca24876cb7a1fec66dc86fb8eb6e5ee960abe743bcec83b875d4f92` | extends `Notification`; declares `String referenceGUID` `:10`. |
| `RecentData.java` | `8b6ffa37224e99312564b94403ec506998efde5e82a6b5757d106230cc86dc30` | holds `lastAlarm` `:123`; declares top-level `int version` `:88`. |
| `SensorGlucose.java` | `37bef25d747afbd63e23b2a0d5b5c768dfc47e074a3c1c214f0fb1425edba0a7` | declares `Integer sg` `:17`, `int version` `:22`, `int relativeOffset` `:24`. |
| `Marker.java` | `47d5f865f66e95860421a728c3aa89480267ee8eaa994d1cfce8718aff80071c` | declares `int version` `:32`, `Integer relativeOffset` `:38`. |
| `ConnectData.java` | `d143c00d97d060c52ef3c6f61b1dd58ccf2262eb33418d0ea3325f275fed5c11` | holds `lastAlarm` `:46`; declares `long version` `:15`. |
| `ActiveInsulin.java` | `277d61de2644896fe5cac547357f7ff1b429bc5b2c6e6e24d29316d7c24c9835` | declares `long version` `:16`. |
| `Limit.java` | `03bc3a2cffb2d46066f23bc13dfa40bf70c2e6a3b5e5da761fd4132ca2a2e6db` | declares `int version` `:9`. |
| `DisplayMessageMetadata.java` | `68ede2ca6608b289a3a6b33058cb68fb50618b19a888a67d6de8780e63d638f2` | declares `Long version` `:6`. |

Read-witness files also digested: `TextMap.java`
`341784e811c05751e1fdf6acfa51b646e25d01a41337924b963374fa4e3b612d` (`:308`
reads `alarm.kind` and `alarm.code`; `:313` reads `notification.messageId`),
`CareLinkDataProcessor.java`
`10cedb6e9694f4fd0e36952434bc4413dc774510a259bbc5c64f2987eb7d8cf4`,
`CareLinkClient.java`
`2e3f29ba9ba178ebf733446452f2f688258455e0aababa7694d7c24c25506ae6`.

## 4. Read / not-read matrix — all nine members, per consumer

`YES` in a read cell is a `file:line` property access in tracked source; `no` means
no access found on the consumer's `lastAlarm` model. A declaration alone is never a
read.

| member | carelink-bridge `lastAlarm` declaration | carelink-bridge read? | bridge default | xDrip `lastAlarm` (`Alarm`) declaration | xDrip read? | xDrip default |
|---|---|---|---|---|---|---|
| `instanceId` | `src/types/carelink.ts:97` (`instanceId?: number`) | **YES** — `src/last-alarm.ts:433–434`: `alarm.instanceId !== undefined` then `all.find((n) => n.instanceId === alarm.instanceId)` (fallback match in `notificationHistory`) | none (`undefined` if absent) | `Alarm.java:25` (`Integer instanceId`); also `Notification.java:14` (`int instanceId`, notificationHistory model) | **NO** — no `alarm.instanceId` access; declaration only (and `Notification.instanceId` is never read either) | no explicit initializer; Java implicit `null` on `Alarm` (`0` on `Notification`'s `int`) |
| `messageId` | `src/types/carelink.ts:93` (`messageId?: string`); also `CareLinkNotification:138` | **NO** — no `alarm.messageId` access in tracked `src/` or `test/`; occurrences are comments `src/types/carelink.ts:111`, `src/last-alarm.ts:322` and fixture assignments in `test/last-alarm.test.ts:487,503,583` | none | `Alarm.java:26` (`String messageId`); also `Notification.java:15` (`String messageId`) | **NO on `lastAlarm`** — no `alarm.messageId` access. Adjacent non-`lastAlarm` read: `Notification.getMessageId()` reads `Notification.messageId` at `Notification.java:21–22`, called for active/cleared notifications at `CareLinkDataProcessor.java:252,259` | no explicit initializer; implicit `null` |
| `sg` | `src/types/carelink.ts:106` (`sg?: number`); also `CareLinkNotification:140` | **YES** — `src/last-alarm.ts:470–471`: `typeof alarm.sg === 'number' && Number.isFinite(alarm.sg) && alarm.sg > 0 ? alarm.sg : undefined`, published on the annotation only when positive | none; comment `:464–468` says absent is never defaulted | `Alarm.java:27` (`Integer sg`); also `SensorGlucose.java:17` (`Integer sg`) and `SensorGlucose.sg` is read in the reading path `CareLinkDataProcessor.java:100,114,116` | **NO on `lastAlarm`** — no `alarm.sg` access | no explicit initializer; implicit `null` |
| `pumpDeliverySuspendState` | `src/types/carelink.ts:119` (`pumpDeliverySuspendState?: boolean`); also `CareLinkNotification:142` | **NO** — declaration + comment `src/types/carelink.ts:108–118` ("DEAD on the 780G generation", observed `false`) only; no property access | none | `Alarm.java:28` (`Boolean pumpDeliverySuspendState`); also `Notification.java:16` (`String pumpDeliverySuspendState` — declared `String` on the notification model, a type difference between the two models) | **NO** — no access anywhere in `carelinkfollow` | no explicit initializer; implicit `null` |
| `referenceGUID` | `src/types/carelink.ts:95` (`referenceGUID?: string`); also `CareLinkNotification:130` | **YES** — `src/last-alarm.ts:428–429`: `alarm.referenceGUID !== undefined` then `all.find((n) => n.referenceGUID === alarm.referenceGUID)` (primary match) | none | `Alarm.java:29` (`String referenceGUID`); also `ClearedNotification.java:10` (`String referenceGUID`) | **NO** — no `alarm.referenceGUID` or `clearedNotification.referenceGUID` access; declarations only | no explicit initializer; implicit `null` |
| `relativeOffset` | **not declared on `CareLinkAlarm`**; same-named field on `CareLinkSG:43` and `CareLinkNotification:143` | **NO on `lastAlarm`** — no `alarm.relativeOffset`. Same-named field is read on other objects in the transform: `src/transform/index.ts:1420` (`sgv.relativeOffset`) and `src/transform/treatments.ts:209` (`marker.relativeOffset`) | none on alarm | **not declared on `Alarm`**; same-named field on `Notification.java:18` (`int relativeOffset`), `SensorGlucose.java:24`, `Marker.java:38` | **NO** — no property access on any of these models in `carelinkfollow` (declarations only) | no explicit initializer; implicit `0` on `Notification`/`SensorGlucose`, `null` on `Marker` |
| `pnpId` | **not declared on `CareLinkAlarm`**; `CareLinkMedicalDeviceInformation:444` (`pnpId?: string`, on the pump identity object) | **NO** — only occurrence in tracked source is the declaration `src/types/carelink.ts:444`; no read anywhere | none | **not declared on `Alarm`**; `Notification.java:17` (`String pnpId`) | **NO** — only occurrence in the CareLink tree is the declaration `Notification.java:17`; no read | no explicit initializer; implicit `null` |
| `alertSilenced` | `src/types/carelink.ts:120` (`alertSilenced?: boolean`); also `CareLinkNotification:141` | **NO** — no property access; declarations only | none | **not declared on `Alarm`**; `ActiveNotification.java:12` (`Boolean alertSilenced`) | **NO** — no access; declaration only | no explicit initializer; implicit `null` |
| `version` | `src/types/carelink.ts:56` (`version: number`); other models: `CareLinkSG:9`, `CareLinkActiveInsulin:63`, `CareLinkBgLimit:369` | **NO on `lastAlarm`** — no `alarm.version` access; `evaluateLastAlarm` reads `alarm.code` (`src/last-alarm.ts:451,456`), `alarm.datetime` (`:478,488–489`), `alarm.referenceGUID`/`instanceId`/`sg` only | none (required type has no initializer) | `Alarm.java:24` (`long version`); other models: `RecentData.java:88`, `SensorGlucose.java:22`, `Marker.java:32`, `ConnectData.java:15`, `ActiveInsulin.java:16`, `Limit.java:9`, `DisplayMessageMetadata.java:6` | **NO on `lastAlarm`** — no `.version` property access anywhere in `carelinkfollow`; declarations only | no explicit initializer; implicit `0L` on `Alarm` |

Counts: **carelink-bridge reads 3 of 9 on `lastAlarm`** (`instanceId`, `sg`,
`referenceGUID`) and declares 7 of 9 on `CareLinkAlarm` (`version`, `messageId`,
`referenceGUID`, `instanceId`, `sg`, `pumpDeliverySuspendState`, `alertSilenced`;
`relativeOffset` and `pnpId` are not on `CareLinkAlarm`). **xDrip reads 0 of 9 on
`Alarm`** and declares 6 of 9 on `Alarm` (`version`, `instanceId`, `messageId`,
`sg`, `pumpDeliverySuspendState`, `referenceGUID`). The only xDrip read of any of the
nine on any model is `Notification.messageId` via `Notification.getMessageId()` for
notificationHistory entries — a read of a different model, not of `lastAlarm`.

## 5. `pnpId` and `lastAlarm.version` — explicit negative definition

Search covered both consumer checkouts (`src/` and `test/` for carelink-bridge;
the whole xDrip tree excluding `.git` for CareLink occurrences), looking for a
definition, comment, default, or use assigning semantics to `pnpId` or
`lastAlarm.version`.

- **`pnpId` — no semantics in any named consumer.**
  - carelink-bridge: sole occurrence is `src/types/carelink.ts:444`,
    `pnpId?: string;` on `CareLinkMedicalDeviceInformation` (pump identity, not
    `lastAlarm`). No comment, no value, no default, no read.
  - xDrip: sole CareLink occurrence is
    `.../message/Notification.java:17`, `public String pnpId;` (on `Notification`,
    not `Alarm`). No comment, no value, no default, no read. The only other
    `PNP_ID` tokens in the xDrip tree are Bluetooth GATT characteristic helpers
    (`app/src/main/java/com/eveningoutpost/dexdrip/utils/bt/Helper.java:133,163`
    and `app/src/main/java/com/eveningoutpost/dexdrip/insulin/inpen/Constants.java:9,37`),
    a Bluetooth PnP-ID UUID unrelated to the CareLink alarm/notification field.
  - **Negative:** no definition or semantics for `pnpId` in any named consumer.
- **`lastAlarm.version` — no semantics in any named consumer.**
  - carelink-bridge: `CareLinkAlarm.version: number` at `src/types/carelink.ts:56`
    is a bare declaration with no comment, no read, no default, and no test
    assertion on `alarm.version`. Every other `version` in the checkout is an
    independent schema/library/state/route version (for example
    `src/persistent-state.ts:37`, `src/carelink/token.ts:71`,
    `src/discovery.ts` app-version strings, `src/types/carelink.ts:9,63,369`), not
    attached to `lastAlarm`.
  - xDrip: `Alarm.java:24` is `public long version;`, a bare declaration with no
    comment, no read, no explicit initializer. Other `version` fields are on other
    models (`RecentData`, `SensorGlucose`, `Marker`, `ConnectData`,
    `ActiveInsulin`, `Limit`, `DisplayMessageMetadata`) and none is read.
  - **Negative:** no definition or semantics for `lastAlarm.version` in any named
    consumer. Both `pnpId` and `lastAlarm.version` remain uninterpreted after this
    consumer audit.

## 6. Controls

**Positive control (the classifier finds real reads).** In carelink-bridge it
finds `alarm.code` (`src/last-alarm.ts:451,456`), `alarm.datetime` (`:478,488–489`),
`alarm.referenceGUID` (`:428–429`), `alarm.instanceId` (`:433–434`) and `alarm.sg`
(`:470–471`). In xDrip it finds `recentData.lastAlarm.datetime`
(`client/CareLinkClient.java:925,928,929`), `recentData.lastAlarm.kind`
(`CareLinkDataProcessor.java:240`), and `alarm.kind`/`alarm.code`
(`message/TextMap.java:308`; also `CareLinkDataProcessor.java:296`). So the same
property-access scan registers reads on the `lastAlarm`/`Alarm` object where they
exist.

**Negative control (declaration-only names stay unread).** The property-access scan
returns no access for `pnpId` (only `Notification.java:17` and
`src/types/carelink.ts:444` declarations), no `alarm.version` access, no
`alarm.messageId`/`alarm.pumpDeliverySuspendState`/`alarm.alertSilenced`/
`alarm.relativeOffset` access, and no xDrip access to any of the nine on `Alarm`.
The declaration-only hits are reported above as declarations, not reads.

## 7. Limits and what this does not establish

- **Static grep cannot see reflection or a computed property access** (INFERRED).
  xDrip deserializes with Gson and carelink-bridge parses JSON; field population is
  not a read, and a dynamic access through a different root name is not excluded.
- **Consumer-side only, not the wire.** Nothing here observes a live response, a
  value, or a default. A consumer declaration or a consumer read says what that
  consumer models/reads; it is not a vendor definition and does not change BO's
  vendor-corpus verdict.
- **Working-tree facts.** carelink-bridge had three untracked `scratch-*.ts` files
  (excluded; none declares any of the nine); xDrip was clean. Source line numbers
  are at the commit ids in §1 and the digests in §3; an untracked consumer tree is
  evidence about that consumer checkout only.
- **No provenance/version-stability claim.** These consumer checkouts are not shown
  to correspond to the vendor client generation BO swept.
- **No other consumer.** Only the two trees BO named were audited; no other fork or
  external consumer was fetched or searched (0 requests).
- **Suites/tests were read, not run.** No consumer test suite was executed; fixture
  assignments in `test/last-alarm.test.ts` are not runtime reads.

## 8. Revisions

**Revisions: 0.** No request was sent; no earlier log or claim was edited.
