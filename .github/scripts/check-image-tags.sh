#!/usr/bin/env bash
# Every image Aegis runs must name a version and a digest
# (repo:version@sha256:...). A digest alone, or beside `latest`, hides which
# version it is, from us and from Renovate's PRs. cerberus/ is being retired
# and isn't checked. Commented-out services are ignored.
set -euo pipefail

# Images that may stay on latest, still pinned by digest:
# - autoheal rarely tags releases, and goes away in Phase 5
# - gluetun is frozen until a release has its leak fix (compose.media.yaml)
allow_latest='willfarrell/autoheal qmcgaw/gluetun'

digest='@sha256:[0-9a-f]{64}$'
bad=0 count=0
while IFS=: read -r file line rest; do
  count=$((count + 1))
  image=$(sed -E "s/^\s*image:\s*//; s/\s+#.*$//; s/\s+$//; s/^[\"'](.*)[\"']$/\1/" <<<"$rest")
  name=${image%%@*}
  tag=''
  [[ ${name##*/} == *:* ]] && tag=${name##*:}
  repo=${name%":$tag"}
  problem=''
  if [[ ! $image =~ $digest ]]; then
    problem='has no digest'
  elif [[ -z $tag ]]; then
    problem='has no tag'
  elif [[ $tag == latest && " $allow_latest " != *" $repo "* ]]; then
    problem='uses latest'
  fi
  if [[ -n $problem ]]; then
    echo "::error file=$file,line=$line::$image $problem; name a version"
    bad=1
  fi
done < <(grep -rnE --include='*.yaml' --include='*.yml' '^\s*image:' "${1:-aegis}")

((count > 0)) || { echo "::error::found no images to check"; exit 1; }
((bad == 0)) && echo "$count images name a version and a digest"
exit "$bad"
