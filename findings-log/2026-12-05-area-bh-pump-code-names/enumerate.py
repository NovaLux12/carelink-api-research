#!/usr/bin/env python3
"""Area BH — 0-request offline enumeration over the two committed clinic builds.

Usage: python3 enumerate.py [scratch_dir]

Scratch default: <repo>/.loop/av-scratch (the area AV bodies; never committed).
Digest assertions run FIRST and the script exits 4 on a mismatch, so no body is
read until both builds are proven to be the artefacts area AV pinned.

Emits digests.tsv, call-sites.tsv, simulation.tsv into this directory.
"""
import csv
import hashlib
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
BODIES = sys.argv[1] if len(sys.argv) > 1 else os.path.normpath(os.path.join(
    HERE, '..', '..', '..', '..', '..', '.loop', 'av-scratch'))

BUILD = {
    'a-hp-main': ('clinic A (pow)', '2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba', 3397615),
    'a-sup-main': ('support B (cua)', 'a054555a0f22176ecb51d8f6439680a394e2be5e889494bec5004c93be28c954', 3410666),
}
ALIASES = {'a-hp-main': ['Pm', 'w', 'Y'], 'a-sup-main': ['w', 'Y', 'Du']}
EXPORTS = ['AI', 'Mk', 'TP', 'U4', 'dZ', 'gg', 'lD', 'rM', 'xi', 'yD']
LONG = ['MMT-1884XCU', 'MMT-1885XCE', 'MMT-1886XCE', 'MMT-1886XCF']
KNOWN = 'MMT-5100JC1'   # AV §6: resolves via the 8-char SENSOR prefix
WHOLE = 'SKU-78960-01'  # AV §4: whole-key SENSOR row
FAB = 'MMT-9999XZZ'     # fabricated: 0 hits in both bodies, asserted below
SECTION_LABEL = {'PUMP': 'Pump', 'StandaloneCGM': 'Sensor', 'METER': 'Meter',
                 'SENSOR': 'Sensor', 'INSULIN': 'Insulin', 'APP': 'Sensor',
                 'SMART_MDI': 'Pump'}


def load(tag):
    raw = open(os.path.join(BODIES, tag + '.b'), 'rb').read()
    name, sha, size = BUILD[tag]
    got = hashlib.sha256(raw).hexdigest()
    if len(raw) != size or got != sha:
        print(f'MOVED {tag}: {len(raw)} B {got} — expected {size} B {sha}', file=sys.stderr)
        sys.exit(4)
    return raw.decode('utf-8', errors='replace'), raw


def module(t, head):
    m = re.search(r'\}\},\d+:\(ct,Z,r\)=>', t[head:])
    if m is None:
        raise AssertionError(f'no end for module at {head}')
    return t[head:head + m.start() + 2]


def device_table(t):
    ids = [m.start() for m in re.finditer('68462', t)]
    start = ids[-1]
    assert t[start:start + 14] == '68462:(ct,Z,r)', t[start:start + 30]
    mod = module(t, start)
    sect = [(m.group(1), m.start())
            for m in re.finditer(r'[,{](PUMP|SENSOR|StandaloneCGM|InsulinDelivery):\{DEFAULT', mod)]
    assert [s for s, _ in sect] == ['PUMP', 'SENSOR', 'StandaloneCGM', 'InsulinDelivery'], sect
    table = {}
    for i, (sec, pos) in enumerate(sect):
        end = sect[i + 1][1] if i + 1 < len(sect) else len(mod)
        table[sec] = {}
        for m in re.finditer(r'(?:"([^"]+)"|([A-Za-z0-9_-]+)):\{name:"(.*?)",shortName:"(.*?)"',
                             mod[pos:end]):
            key = m.group(1) or m.group(2)
            table[sec][key] = {'name': m.group(3).replace('\\u2122', '™'),
                               'short': m.group(4).replace('\\u2122', '™'),
                               'byte': start + pos + m.start() + 1}
    return start, mod, table


def ai(code, table):
    """Export AI (P): SENSOR[U] || SENSOR[U.slice(0,8)] || StandaloneCGM[U] || StandaloneCGM[U.slice(0,8)]."""
    for sec in ('SENSOR', 'StandaloneCGM'):
        if code in table[sec]:
            return table[sec][code]['name']
        if code[:8] in table[sec]:
            return table[sec][code[:8]]['name']
    return None


def dZ_mk(code, table):
    """Export dZ (f) flatten, then export Mk (m) lookup of the flattened map."""
    flat = {}
    for sec in ('PUMP', 'StandaloneCGM', 'InsulinDelivery'):
        for key, v in table[sec].items():
            flat[key] = v['name']
    return flat.get(code, '--')


def cdm(code, table):
    """checkDeviceModel: for(const s in 68462.Z) if (68462.Z[s][code]) return 83562.B[s]."""
    for sec in table:
        if code in table[sec]:
            return SECTION_LABEL.get(sec, sec)
    return None


def main():
    digests, calls, sims = [], [], []
    for tag in BUILD:
        t, raw = load(tag)
        name, sha, size = BUILD[tag]
        assert FAB not in t, f'{tag}: fabricated control unexpectedly present'
        digests.append([tag, name, size, sha, 'PASS', 'area AV seq ' + ('2' if tag == 'a-hp-main' else '5')])

        # module 1287 definition + every r(1287) import
        entry = [m.start() for m in re.finditer(r'1287:\(ct,Z,r\)=>', t)][-1]
        assert entry == 53447
        for m in re.finditer(r'\br\(1287\)', t):
            calls.append([tag, 'r(1287)', 'import', str(m.start()),
                          re.sub(r'\s+', ' ', t[m.start() - 14:m.start() + 12])])
        # every literal <alias>.<export> call site ((0,alias.export)(...) form)
        for alias in ALIASES[tag]:
            for ex in EXPORTS:
                pat = re.escape(alias) + r'\.' + ex + r'(?![A-Za-z0-9_$])'
                for m in re.finditer(pat, t):
                    h = m.start()
                    assert t[h + len(alias) + 1 + len(ex):h + len(alias) + 1 + len(ex) + 2] == ')('
                    calls.append([tag, alias, ex, str(h),
                                  re.sub(r'\s+', ' ', t[h - 28:h + 46])])

        start, mod, table = device_table(t)
        calls.append([tag, '68462', 'module-table-entry', str(start),
                      '68462:(ct,Z,r)=>; 9172 B; four sections asserted'])

        # the second reader: 97298.Zc -> 42205.Zc -> 68462.Z, consumed by checkDeviceModel
        for m in re.finditer(r'checkDeviceModel', t):
            h = m.start()
            kind = 'method-def' if re.match(r'checkDeviceModel\([A-Za-z]\)\{', t[h:h + 24]) else 'call-site'
            calls.append([tag, 'checkDeviceModel', kind,
                          str(h), re.sub(r'\s+', ' ', t[h - 24:h + 52])])
        for m in re.finditer(r'Zc:\(\)=>P\.Z', t):
            calls.append([tag, '42205', 're-export Zc', str(m.start()), 'Zc:()=>P.Z'])
        for m in re.finditer(r'Zc:\(\)=>m\.Zc', t):
            calls.append([tag, '97298', 're-export Zc', str(m.start()), 'Zc:()=>m.Zc'])

        for key in [KNOWN, WHOLE] + LONG + [FAB]:
            hits = [m.start() for m in re.finditer(re.escape(key), t)]
            for k in LONG:
                if k == key:
                    assert len(hits) == 1 and hits[0] == table['PUMP'][k]['byte'], (tag, k, hits)
            sims.append([tag, key, str(len(hits)), str(ai(key, table)),
                         dZ_mk(key, table), str(cdm(key, table))])

    for path, head, rows in [('digests.tsv',
                              ['build_tag', 'name', 'bytes', 'sha256', 'assertion', 'pinned_source'], digests),
                             ('call-sites.tsv',
                              ['build_tag', 'alias_or_reader', 'export_or_kind', 'byte_offset', 'context'], calls),
                             ('simulation.tsv',
                              ['build_tag', 'code', 'whole_file_hits', 'AI_P_name', 'dZ_then_Mk_name', 'checkDeviceModel_label'], sims)]:
        with open(os.path.join(HERE, path), 'w', newline='') as f:
            w = csv.writer(f, delimiter='\t')
            w.writerow(head)
            w.writerows(rows)
        print(f'{path}: {len(rows)} rows')
    return 0


if __name__ == '__main__':
    sys.exit(main())
