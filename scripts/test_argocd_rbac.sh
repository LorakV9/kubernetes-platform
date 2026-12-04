#!/bin/bash

TEAM="$1"

case "$TEAM" in
  team-alpha|team-beta|team-gamma) ;;
  *) echo "Invalid team"; exit 1 ;;
esac


EXPECTED_USER="${TEAM#team-}-developer"

CURRENT_USER=$(argocd account get-user-info | awk '/^Username:/ {print $2}')

if [ "$CURRENT_USER" != "$EXPECTED_USER" ]; then
    echo "ERROR: Incorrect logged-in user"
    echo "Expected: $EXPECTED_USER"
    echo "Actual: $CURRENT_USER"
    exit 1
fi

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
