#!/usr/bin/env bash
# Nebula Graph + Operator + Studio 一键启动脚本
# 用法：bash /AI-server/service/nebula-cluster/start-nebula.sh
# 说明：Operator 已作为本地依赖合并在当前 Chart 的 charts/nebula-operator 中。
# 不覆盖 values.yaml，不删除 PVC。
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CLUSTER_DIR="${CLUSTER_DIR:-${SCRIPT_DIR}}"
RELEASE="${RELEASE:-nebula}"
NAMESPACE="${NAMESPACE:-ai}"
TIMEOUT="${TIMEOUT:-10m}"
STUDIO_NODE_PORT="${STUDIO_NODE_PORT:-30701}"

log() { printf '[%s] %s\n' "$(date '+%F %T')" "$*"; }
fail() { printf '[%s] ERROR: %s\n' "$(date '+%F %T')" "$*" >&2; exit 1; }
trap 'fail "执行失败，行号：${LINENO}，命令：${BASH_COMMAND}"' ERR

command -v helm >/dev/null 2>&1 || fail "未找到 helm"
command -v kubectl >/dev/null 2>&1 || fail "未找到 kubectl"
[[ -f "$CLUSTER_DIR/Chart.yaml" ]] || fail "Chart.yaml 不存在：$CLUSTER_DIR/Chart.yaml"
[[ -f "$CLUSTER_DIR/charts/nebula-operator/Chart.yaml" ]] || fail "未找到内置 Operator 子 Chart：$CLUSTER_DIR/charts/nebula-operator"

cd "$CLUSTER_DIR"
log "检查合并后的 Nebula Chart"
helm dependency list .
helm lint .
helm template "$RELEASE" . -n "$NAMESPACE" >/dev/null

log "检查 NebulaCluster CRD"
if ! kubectl get crd nebulaclusters.apps.nebula-graph.io >/dev/null 2>&1; then
  log "当前集群尚未安装 CRD；将由 Helm 首次安装中的 crds/ 目录创建。"
fi

log "安装或升级 Nebula Operator、Nebula Cluster 和 Studio"
helm upgrade --install "$RELEASE" . \
  --namespace "$NAMESPACE" \
  --create-namespace \
  --wait \
  --timeout "$TIMEOUT"

log "等待 NebulaCluster CRD"
kubectl wait --for=condition=Established crd/nebulaclusters.apps.nebula-graph.io --timeout="$TIMEOUT"

log "等待 Nebula Graph Studio"
studio_deployment="${RELEASE}-nebula-cluster-studio"
if kubectl get deployment "$studio_deployment" -n "$NAMESPACE" >/dev/null 2>&1; then
  kubectl rollout status deployment/"$studio_deployment" -n "$NAMESPACE" --timeout="$TIMEOUT"
fi

log "当前资源："
kubectl get nebulaCluster -n "$NAMESPACE" 2>/dev/null || true
kubectl get deployment,svc,pod -n "$NAMESPACE" -l app.kubernetes.io/name=nebula-graph-studio -o wide 2>/dev/null || true
node_ip="$(kubectl get nodes -o wide --no-headers | awk '$2=="Ready" {print $6; exit}')"
log "Nebula Graph Studio：http://${node_ip:-<节点IP>}:${STUDIO_NODE_PORT}"
