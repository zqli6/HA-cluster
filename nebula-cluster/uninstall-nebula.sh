#!/usr/bin/env bash
set -Eeuo pipefail

RELEASE="${RELEASE:-nebula}"
NAMESPACE="${NAMESPACE:-ai}"
CLUSTER="${CLUSTER:-nebula-cluster}"
TIMEOUT="${TIMEOUT:-180s}"

log() { printf '[%s] %s\n' "$(date '+%F %T')" "$*"; }
warn() { printf '[%s] WARN: %s\n' "$(date '+%F %T')" "$*" >&2; }

command -v kubectl >/dev/null 2>&1 || { echo 'kubectl not found' >&2; exit 1; }

log "Deleting Nebula workloads in ${NAMESPACE}"
kubectl delete deployment "${CLUSTER}-exporter" -n "${NAMESPACE}" --ignore-not-found --wait=false
kubectl delete statefulset "${CLUSTER}-graphd" "${CLUSTER}-metad" "${CLUSTER}-storaged" -n "${NAMESPACE}" --ignore-not-found --wait=false

log "Waiting for Nebula pods to terminate"
for i in $(seq 1 30); do
  if ! kubectl get pod -n "${NAMESPACE}" -l "app.kubernetes.io/cluster=${CLUSTER}" --no-headers 2>/dev/null | grep -q .; then
    break
  fi
  sleep 2
done

log "Deleting Nebula services and ConfigMaps"
kubectl delete service -n "${NAMESPACE}" \
  "${CLUSTER}-exporter-svc" \
  "${CLUSTER}-graphd-headless" \
  "${CLUSTER}-graphd-svc" \
  "${CLUSTER}-metad-headless" \
  "${CLUSTER}-storaged-headless" \
  --ignore-not-found --wait=false
kubectl delete configmap -n "${NAMESPACE}" \
  "${CLUSTER}-graphd" "${CLUSTER}-metad" "${CLUSTER}-storaged" \
  --ignore-not-found --wait=false

log "Deleting Nebula PVCs"
mapfile -t pvcs < <(kubectl get pvc -n "${NAMESPACE}" -o name | grep -E "${CLUSTER}-(graphd|metad|storaged)-|^(persistentvolumeclaim/)?(graphd|metad|storaged)-" || true)
if ((${#pvcs[@]})); then
  kubectl delete -n "${NAMESPACE}" "${pvcs[@]}" --ignore-not-found --wait=false
  sleep 5
  for pvc in "${pvcs[@]}"; do
    name="${pvc#persistentvolumeclaim/}"
    kubectl patch pvc "${name}" -n "${NAMESPACE}" --type=merge -p '{"metadata":{"finalizers":[]}}' 2>/dev/null || true
  done
fi

log "Removing NebulaCluster finalizer and deleting the custom resource"
if kubectl get nebulacluster "${CLUSTER}" -n "${NAMESPACE}" >/dev/null 2>&1; then
  kubectl patch nebulacluster "${CLUSTER}" -n "${NAMESPACE}" --type=merge -p '{"metadata":{"finalizers":[]}}' || true
  kubectl delete nebulacluster "${CLUSTER}" -n "${NAMESPACE}" --ignore-not-found --wait=false
fi

log "Removing leftover Nebula-labeled resources"
kubectl delete pod -n "${NAMESPACE}" -l "app.kubernetes.io/cluster=${CLUSTER}" --ignore-not-found --force --grace-period=0 2>/dev/null || true
kubectl delete replicaset -n "${NAMESPACE}" -l "app.kubernetes.io/cluster=${CLUSTER}" --ignore-not-found --wait=false 2>/dev/null || true

log "Waiting for resources to disappear"
for i in $(seq 1 30); do
  if ! kubectl get nebulacluster "${CLUSTER}" -n "${NAMESPACE}" >/dev/null 2>&1 \
     && ! kubectl get pod -n "${NAMESPACE}" -l "app.kubernetes.io/cluster=${CLUSTER}" --no-headers 2>/dev/null | grep -q .; then
    break
  fi
  sleep 2
done

log "Remaining Nebula resources"
kubectl get nebulacluster,deploy,sts,rs,pod,svc,cm,pvc -n "${NAMESPACE}" 2>/dev/null | grep -i "${CLUSTER}\|nebula" || true
log "Nebula uninstall finished"
