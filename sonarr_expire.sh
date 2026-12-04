#!/usr/bin/env bash
# sonarr_expire.sh — delete episodes older than N days for series tagged expire-<N>d
# Usage: sonarr_expire.sh [--apply]   (default is dry-run)

SONARR_URL="http://localhost:8989"
API_KEY="YOURSONARRAPIHERE"
APPLY=0; [[ "$1" == "--apply" ]] && APPLY=1

api() { curl -fsS -H "X-Api-Key: $API_KEY" -H "Content-Type: application/json" "$@"; }

now=$(date +%s)

# tag id -> days, for tags named expire-<N>d
mapfile -t tags < <(api "$SONARR_URL/api/v3/tag" |
  jq -r '.[] | select(.label|test("^expire-[0-9]+d$")) | "\(.id) \(.label|capture("(?<d>[0-9]+)").d)"')

for t in "${tags[@]}"; do
  tag_id=${t% *}; days=${t#* }
  cutoff=$(( now - days*86400 ))

  api "$SONARR_URL/api/v3/series" |
    jq -r --argjson t "$tag_id" '.[] | select(.tags|index($t)) | "\(.id)\t\(.title)"' |
  while IFS=$'\t' read -r sid title; do
    # episode files older than cutoff
    api "$SONARR_URL/api/v3/episodefile?seriesId=$sid" |
      jq -r '.[] | "\(.id)\t\(.dateAdded)\t\(.relativePath)"' |
    while IFS=$'\t' read -r fid added path; do
      ts=$(date -d "$added" +%s)
      (( ts >= cutoff )) && continue
      echo "[$title] expiring ($days d): $path (added $added)"
      (( APPLY )) || continue

      # unmonitor the episode(s) first so Sonarr won't re-grab
      eps=$(api "$SONARR_URL/api/v3/episode?seriesId=$sid" |
            jq -c --argjson f "$fid" '[.[] | select(.episodeFileId==$f) | .id]')
      api -X PUT "$SONARR_URL/api/v3/episode/monitor" \
          -d "{\"episodeIds\":$eps,\"monitored\":false}" >/dev/null
      api -X DELETE "$SONARR_URL/api/v3/episodefile/$fid" >/dev/null
    done
  done
done
