#!/usr/bin/env bash
# Checks the page: one price, no way to pay, a clear "not charged" message, exact counts, working local links.
set -u
cd "${1:-$(dirname "$0")/..}" || exit 2
ko=0
check() { if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; ko=1; fi; }
check "no payment link" "! grep -qiE 'stripe\.com|gumroad|paypal|/checkout' README.md BUY.md"
check "single price: US\$9" "[ \"\$(grep -ohE '(US)?[\$€] ?[0-9]+' README.md BUY.md | sort -u)\" = 'US\$9' ]"
check "the button opens BUY.md" "grep -qF '(BUY.md)' README.md"
check "BUY.md says nothing was charged" "grep -qF 'You have not been charged.' BUY.md"
check "BUY.md says sales are not open" "head -1 BUY.md | grep -qF 'not open yet'"
check "no email address" "! grep -qE '[[:alnum:]._-]+@[[:alnum:]-]+\.[a-z]+' README.md BUY.md"
counts=$(grep -oE '\| [0-9]+ \|$' README.md | tr -dc '0-9\n' | paste -sd+ -)
check "counts are 1, 2 and 5, for eight sessions" "[ '$counts' = '1+2+5' ] && grep -qF 'eight sessions' README.md"
check "says a reply is not a finished task" "grep -qF 'not a finished task' README.md"
for f in $(grep -ohE '\]\([A-Za-z0-9_./-]+\)' README.md BUY.md | tr -d '()]' | grep -v '^http' | sort -u); do check "local link $f exists" "[ -f '$f' ]"; done
exit $ko
