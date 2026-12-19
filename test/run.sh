#!/usr/bin/env bash
# Checks the page: allowlisted links, one one-time price, exact counts, working local links.
# Helper functions are invoked indirectly through check.
# shellcheck disable=SC2329
set -u
cd "${1:-$(dirname "$0")/..}" || exit 2
ko=0
pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; ko=1; }
check() { local label=$1; shift; if "$@"; then pass "$label"; else fail "$label"; fi; }
check_eq() { local label=$1 actual=$2 expected=$3; if [ "$actual" = "$expected" ]; then pass "$label"; else fail "$label"; fi; }
not_grep() { ! grep "$@"; }
opens_sales() { head -1 BUY.md | grep -qF '# Buy RunTally Agents Pro'; }
counts_ok() { [ "$counts" = '1+2+5' ] && grep -qF 'eight sessions' README.md && grep -qF 'three sessions' README.md; }
local_link_exists() { [ -f "$1" ]; }
file_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    return 2
  fi
}
check_sha256() {
  local label=$1 file=$2 expected=$3 actual
  if ! actual=$(file_sha256 "$file"); then
    fail "$label (SHA-256 tool unavailable)"
    return
  fi
  check_eq "$label" "$actual" "$expected"
}

check_sha256 "BUY.md matches reviewed SHA-256" BUY.md '014ec968b7a37c7106740c30f594e7c26d0d99f838cde280b5ac21c06a4968b5'
check_sha256 "README.md matches reviewed SHA-256" README.md '1a91b31828bc5689ec6deaead7a309e8c10fc78c31240048dfac46174fb5f132'

stripe_urls=$(grep -ohiE 'https?://[A-Za-z0-9.-]*stripe\.com[^ )]*' README.md BUY.md LICENSE | sort -u)
check_eq "only authorized Stripe payment link" "$stripe_urls" 'https://buy.stripe.com/3cI8wRgfWeYR1tXbvNbII01'
external_urls=$(grep -ohiE 'https?://[A-Za-z0-9.-]+[^ )]*' README.md BUY.md LICENSE | sort -u)
expected_urls=$(printf '%s\n' \
  'https://buy.stripe.com/3cI8wRgfWeYR1tXbvNbII01' \
  'https://github.com/benjiidelpech-ctrl/runtally-agents' \
  'https://github.com/benjiidelpech-ctrl/runtally-agents-pro/issues' \
  'https://github.com/benjiidelpech-ctrl/runtally-agents/tree/main/claude' \
  'https://runtally-tools.bdelpech.chatgpt.site/?via=cc-agents-pro' | sort -u)
check_eq "only allowlisted external URLs" "$external_urls" "$expected_urls"

price_tokens=$(grep -ohiE '(US)?[$€] ?[0-9]+([[:space:]]*(per[[:space:]]+(month|year)|/(mo|month|yr|year)))?' README.md BUY.md | sort -u)
check_eq "single price: US\$9 one-time" "$price_tokens" "US\$9"
check "no alternative currency price format" not_grep -qiE '(^|[^A-Za-z])([0-9]+[[:space:]]*(USD|EUR)|USD[[:space:]]*[0-9]+|EUR[[:space:]]*[0-9]+)([^A-Za-z]|$)' README.md BUY.md
check "no recurring price wording" not_grep -qiE 'per[[:space:]]+(month|year)|/(mo|month|yr|year)([^A-Za-z]|$)|monthly|yearly|annual(ly)?' README.md BUY.md
check "BUY.md states one payment and no subscription" grep -qF 'One payment. No subscription.' BUY.md
check "the button opens BUY.md" grep -qF '(BUY.md)' README.md
check "BUY.md explains Stripe hosts checkout" grep -qF 'Checkout is hosted by Stripe' BUY.md
check "BUY.md opens sales" opens_sales
check "no email address" not_grep -qiE '[[:alnum:]._-]+@[[:alnum:]-]+\.[a-z]+' README.md BUY.md
counts=$(grep -oE '\| [0-9]+ \|$' README.md | tr -dc '0-9\n' | paste -sd+ -)
check "counts are 1, 2 and 5, for eight sessions" counts_ok
check "says a reply is not a finished task" grep -qF 'not a finished task' README.md
check "Pro recursive batch limits are explicit" grep -qF '2,000 JSONL paths' README.md
check "Pro GitHub retry scope is explicit" grep -qF 'latest 10 completed pull_request runs' README.md
check "free and Pro offers are distinguished" grep -qF 'What remains free' README.md
check "commercial license is summarized" grep -qF 'No resale or redistribution' BUY.md
local_links=$(grep -ohE '\]\([^)]+\)' README.md BUY.md | sed 's/^](//; s/)$//' | grep -vE '^(https?://|#|mailto:)' | sort -u)
while IFS= read -r f; do
  [ -n "$f" ] || continue
  check "local link $f exists" local_link_exists "$f"
done < <(printf '%s\n' "$local_links")
exit $ko
