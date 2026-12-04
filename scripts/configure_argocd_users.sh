#!/bin/bash

set -euo pipefail

kubectl patch configmap argocd-cm \
-n argocd --type merge \
-p '{
  "data": {
    "accounts.alpha-developer": "login",
    "accounts.beta-developer": "login",
    "accounts.gamma-developer": "login",
    "users.anonymous.enabled": "false"
  }
}'

kubectl patch configmap argocd-rbac-cm \
-n argocd --type merge \
-p '{
  "data": {
    "policy.default": "role:authenticated",
    "policy.teams.csv": "g, alpha-developer, proj:team-alpha:developer\ng, beta-developer, proj:team-beta:developer\ng, gamma-developer, proj:team-gamma:developer\n"
  }
}'

echo "Argo CD accounts and RBAC configured"
