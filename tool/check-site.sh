#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
routes="
en/privacy
en/terms
en/support
zh-cn/privacy
zh-cn/terms
zh-cn/support
"

failed=0

if ! grep -q -E '^code[[:space:]]*\{[^}]*overflow-wrap:[[:space:]]*anywhere' "$root/assets/site.css"; then
  echo "responsive check failed: inline code cannot wrap at narrow widths" >&2
  failed=1
fi

for route in $routes; do
  page="$root/$route/index.html"
  if [ ! -f "$page" ]; then
    echo "missing route: /$route/" >&2
    failed=1
    continue
  fi
  if ! grep -q '../../assets/site.css?v=20261130-2' "$page"; then
    echo "missing current cache-busted stylesheet: /$route/" >&2
    failed=1
  fi
done

if ! grep -q 'assets/site.css?v=20261130-2' "$root/index.html"; then
  echo "missing current cache-busted stylesheet: /" >&2
  failed=1
fi

if grep -R -n -E '(BEGIN [A-Z ]+PRIVATE KEY|Authorization:[[:space:]]*Bearer[[:space:]]+[A-Za-z0-9._-]{12,}|(API_KEY|SECRET|ACCESS_TOKEN)[[:space:]]*=[[:space:]]*[^[:space:]<]{8,}|sk-[A-Za-z0-9_-]{16,})' "$root" --exclude='check-site.sh'; then
  echo "possible credential material found" >&2
  failed=1
fi

if [ "${1:-}" = "--release" ]; then
  if grep -R -n '\[\[' "$root" --include='*.html'; then
    echo "release blocked: unresolved public-site placeholder" >&2
    failed=1
  fi
  if grep -R -n 'PRE-PUBLICATION REVIEW' "$root" --include='*.html'; then
    echo "release blocked: review banners still present" >&2
    failed=1
  fi
  if grep -R -n -E 'must be checked against the current decision|应按当前决策核对' "$root/en/terms" "$root/zh-cn/terms" --include='*.html'; then
    echo "release blocked: internal review wording remains in public terms" >&2
    failed=1
  fi
  if grep -R -n 'API 秘钥' "$root/zh-cn/support" --include='*.html'; then
    echo "release blocked: nonstandard Chinese spelling remains in support page" >&2
    failed=1
  fi
fi

if [ "$failed" -ne 0 ]; then
  exit 1
fi

echo "Public-site structural check passed."
