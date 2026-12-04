#!/bin/bash

echo "=== PLATFORM STATUS ==="
date

echo "=== SYSTEM ==="
nproc
free -h
uptime

echo "=== KUBERNETES ==="
kubectl get nodes

echo "=== ARGO CD ==="
kubectl get applications -n argocd
kubectl get appprojects -n argocd

echo "=== CROSSPLANE ==="
kubectl get pods -n crossplane-system
kubectl get functions
kubectl get xrd
kubectl get compositions

echo "=== WEB APPLICATIONS ==="
kubectl get webapps -A

echo "=== DATABASES ==="
kubectl get databases -A

echo "=== TEAM RESOURCES ==="

for TEAM in team-alpha team-beta team-gamma; do
  echo "=== $TEAM ==="
  kubectl get deployments,statefulsets,pods,svc,pvc -n "$TEAM"
  kubectl get resourcequota,limitrange,networkpolicy -n "$TEAM"
done

echo "=== HTTP TESTS ==="

for NAME in alpha beta gamma; do
  kubectl exec -n "team-$NAME" "deployment/$NAME-web" -- \
  wget -qO- -T 5 "http://$NAME-web:8080"
done

echo "=== DATABASE PERSISTENCE ==="

kubectl exec -n team-beta beta-db-0 -- \
psql -U appuser -d betadb -c \
"SELECT * FROM platform_test;"

echo "=== RESOURCE UTILIZATION ==="
kubectl top nodes
kubectl top pods -n crossplane-system

echo "=== END OF REPORT ==="
