#!/usr/bin/env bash
# Every image Aegis runs must name a version and a digest
# (repo:version@sha256:...). A digest alone, or beside `latest`, hides which
# version it is, from us and from Renovate's PRs; so does a tag like `stable`
# or `18`, so a version needs at least major.minor. cerberus/ is being retired
# and isn't checked. Commented-out services are ignored, and only
# block-style `image:` lines are seen, not `{image: ...}`.
set -euo pipefail

# Images that may stay on latest, still pinned by digest:
# - autoheal rarely tags releases, and goes away in Phase 5
# - gluetun and Gatus are frozen on development builds until a release has
#   their fixes (compose.media.yaml, compose.gatus.yaml)
allow_latest='willfarrell/autoheal qmcgaw/gluetun twinproduction/gatus'

digest='@sha256:[0-9a-f]{64}$'
bad=0 count=0
while IFS=: read -r file line rest; do
  count=$((count + 1))
  image=$(sed -E "s/^[^:]*:\s*//; s/\s+#.*$//; s/\s+$//; s/^[\"'](.*)[\"']$/\1/" <<<"$rest")
  name=${image%%@*}
  tag=''
  [[ ${name##*/} == *:* ]] && tag=${name##*:}
  repo=${name%":$tag"}
  problem=''
  if [[ ! $image =~ $digest ]]; then
    problem='has no digest'
  elif [[ -z $tag ]]; then
    problem='has no tag'
  elif [[ $tag == latest && " $allow_latest " == *" $repo "* ]]; then
    :
  elif [[ ! $tag =~ [0-9]+\.[0-9]+ ]]; then
    problem='has a tag that is not a version'
  fi
  if [[ -n $problem ]]; then
    echo "::error file=$file,line=$line::$image $problem; name a version"
    bad=1
  fi
done < <(grep -rnE --include='*.yaml' --include='*.yml' '^\s*["'"'"']?image["'"'"']?\s*:' "${1:-aegis}")

((count > 0)) || { echo "::error::found no images to check"; exit 1; }
((bad == 0)) && echo "$count images name a version (or are listed exceptions) and a digest"
exit "$bad"
