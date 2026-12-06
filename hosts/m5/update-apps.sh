#!/usr/bin/env bash
# Bumps the DMG apps in apps.json to their newest GitHub release.
# `nix flake update` can't: each release names its DMG with the version, so
# there's no fixed URL to lock. Needs gh and jq.
set -euo pipefail
cd "$(dirname "$0")"

for name in $(jq -r 'keys[]' apps.json); do
  repo=$(jq -r --arg n "$name" '.[$n].repo' apps.json)
  asset=$(jq -r --arg n "$name" '.[$n].asset' apps.json)
  if [ "$(jq -r --arg n "$name" '.[$n].prerelease' apps.json)" = true ]; then
    release=$(gh api "repos/$repo/releases?per_page=1" --jq '.[0]')
  else
    release=$(gh api "repos/$repo/releases/latest")
  fi
  new=$(jq -c --arg re "$asset" '{version: .tag_name} + (.assets[] | select(.name | test($re)) | {url: .browser_download_url, sha256: (.digest | ltrimstr("sha256:"))})' <<<"$release" | head -1)
  if [ -z "$new" ] || [ "$(jq -r .sha256 <<<"$new")" = null ]; then
    echo "$name: no matching asset with a digest in the newest release" >&2
    exit 1
  fi
  old=$(jq -r --arg n "$name" '.[$n].version' apps.json)
  jq --arg n "$name" --argjson new "$new" '.[$n] += $new' apps.json >apps.json.tmp
  mv apps.json.tmp apps.json
  echo "$name: $old -> $(jq -r .version <<<"$new")"
done
