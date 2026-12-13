#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE="${IMAGE:-mysql-pxc-init:1.0.0}"
OUTPUT="${OUTPUT:-${SCRIPT_DIR}/mysql-pxc-init-1.0.0.tar}"

command -v docker >/dev/null || { echo "未找到 docker" >&2; exit 1; }

echo "构建初始化镜像：${IMAGE}"
docker build -t "${IMAGE}" "${SCRIPT_DIR}"

echo "检查镜像内 SQL 文件"
docker run --rm --entrypoint sh "${IMAGE}" -c 'ls -lh /opt/init-sql'

echo "导出离线镜像：${OUTPUT}"
docker save "${IMAGE}" -o "${OUTPUT}"
echo "完成。请将镜像导入所有可能运行初始化 Job 的 Kubernetes 节点。"
