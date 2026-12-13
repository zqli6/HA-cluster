#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${NAMESPACE:-ai}"
RELEASE="${RELEASE:-pxc-cluster}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

command -v helm >/dev/null || { echo "未找到 helm" >&2; exit 1; }
command -v kubectl >/dev/null || { echo "未找到 kubectl" >&2; exit 1; }

helm upgrade --install "${RELEASE}" "${SCRIPT_DIR}" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  --wait \
  --timeout 60m \
  "$@"

kubectl get pxc,pods,svc,pvc -n "${NAMESPACE}"
echo "MySQL: pxc-cluster-proxysql.${NAMESPACE}.svc.cluster.local:3306"
