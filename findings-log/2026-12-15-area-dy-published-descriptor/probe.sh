#!/usr/bin/env bash
# Area DY — search ledger. 0 requests to any vendor host.
# These are the five queries and the one page read, verbatim, in the order they were issued.
# Re-run by hand in a search tool; this script does not fetch anything itself.
set -euo pipefail

cat <<'LEDGER'
-- queries, in order --
1. Medtronic CareLink Apache configuration "/hcp/" RedirectMatch Location carelink.minimed.eu
2. "carelink.medtronic.eu" helm chart OR deployment yaml OR ingress OR kubernetes
3. Medtronic diabetes "ingress" OR "reverse proxy" carelink hcp exclusion Location header configuration published
4. site:github.com Medtronic carelink "hcp" ingress OR "virtual host" OR apache2 vhost configuration diabetes platform
5. "carelink.minimed.eu" "/hcp/" redirect 302 Location not found database

-- pages read, in order --
1. https://hcp.medtronic-diabetes.com.au/sites/default/files/qrg-carelink-software.pdf
   type: PUBLISHED, vendor domain (Medtronic Australasia), doc 8545 -092020, (c) 2020 Medtronic
   extracted: "Patient: Go to http://Carelink.Minimed.eu / Clinic: Go to http://Carelink.Medtronic.eu"
   does NOT mention /hcp/, any exclusion, any rewrite, any Location or absence handler

-- third-party PUBLISHED, cited not read in full --
https://journals.plos.org/plosone/article/file?id=10.1371/journal.pone.0139973&type=manuscript
   cites https://carelink.minimed.eu/ipro/hcp/
https://pmc.ncbi.nlm.nih.gov/articles/PMC11011674
   cites https://carelink.minimed.eu/ipro/hcp/index.jsp

-- verdict --
NEGATIVE (bounded search): no vendor-published deployment descriptor, Helm chart,
ingress manifest, Apache vhost or public config names the /hcp/ exclusion or any
absence/Location handler for carelink.minimed.eu or carelink.medtronic.eu.
LEDGER
