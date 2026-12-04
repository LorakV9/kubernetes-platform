#!/bin/bash

TEAM="$1"

case "$TEAM" in
  team-alpha|team-beta|team-gamma) ;;
  *) echo "Invalid team"; exit 1 ;;
esac

echo "=== LOGGED USER ==="
argocd account get-user-info

echo "=== VISIBLE APPLICATIONS ==="
argocd app list

for TARGET in team-alpha team-beta team-gamma; do

  echo "=== ACCESS TO $TARGET ==="

  echo "GET:"
  argocd account can-i get applications \
  "$TARGET/$TARGET-workloads"

  echo "SYNC:"
  argocd account can-i sync applications \
  "$TARGET/$TARGET-workloads"

done

echo "=== PLATFORM ROOT ACCESS ==="

argocd account can-i get applications \
default/platform-root

echo "=== DELETE OWN APPLICATION ==="

argocd account can-i delete applications \
"$TEAM/$TEAM-workloads"
