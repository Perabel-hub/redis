#!/usr/bin/env bash
set -euo pipefail
case "$STAGE" in master|develop|ci) ;; *) exit 2 ;; esac
dc=(docker compose -p "perabel-$STAGE-redis" -f docker-compose.yaml)
"${dc[@]}" config -q
"${dc[@]}" pull
probe() {
  [[ "$("${dc[@]}" exec -T "$1" redis-cli ping)" == PONG ]] &&
  [[ "$("${dc[@]}" exec -T "$1" redis-cli SET release-check ok EX 20)" == OK ]] &&
  [[ "$("${dc[@]}" exec -T "$1" redis-cli GET release-check)" == ok ]]
}
# If one node failed previously, repair it first. Never replace the sole healthy node.
roll_pair() {
local order=("$1" "$2")
if probe "$1" && ! probe "$2"; then order=("$2" "$1"); fi
for node in "${order[@]}"; do
  "${dc[@]}" up -d --no-deps --force-recreate --wait --wait-timeout 60 "$node"
  probe "$node" || exit 1
  sleep 3
  probe "$node" || exit 1
done
}
roll_pair cache-a cache-b
roll_pair state-a state-b
