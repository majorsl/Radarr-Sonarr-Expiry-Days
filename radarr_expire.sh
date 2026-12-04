#!/usr/bin/env bash
# radarr_expire.sh — remove movies (and files) older than N days for movies tagged expire-<N>d
# Usage: radarr_expire.sh [--apply]   (default is dry-run)

RADARR_URL="http://localhost:7878"
API_KEY="YOURRADARRAPIHERE"
APPLY=0; [[ "$1" == "--apply" ]] && APPLY=1

api() { curl -fsS -H "X-Api-Key: $API_KEY" -H "Content-Type: application/json" "$@"; }

now=$(date +%s)

mapfile -t tags < <(api "$RADARR_URL/api/v3/tag" |
  jq -r '.[] | select(.label|test("^expire-[0-9]+d$")) | "\(.id) \(.label|capture("(?<d>[0-9]+)").d)"')

for t in "${tags[@]}"; do
  tag_id=${t% *}; days=${t#* }
  cutoff=$(( now - days*86400 ))

  api "$RADARR_URL/api/v3/movie" |
    jq -r --argjson t "$tag_id" '.[]
          | select((.tags|index($t)) and .hasFile == true)
          | "\(.id)\t\(.title)\t\(.movieFile.dateAdded)"' |
  while IFS=$'\t' read -r mid title added; do
    ts=$(date -d "$added" +%s)
    (( ts >= cutoff )) && continue
    echo "[$title] expiring ($days d): added $added"
    (( APPLY )) || continue

    api -X DELETE "$RADARR_URL/api/v3/movie/$mid?deleteFiles=true&addImportExclusion=false" >/dev/null
  done
done
