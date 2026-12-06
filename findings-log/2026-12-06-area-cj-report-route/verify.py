#!/usr/bin/env python3
"""Fail-closed offline verification for area CJ (2026-12-06).

Usage: verify.py <directory-containing-the-local-patient-bundle>

Asserts the sha256 and byte count of the local client body BEFORE reading any
content, then re-derives every byte offset and quoted token used in FINDINGS.md.
Exits 4 on any mismatch, 2 on bad usage. No network, no token, no raw capture.
The artefact directory is an argument so this script carries no machine path.
"""
import hashlib
import os
import sys

PIN = (
    "0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa",
    3417255,
)

# (label, byte offset, exact byte string expected at that offset)
ANCHORS = (
    ("cosmos DTO builder", 587756, b"generateReportFromCosmos(Ye,Nt,Ht,gn,gt,an=!1){"),
    ("clientTime field", 587987, b"clientTime:z()().format()"),
    ("reportFileFormat field", 588102, b"reportFileFormat:Nt"),
    ("daily-detail days field", 588013, b"dailyDetailReportDays:Ye.DAILY_DETAILS?this.dailyReportsString:[]"),
    ("reportShow flags", 588122, b"reportShowAdherence:!1"),
    ("patientId field", 588079, b"patientId:this.user.id"),
    ("startDate field", 588445, b"startDate:wt"),
    ("report date format", 2397428, b'main:"YYYY-MM-DD"'),
    ("calendar-date getter", 559887, b"getCalendarDate(pt){return z()(pt).format(ee.o.main)}"),
    ("daily-detail date getter", 586930, b"get dailyReportsString(){return this.state.dailyReports.value.map(Ye=>z()(Ye).format(ee.o.main))}"),
    ("show-flag mapping table", 558380, b"const R={[V.n.AssessmentAndProgress]:\"reportShowAssessmentAndProgress\""),
    ("CC DTO builder (broker, not direct)", 584116, b"buildReportParams(Ye){"),
    ("direct Cosmos POST", 2208886, b'generateCosmosReports(M){return this.http.post("/patient/reports/generateReport",M)}'),
    ("broker POST", 2209216, b"this.http.post(V,x,R)"),
    ("broker request builder", 2211364, b"getBrokerServiceRequest(M,x,$){"),
    ("x-api-key literal", 2211461, b'"x-api-key":W.security_headers?W.security_headers[B.X_API_KEY]:null'),
    ("x-patient-id literal", 2211555, b'"x-patient-id":encodeURIComponent(M)'),
    ("core formatter default", 1108798, b'z.format=function(Y){var M=this'),
    ("UTC-plugin format override", 2402607, b'var f=g.format;g.format=function(S)'),
    ("UTC-plugin fallback", 2402642, b'{return f.call(this,S||(this.$u?'),
    ("UTC plugin extension", 647744, b'z.extend(x());'),
    ("JSON content-type interceptor method start", 2182619, b'm.url.includes("crm.clper.me")?m.clone({}):m.clone({headers:m.headers.set("Content-Type","application/json; charset=utf-8")})'),
    ("interceptor 1 registration", 2204385, b'{provide:vt.a7,useClass:jd,multi:!0}'),
    ("interceptor 2 registration", 2204422, b'{provide:vt.a7,useClass:wm,multi:!0}'),
    ("interceptor 3 registration", 2204459, b'{provide:vt.a7,useClass:t_,multi:!0}'),
    ("CC show-flag keys", 575117, b"reportFileFormat:Nt"),
)

COUNTS = ((b"generateReportFromCosmos", 3), (b"clientTime:", 1),
          (b"dailyDetailReportDays:", 1), (b"reportFileFormat:", 4),
          (b'"x-api-key":W.security_headers', 1),
          (b'"x-patient-id":encodeURIComponent(M)', 2))


def main():
    if len(sys.argv) != 2:
        print("usage: verify.py <artifact-dir>", file=sys.stderr)
        return 2
    path = os.path.join(sys.argv[1], "patient-main.js")
    raw = open(path, "rb").read()
    got = (hashlib.sha256(raw).hexdigest(), len(raw))
    if got != PIN:
        print(f"MOVED patient-main.js sha256={got[0]} bytes={got[1]}")
        return 4
    print(f"OK    patient-main.js sha256={got[0]} bytes={got[1]}")
    bad = 0
    for label, off, want in ANCHORS:
        if off < 0 or off + len(want) > len(raw) or raw[off:off + len(want)] != want:
            print(f"MOVED {label}: offset {off} does not carry {want[:48]!r}")
            bad += 1
        else:
            print(f"OK    {label}: {off}")
    for token, want in COUNTS:
        got_count = raw.count(token)
        if got_count != want:
            print(f"MOVED count {token.decode()!r}: {got_count} != {want}")
            bad += 1
        else:
            print(f"OK    count {token.decode()!r} = {got_count}")
    return 4 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
