#!/bin/bash
# Refresh the public site from ~/projects/pines-guide. Run, check, then commit and push.
set -euo pipefail
SRC=~/projects/pines-guide; DST="$(cd "$(dirname "$0")" && pwd)"
# Guide: add the page skeleton the artifact host normally supplies, and drop the
# Grafana guest login from the public copy.
{ printf '<!doctype html>\n<html lang="en"><head><meta charset="utf-8">\n<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n<style>:root{color-scheme:light}body{margin:0;font:14px/1.4 -apple-system,"Segoe UI",sans-serif}img{max-width:100%%}[hidden]{display:none!important}</style>\n</head><body>\n'
  cat "$SRC/pines-field-guide.html"; printf '\n</body></html>\n'; } \
| sed -e 's#user <code>public</code>, password <code>public</code>; ##' \
      -e 's#Log in with user and password <code>public</code>\.#IT can give you the read-only login.#' \
      -e 's#Log in with user <code>public</code> and password <code>public</code>, from the institute network or VPN\.#They work from the institute network or VPN; IT can give you the read-only login.#' \
> "$DST/guide.html"
if grep -q 'password <code>public' "$DST/guide.html"; then echo "dashboard login still in guide.html" >&2; exit 1; fi
# Players: the player page plus only the clips listed in its data.
# Which build each module comes from (both: the Kokoro Sky voice builds).
for m in 1 2; do
  case $m in 1) out="$SRC/video/out-m1-sky-fb";; *) out="$SRC/video/out-m2-sky-it";; esac
  d="$DST/module-$m"; mkdir -p "$d"
  files=$(python3 -c "import re,json,sys;s=open(sys.argv[1]).read();print('\n'.join(json.loads(re.search(r'\"files\": *(\[[^]]*\])',s).group(1))))" "$out/player.html")
  cp "$out/player.html" "$d/index.html"
  for f in $files; do cp "$out/$f" "$d/"; done
  for f in "$d"/*.mp4; do b=$(basename "$f"); grep -qx "$b" <<<"$files" || { echo "unused clip left in module-$m: $b"; }; done
done
touch "$DST/.nojekyll"
echo "Site refreshed in $DST"
