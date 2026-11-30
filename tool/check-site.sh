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
for route in $routes; do
  page="$root/$route/index.html"
  if [ ! -f "$page" ]; then
    echo "missing route: /$route/" >&2
    failed=1
    continue
  fi
  if ! grep -q '../../assets/site.css' "$page"; then
    echo "missing shared stylesheet: /$route/" >&2
    failed=1
  fi
done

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
fi

if [ "$failed" -ne 0 ]; then
  exit 1
fi

echo "Public-site structural check passed."
