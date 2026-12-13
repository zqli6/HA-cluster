#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${NAMESPACE:-ai}"
RELEASE="${RELEASE:-pxc-cluster}"
PXC_NAME="${PXC_NAME:-pxc-cluster}"
DELETE_PVC="${DELETE_PVC:-false}"
UNINSTALL_TIMEOUT="${UNINSTALL_TIMEOUT:-15m}"

command -v helm >/dev/null || { echo "未找到 helm" >&2; exit 1; }
command -v kubectl >/dev/null || { echo "未找到 kubectl" >&2; exit 1; }

# 必须先删除 PXC CR，让仍在运行的 Operator 按顺序关闭 PXC/ProxySQL Pod。
# 如果先执行 helm uninstall，Operator 可能先被删除，CR 会卡在
# delete-pxc-pods-in-order finalizer，随后 PVC 也会因仍被 Pod 使用而一直 Terminating。
if kubectl get pxc "${PXC_NAME}" -n "${NAMESPACE}" >/dev/null 2>&1; then
  echo "正在由 PXC Operator 安全停止集群 ${PXC_NAME}……"
  kubectl delete pxc "${PXC_NAME}" -n "${NAMESPACE}" --wait=false

  if ! kubectl wait --for=delete "pxc/${PXC_NAME}" -n "${NAMESPACE}" --timeout="${UNINSTALL_TIMEOUT}"; then
    echo "错误：PXC CR 在 ${UNINSTALL_TIMEOUT} 内未删除。" >&2
    echo "请检查 Operator 和 Pod 状态，未确认原因前不会自动移除 finalizer。" >&2
    echo "检查命令：kubectl get pxc,pod -n ${NAMESPACE} | grep ${PXC_NAME}" >&2
    exit 1
  fi
fi

echo "正在卸载 Helm Release ${RELEASE}……"
helm uninstall "${RELEASE}" -n "${NAMESPACE}" --wait --timeout "${UNINSTALL_TIMEOUT}" || {
  # Release 可能已在前一次操作中被删除；没有 Release 时不视为失败。
  if helm status "${RELEASE}" -n "${NAMESPACE}" >/dev/null 2>&1; then
    echo "Helm Release 卸载失败，请检查残留资源。" >&2
    exit 1
  fi
  echo "Helm Release ${RELEASE} 已不存在，继续检查 PVC。"
}

if [[ "${DELETE_PVC}" == "true" ]]; then
  echo "警告：正在删除 ${NAMESPACE} 中属于 ${PXC_NAME} 的 PVC，数据将不可恢复。"
  # 不让 kubectl delete 无限等待；发出删除请求后以有限时长检查结果。
  kubectl delete pvc -n "${NAMESPACE}" \
    -l "app.kubernetes.io/instance=${PXC_NAME}" \
    --ignore-not-found --wait=false

  if ! kubectl wait --for=delete pvc \
    -n "${NAMESPACE}" \
    -l "app.kubernetes.io/instance=${PXC_NAME}" \
    --timeout="${UNINSTALL_TIMEOUT}"; then
    echo "错误：部分 PVC 仍处于 Terminating，通常表示仍有 Pod 占用或存在 finalizer。" >&2
    kubectl get pod,pvc -n "${NAMESPACE}" | grep "${PXC_NAME}" || true
    exit 1
  fi
  echo "PXC PVC 已删除。"
else
  echo "PVC 默认保留。确认不需要数据后再使用 DELETE_PVC=true bash ./uninstall.sh"
fi
