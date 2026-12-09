#!/usr/bin/env bash
# Verify a Good Time Agency deploy: the non-browser half of procedure step 5.
#
#   verify-prod.sh [BASE_URL] [DIST_DIR]
#
# Order matters: the served index must reference the local dist's assets by
# name; each referenced asset must be BYTE-EQUAL to its local file (sha256);
# then the route sweep; then the two JSON APIs. A route 200 with a stale hash
# means the restart never happened -- this script catches exactly that.
# The browser visual e2e (theme toggle, admin 3-tap) stays manual.
set -uo pipefail

BASE="${1:-https://good-time-agency-130-17-9-230.sslip.io}"
DIST="${2:-dist}"
fail=0

index="$(mktemp)"; trap 'rm -f "$index"' EXIT
if ! curl -sf -m 20 "$BASE/" -o "$index"; then
  echo "FATAL: $BASE/ unreachable"; exit 1
fi

echo "== served index -> local asset hashes"
assets="$(grep -oE 'woody-weed-bot-[a-f0-9]+(_bg\.wasm|\.js)|main-[a-f0-9]+\.css' "$index" | sort -u)"
if [ -z "$assets" ]; then
  echo "FATAL: no asset names found in served index.html (blank Mini App?)"; exit 1
fi
while read -r a; do
  [ -f "$DIST/$a" ] || { echo "MISSING local $DIST/$a"; fail=1; continue; }
  l="$(shasum -a 256 "$DIST/$a" | cut -d' ' -f1)"
  r="$(curl -sf -m 120 "$BASE/$a" | shasum -a 256 | cut -d' ' -f1)"
  if [ "$l" = "$r" ]; then echo "OK   $a"; else echo "DIFF $a (local $l live $r)"; fail=1; fi
done <<< "$assets"

echo "== routes (HTTP health only, NOT visual e2e)"
for p in / /quests /calendar /secret-events /bookings /about /admin; do
  code="$(curl -s -o /dev/null -m 20 -w '%{http_code}' "$BASE$p")"
  if [ "$code" = 200 ]; then echo "OK   $p"; else echo "BAD  $p -> $code"; fail=1; fi
done

echo "== api"
from="$(python3 -c 'import datetime;print((datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(days=1)).strftime("%Y-%m-%dT%H:00:00.000Z"))')"
to="$(python3 -c 'import datetime;print((datetime.datetime.now(datetime.timezone.utc)+datetime.timedelta(days=60)).strftime("%Y-%m-%dT%H:00:00.000Z"))')"
for p in "/api/quests" "/api/events?from=$from&to=$to"; do
  code="$(curl -s -o /dev/null -m 20 -w '%{http_code}' "$BASE$p")"
  if [ "$code" = 200 ]; then echo "OK   $p"; else echo "BAD  $p -> $code"; fail=1; fi
done
# Admin endpoints require auth; 401 = route registered, 404 = new binary not running
for p in "/api/admin/system-health" "/api/admin/media/status" "/api/admin/audit"; do
  code="$(curl -s -o /dev/null -m 20 -w '%{http_code}' "$BASE$p")"
  if [ "$code" = 401 ]; then echo "OK   $p (auth-gated, route registered)"; elif [ "$code" = 200 ]; then echo "OK   $p (open)"; else echo "BAD  $p -> $code (expected 401 or 200)"; fail=1; fi
done

if [ "$fail" = 0 ]; then echo "VERIFY-OK"; else echo "VERIFY-FAILED"; fi
exit "$fail"
