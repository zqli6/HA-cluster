#!/bin/bash
#=====================================================================
# es-backup.sh - Elasticsearch 备份恢复脚本（Helm / ECK，K8s 环境）
#=====================================================================

set -uo pipefail
set +H  # 禁用历史扩展，防止密码中的 ! 被解释
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin
umask 077   # 备份文件默认仅属主可读写

# --- 配置（脚本含默认密码，请设置 chmod 700 es-backup.sh；可用环境变量覆盖）---
NAMESPACE="${NAMESPACE:-ai}"
CLUSTER_NAME="${CLUSTER_NAME:-elasticsearch}"   # ECK Elasticsearch CR 名 / Helm release 名
ES_CONTAINER="${ES_CONTAINER:-elasticsearch}"   # Pod 内 ES 容器名

# 连接配置
K8S_MODE="${K8S_MODE:-exec}"                    # exec | nodeport | portforward
ES_HOST="${ES_HOST:-}"
ES_PORT="${ES_PORT:-9200}"
ES_SCHEME="${ES_SCHEME:-http}"                  # http | https
ES_USER="${ES_USER:-elastic}"
ES_PASSWORD="${ES_PASSWORD:-5pX!8b.N7f3j}"

# 备份配置
BACKUP_DIR="${BACKUP_DIR:-/data/es-backup}"
BACKUP_MODE="${BACKUP_MODE:-snapshot}"           # dump | snapshot（默认 snapshot）
INDICES="${INDICES:-_all}"                      # _all 或逗号分隔的索引名
RESTORE_MODE="${RESTORE_MODE:-merge}"           # merge | replace（replace 会先删已存在索引）
RETENTION_DAYS="${RETENTION_DAYS:-7}"
SCROLL_SIZE="${SCROLL_SIZE:-5000}"
SCROLL_TIME="${SCROLL_TIME:-5m}"
BULK_SIZE="${BULK_SIZE:-15000000}"              # bulk 请求最大字节数（官方建议 5-15MB 起步）
SNAPSHOT_REPO="${SNAPSHOT_REPO:-nfs_backup}"
CURL_CONNECT_TIMEOUT="${CURL_CONNECT_TIMEOUT:-5}"   # curl 连接超时（秒）
CURL_MAX_TIME="${CURL_MAX_TIME:-600}"               # curl 单请求总超时（秒）
REINDEX_MAX_WAIT="${REINDEX_MAX_WAIT:-21600}"       # reindex 最长等待（秒，默认 6 小时）
SNAPSHOT_MAX_WAIT="${SNAPSHOT_MAX_WAIT:-21600}"     # 快照创建最长等待（秒，默认 6 小时）
MIN_FREE_GB="${MIN_FREE_GB:-1}"                     # dump 最低剩余空间（GB）

POD_NAME=""            # 运行中选定；可通过 --pod 显式指定
POD_EXPLICIT=false
K8S_MODE_EXPLICIT=false
CLUSTER_EXPLICIT=false
ECK_MODE=false
ASSUME_YES=false
ALLOW_VERSION_MISMATCH=false
RESTORE_DIR=""
SNAPSHOT_NAME=""
RESTORE_ERRORS_DIR=""

# 恢复时记录「新建索引 + settings 文件」，供中断兜底还原 refresh/副本
CREATED_INDICES_FILE=""


log() {
    printf '%s - %s\n' "$(date +'%Y-%m-%d %H:%M:%S')" "$*"
}

die() {
    log "错误: $*" >&2
    exit 1
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || die "缺少依赖命令: $1"
}

show_usage() {
    cat <<EOF
Elasticsearch 备份恢复脚本（在 Kubernetes master 节点执行，支持 Helm / ECK）

用法:
    $0 <命令> [选项]

命令:
    backup                  备份 ES 数据（dump 或 snapshot）
    restore                 从备份恢复 ES 数据
    list                    列出宿主机上的备份
    status                  检查 k8s 权限、Pod 健康、ES 集群状态、备份目录统计

通用选项:
    --backup-dir DIR        备份根目录（默认 /data/es-backup）
    -n, --namespace NS      K8s 命名空间（默认 ai）
    --cluster NAME          ES 集群名（ECK CR 名 / Helm release 名，默认 elasticsearch）
    --k8s-mode MODE         连接方式 exec|nodeport|portforward（默认 exec）
    --eck                   自动发现 ECK 集群名与 HTTP TLS 配置
    --pod POD               指定 exec 模式使用的 Pod（默认自动发现健康 Pod）
    -H, --host HOST         ES 地址（nodeport/portforward 场景）
    -p, --port PORT         ES 端口（默认 9200）
    -u, --user USER         ES 用户名（默认 elastic）
    -P, --password PASS     ES 密码（默认已写入脚本）
    -s, --scheme SCHEME     协议 http|https（默认 http）
    -m, --mode MODE         备份模式 dump|snapshot（默认 snapshot）
    -i, --indices INDICES   索引列表，逗号分隔（默认 _all，排除系统索引）
    --retain DAYS           备份保留天数（默认 7，0=不清理）
    --scroll-size SIZE      每批获取文档数（默认 5000）
    --scroll-time TIME      Scroll 上下文保持时间（默认 5m）
    --bulk-size BYTES       bulk 请求最大字节数（默认 15000000 ≈ 15MB）

snapshot 专用:
    --snapshot-repo NAME    快照仓库名称（默认 nfs_backup）
    --snapshot-name NAME    恢复时指定快照名称

恢复专用:
    --restore-dir DIR       恢复时指定备份目录
    --restore-mode MODE     恢复模式 merge|replace（默认 merge；replace 会先删已存在索引）
    -y, --yes               跳过交互确认（无人值守）
    --allow-version-mismatch  允许跨 ES 主版本恢复（不代表兼容，可能因 mapping/settings 变化失败）

示例:
    # ECK 集群自动发现 + exec 备份（默认）
    $0 backup --eck -n ai

    # 指定 Pod 备份
    $0 backup --pod elasticsearch-es-data-0 -n ai

    # nodeport 备份（旧 Helm 集群）
    $0 backup -H 192.168.104.197 -p 31001

    # 备份指定索引
    $0 backup -i "app-logs,products"

    # 列出备份
    $0 list --backup-dir /data/es-backup

    # 恢复 dump 备份
    $0 restore --restore-dir /data/es-backup/20260815_034943 --yes

    # 从 snapshot 恢复
    $0 restore -m snapshot --snapshot-name snap_20260815_034943 --yes

注意:
  - dump 模式不依赖共享存储，通过 Scroll API 导出 ndjson。
  - snapshot 模式为 fs 仓库，需要所有节点 path.repo 指向同一共享存储（NFS/RWX PVC），
    或使用 repository-s3 插件（对象存储）。
  - ES_PASSWORD 默认写入脚本，可用环境变量覆盖；建议执行 chmod 700 "$0"。
EOF
}

# --- 解析全局选项 ---
parse_options() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help)            show_usage; exit 0 ;;
            -H|--host)            [[ $# -ge 2 ]] || die "$1 缺少参数"; ES_HOST="$2"; shift 2 ;;
            -p|--port)            [[ $# -ge 2 ]] || die "$1 缺少参数"; ES_PORT="$2"; shift 2 ;;
            -u|--user)            [[ $# -ge 2 ]] || die "$1 缺少参数"; ES_USER="$2"; shift 2 ;;
            -P|--password)        [[ $# -ge 2 ]] || die "$1 缺少参数"; ES_PASSWORD="$2"; shift 2 ;;
            -s|--scheme)          [[ $# -ge 2 ]] || die "$1 缺少参数"; ES_SCHEME="$2"; shift 2 ;;
            -n|--namespace)       [[ $# -ge 2 ]] || die "$1 缺少参数"; NAMESPACE="$2"; shift 2 ;;
            --cluster)            [[ $# -ge 2 ]] || die "$1 缺少参数"; CLUSTER_NAME="$2"; CLUSTER_EXPLICIT=true; shift 2 ;;
            --backup-dir|-d)      [[ $# -ge 2 ]] || die "$1 缺少参数"; BACKUP_DIR="$2"; shift 2 ;;
            -m|--mode)            [[ $# -ge 2 ]] || die "$1 缺少参数"; BACKUP_MODE="$2"; shift 2 ;;
            -i|--indices)         [[ $# -ge 2 ]] || die "$1 缺少参数"; INDICES="$2"; shift 2 ;;
            --scroll-size)        [[ $# -ge 2 ]] || die "$1 缺少参数"; SCROLL_SIZE="$2"; shift 2 ;;
            --scroll-time)        [[ $# -ge 2 ]] || die "$1 缺少参数"; SCROLL_TIME="$2"; shift 2 ;;
            --retain)             [[ $# -ge 2 ]] || die "$1 缺少参数"; RETENTION_DAYS="$2"; shift 2 ;;
            --bulk-size)          [[ $# -ge 2 ]] || die "$1 缺少参数"; BULK_SIZE="$2"; shift 2 ;;
            --snapshot-repo)      [[ $# -ge 2 ]] || die "$1 缺少参数"; SNAPSHOT_REPO="$2"; shift 2 ;;
            --snapshot-name)      [[ $# -ge 2 ]] || die "$1 缺少参数"; SNAPSHOT_NAME="$2"; shift 2 ;;
            --restore-dir)        [[ $# -ge 2 ]] || die "$1 缺少参数"; RESTORE_DIR="$2"; shift 2 ;;
            --restore-mode)       [[ $# -ge 2 ]] || die "$1 缺少参数"; RESTORE_MODE="$2"; shift 2 ;;
            --k8s-mode)           [[ $# -ge 2 ]] || die "$1 缺少参数"; K8S_MODE="$2"; K8S_MODE_EXPLICIT=true; shift 2 ;;
            --pod)                [[ $# -ge 2 ]] || die "$1 缺少参数"; POD_NAME="$2"; POD_EXPLICIT=true; shift 2 ;;
            --eck)                ECK_MODE=true; shift ;;
            -y|--yes)             ASSUME_YES=true; shift ;;
            --allow-version-mismatch) ALLOW_VERSION_MISMATCH=true; shift ;;
            *)                    die "未知参数: $1（用 $0 --help 查看帮助）" ;;
        esac
    done
}

# --- 依赖与权限检查 ---
need_kubectl() {
    [[ "$K8S_MODE" == "exec" || "$ECK_MODE" == "true" ]]
}

check_host_dependencies() {
    require_command python3
    if need_kubectl; then
        require_command kubectl
    fi
    if [[ "$K8S_MODE" != "exec" ]]; then
        require_command curl
    fi
}

check_kubernetes_access() {
    need_kubectl || return 0

    kubectl get namespace "$NAMESPACE" >/dev/null 2>&1 || \
        die "无法访问命名空间 '$NAMESPACE'，请检查 kubeconfig"

    local permission=""
    for permission in get list; do
        if [[ "$(kubectl auth can-i "$permission" pods -n "$NAMESPACE" 2>/dev/null)" != "yes" ]]; then
            die "当前 kubeconfig 缺少 pods/$permission 权限（namespace: $NAMESPACE）"
        fi
    done

    if [[ "$ECK_MODE" == "true" ]]; then
        for permission in get list; do
            if [[ "$(kubectl auth can-i "$permission" elasticsearches.elasticsearch.k8s.elastic.co -n "$NAMESPACE" 2>/dev/null)" != "yes" ]]; then
                die "当前 kubeconfig 缺少 elasticsearches 的 $permission 权限（--eck 模式需要）"
            fi
        done
    fi

    if [[ "$K8S_MODE" == "exec" ]]; then
        if [[ "$(kubectl auth can-i create pods/exec -n "$NAMESPACE" 2>/dev/null)" != "yes" ]]; then
            die "当前 kubeconfig 缺少 pods/exec 权限（namespace: $NAMESPACE）"
        fi
    fi
}

# --- ECK 自动发现 ---
eck_discover() {
    local es_name=""
    if [[ "$CLUSTER_EXPLICIT" == "true" ]]; then
        es_name="$CLUSTER_NAME"
    else
        es_name="$(kubectl get elasticsearch -n "$NAMESPACE" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || true)"
        [[ -n "$es_name" ]] && CLUSTER_NAME="$es_name"
    fi

    if [[ -n "$es_name" ]]; then
        log "ECK 集群: $es_name"
        local tls_disabled=""
        tls_disabled="$(kubectl get elasticsearch "$es_name" -n "$NAMESPACE" \
            -o jsonpath='{.spec.http.tls.selfSignedCertificate.disabled}' 2>/dev/null || true)"
        if [[ "$tls_disabled" == "true" ]]; then
            ES_SCHEME="http"
        else
            ES_SCHEME="https"
        fi
        log "HTTP 协议: ${ES_SCHEME}"
    else
        log "未找到 ECK Elasticsearch CR，按标签/名称发现 Pod"
    fi

    if [[ -z "$ES_HOST" ]]; then
        K8S_MODE="exec"
    fi
}

# --- Pod 发现与选择 ---
pod_is_ready() {
    local pod="$1"
    local phase="" ready=""
    phase="$(kubectl get pod "$pod" -n "$NAMESPACE" -o jsonpath='{.status.phase}' 2>/dev/null)" || return 1
    ready="$(kubectl get pod "$pod" -n "$NAMESPACE" -o jsonpath='{range .status.conditions[?(@.type=="Ready")]}{.status}{end}' 2>/dev/null)" || return 1
    [[ "$phase" == "Running" && "$ready" == "True" ]]
}

discover_es_pods() {
    local pods=""
    # 1) ECK 标签
    pods="$(kubectl get pods -n "$NAMESPACE" \
        -l "elasticsearch.k8s.elastic.co/cluster-name=${CLUSTER_NAME}" \
        -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null || true)"
    # 2) Helm 标签
    [[ -n "$pods" ]] || pods="$(kubectl get pods -n "$NAMESPACE" \
        -l "app.kubernetes.io/name=elasticsearch" \
        -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null || true)"
    # 3) 通用标签
    [[ -n "$pods" ]] || pods="$(kubectl get pods -n "$NAMESPACE" \
        -l "app=elasticsearch" \
        -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null || true)"
    echo "$pods"
}

select_healthy_pod() {
    # 用户显式指定 --pod 时，仅校验其就绪
    if [[ "$POD_EXPLICIT" == "true" ]]; then
        pod_is_ready "$POD_NAME" || die "指定的 Pod 未就绪: $POD_NAME"
        # 校验容器名存在（避免 es_curl 用 -c 指定容器时才暴露错误）
        local container_names=""
        container_names="$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.containers[*].name}' 2>/dev/null || true)"
        if [[ -z "$container_names" || " $container_names " != *" $ES_CONTAINER "* ]]; then
            die "Pod $POD_NAME 中不存在容器 '$ES_CONTAINER'（实际: ${container_names:-无}）"
        fi
        log "使用指定 Pod: $POD_NAME"
        return 0
    fi

    local pods=""
    pods="$(discover_es_pods)"
    [[ -n "$pods" ]] || die "未找到 ES Pod（cluster: ${CLUSTER_NAME}）"

    while IFS= read -r pod; do
        [[ -n "$pod" ]] || continue
        if ! pod_is_ready "$pod"; then
            log "跳过未就绪 Pod: $pod"
            continue
        fi
        POD_NAME="$pod"
        if es_curl GET "/_cluster/health" | grep -q '"cluster_name"'; then
            log "已选择健康 ES Pod: $POD_NAME"
            return 0
        fi
        log "Pod $pod 就绪但 ES 连接失败，尝试下一个"
        POD_NAME=""
    done <<< "$pods"

    die "没有可连接的健康 ES Pod，请检查 Pod 状态、容器名和 ES 凭据"
}

# --- ES 请求封装 ---
# 索引名 URL 编码（ES 索引名允许 + 等字符，直接拼 URL 会出错）
url_encode() {
    python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$1"
}

es_base_url() {
    if [[ "$K8S_MODE" == "exec" ]]; then
        echo "${ES_SCHEME}://localhost:${ES_PORT}"
    else
        echo "${ES_SCHEME}://${ES_HOST}:${ES_PORT}"
    fi
}

# es_curl METHOD PATH [BODY]
# body 可选；exec 模式通过 stdin 把 body 传给 Pod 内 curl（避免 shell 拼接）
es_curl() {
    local method="$1" path="$2" body="${3:-}"
    local url=""
    url="$(es_base_url)${path}"

    if [[ "$K8S_MODE" == "exec" ]]; then
        if [[ -n "$body" ]]; then
            printf '%s' "$body" | kubectl exec -i "$POD_NAME" -n "$NAMESPACE" -c "$ES_CONTAINER" -- \
                curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -X "$method" -u "${ES_USER}:${ES_PASSWORD}" \
                -H 'Content-Type: application/json' --data-binary @- "$url"
        else
            kubectl exec "$POD_NAME" -n "$NAMESPACE" -c "$ES_CONTAINER" -- \
                curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -X "$method" -u "${ES_USER}:${ES_PASSWORD}" \
                -H 'Content-Type: application/json' "$url"
        fi
    else
        if [[ -n "$body" ]]; then
            curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -X "$method" -u "${ES_USER}:${ES_PASSWORD}" \
                -H 'Content-Type: application/json' --data-binary "$body" "$url"
        else
            curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -X "$method" -u "${ES_USER}:${ES_PASSWORD}" \
                -H 'Content-Type: application/json' "$url"
        fi
    fi
}

# es_status_code METHOD PATH  -> 打印 HTTP 状态码
es_status_code() {
    local method="$1" path="$2"
    local url=""
    url="$(es_base_url)${path}"

    if [[ "$K8S_MODE" == "exec" ]]; then
        kubectl exec "$POD_NAME" -n "$NAMESPACE" -c "$ES_CONTAINER" -- \
            curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -o /dev/null -w '%{http_code}' -X "$method" \
            -u "${ES_USER}:${ES_PASSWORD}" "$url"
    else
        curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -o /dev/null -w '%{http_code}' -X "$method" \
            -u "${ES_USER}:${ES_PASSWORD}" "$url"
    fi
}

# es_bulk FILE  -> 将 ndjson 文件通过 _bulk 导入
es_bulk() {
    local file="$1"
    local url=""
    url="$(es_base_url)/_bulk"

    if [[ "$K8S_MODE" == "exec" ]]; then
        kubectl exec -i "$POD_NAME" -n "$NAMESPACE" -c "$ES_CONTAINER" -- \
            curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -X POST -u "${ES_USER}:${ES_PASSWORD}" \
            -H 'Content-Type: application/x-ndjson' --data-binary @- "$url" < "$file"
    else
        curl -sS -k --fail --connect-timeout "${CURL_CONNECT_TIMEOUT}" --max-time "${CURL_MAX_TIME}" -X POST -u "${ES_USER}:${ES_PASSWORD}" \
            -H 'Content-Type: application/x-ndjson' --data-binary "@${file}" "$url"
    fi
}

# --- 校验参数 ---
validate_config() {
    [[ "$K8S_MODE" == "exec" || "$K8S_MODE" == "nodeport" || "$K8S_MODE" == "portforward" ]] || die "K8S_MODE 必须是 exec、nodeport 或 portforward"
    [[ "$ES_SCHEME" == "http" || "$ES_SCHEME" == "https" ]] || die "ES_SCHEME 必须是 http 或 https"
    [[ "$BACKUP_MODE" == "dump" || "$BACKUP_MODE" == "snapshot" ]] || die "BACKUP_MODE 必须是 dump 或 snapshot"
    [[ "$RESTORE_MODE" == "merge" || "$RESTORE_MODE" == "replace" ]] || die "RESTORE_MODE 必须是 merge 或 replace"
    [[ "$RETENTION_DAYS" =~ ^[0-9]+$ ]] || die "RETENTION_DAYS 必须是非负整数"
    [[ "$SCROLL_SIZE" =~ ^[1-9][0-9]*$ ]] || die "SCROLL_SIZE 必须是正整数"
    [[ "$SCROLL_TIME" =~ ^[0-9]+(ms|s|m|h)$ ]] || die "SCROLL_TIME 格式非法（如 5m、30s）: $SCROLL_TIME"
    [[ "$BULK_SIZE" =~ ^[1-9][0-9]*$ ]] || die "BULK_SIZE 必须是正整数"
    [[ "$BULK_SIZE" -le 100000000 ]] || die "BULK_SIZE 超过 100MB（ES 默认 http.max_content_length），会被整批拒绝"
    [[ "$ES_PORT" =~ ^[0-9]+$ && "$ES_PORT" -ge 1 && "$ES_PORT" -le 65535 ]] || die "ES_PORT 非法: $ES_PORT"
    [[ "$CURL_CONNECT_TIMEOUT" =~ ^[0-9]+$ ]] || die "CURL_CONNECT_TIMEOUT 必须是非负整数"
    [[ "$CURL_MAX_TIME" =~ ^[0-9]+$ ]] || die "CURL_MAX_TIME 必须是非负整数"
    [[ "$REINDEX_MAX_WAIT" =~ ^[1-9][0-9]*$ ]] || die "REINDEX_MAX_WAIT 必须是正整数"
    [[ "$SNAPSHOT_MAX_WAIT" =~ ^[1-9][0-9]*$ ]] || die "SNAPSHOT_MAX_WAIT 必须是正整数"
    [[ "$MIN_FREE_GB" =~ ^[0-9]+$ ]] || die "MIN_FREE_GB 必须是非负整数"
    [[ "$SNAPSHOT_REPO" =~ ^[A-Za-z0-9._-]+$ ]] || die "非法 Snapshot 仓库名: $SNAPSHOT_REPO"
    [[ "$INDICES" == "_all" || "$INDICES" =~ ^[A-Za-z0-9._,*?-]+$ ]] || die "非法索引表达式: $INDICES"
}

# --- 预检 ---
pre_check() {
    validate_config
    [[ -n "$NAMESPACE" ]] || die "NAMESPACE 不能为空"
    [[ -n "$ES_USER" ]] || die "ES_USER 不能为空"
    [[ -n "$ES_PASSWORD" ]] || die "ES_PASSWORD 不能为空"

    check_host_dependencies

    if [[ "$ECK_MODE" == "true" ]]; then
        eck_discover
    fi

    check_kubernetes_access

    if [[ "$K8S_MODE" == "exec" ]]; then
        select_healthy_pod
    else
        [[ -n "$ES_HOST" ]] || die "nodeport/portforward 模式必须指定 --host"
    fi

    log "测试 ES 连接..."
    local health=""
    health="$(es_curl GET "/_cluster/health")" || die "连接 ES 失败"
    if echo "$health" | grep -q '"cluster_name"'; then
        local status="" cname=""
        cname="$(echo "$health" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("cluster_name",""))' 2>/dev/null)"
        status="$(echo "$health" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("status",""))' 2>/dev/null)"
        log "集群: ${cname:-?}, 状态: ${status:-?}"
    else
        die "无法连接 ES（认证失败或地址错误）: $health"
    fi
}

# --- 索引列表 ---
get_indices() {
    if [[ "$INDICES" != "_all" ]]; then
        echo "$INDICES" | tr ',' '\n'
        return 0
    fi

    local resp=""
    resp="$(es_curl GET "/_cat/indices?h=index&format=json")" || die "获取索引列表失败"
    echo "$resp" | python3 -c "
import sys, json
for idx in json.load(sys.stdin):
    name = idx['index']
    if not name.startswith('.'):
        print(name)
" 2>/dev/null
}

# --- 备份：dump 模式 ---
backup_one_index() {
    local index="$1" backup_path="$2"
    local esc_index=""
    esc_index="$(url_encode "$index")"
    local data_file="${backup_path}/${index}_data.ndjson"
    local mapping_file="${backup_path}/${index}_mapping.json"
    local settings_file="${backup_path}/${index}_settings.json"
    local partial="${data_file}.part"

    rm -f "$partial"

    # mapping + settings
    if ! es_curl GET "/${esc_index}/_mapping" > "$mapping_file" 2>/dev/null; then
        log "✗ ${index}: 获取 mapping 失败"; return 1
    fi
    if ! es_curl GET "/${esc_index}/_settings" > "$settings_file" 2>/dev/null; then
        log "✗ ${index}: 获取 settings 失败"; return 1
    fi

    # 首次 search（开启 scroll）
    local init_resp=""
    init_resp="$(es_curl GET "/${esc_index}/_search?scroll=${SCROLL_TIME}" "{\"size\":${SCROLL_SIZE}}")" || {
        log "✗ ${index}: search 请求失败"; return 1
    }
    if ! echo "$init_resp" | grep -q '"hits"'; then
        log "✗ ${index}: search 返回异常: ${init_resp}"; return 1
    fi

    echo "$init_resp" | python3 -c "
import sys, json
d = json.load(sys.stdin)
for h in d.get('hits', {}).get('hits', []):
    action = {'_index': h['_index'], '_id': h['_id']}
    if h.get('_routing'):
        action['_routing'] = h['_routing']
    print(json.dumps({'index': action}))
    print(json.dumps(h['_source']))
" > "$partial"

    local scroll_id=""
    scroll_id="$(echo "$init_resp" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("_scroll_id",""))' 2>/dev/null)"

    # scroll 循环（中途失败必须记为失败，不能静默截断）
    local scroll_ok=true
    while [[ -n "$scroll_id" ]]; do
        local resp="" batch="" new_scroll_id=""
        resp="$(es_curl POST "/_search/scroll" "{\"scroll\":\"${SCROLL_TIME}\",\"scroll_id\":\"${scroll_id}\"}")" || { scroll_ok=false; break; }
        if ! echo "$resp" | grep -q '"hits"'; then
            scroll_ok=false; break
        fi
        batch="$(echo "$resp" | python3 -c "
import sys, json
d = json.load(sys.stdin)
for h in d.get('hits', {}).get('hits', []):
    action = {'_index': h['_index'], '_id': h['_id']}
    if h.get('_routing'):
        action['_routing'] = h['_routing']
    print(json.dumps({'index': action}))
    print(json.dumps(h['_source']))
" 2>/dev/null)"
        new_scroll_id="$(echo "$resp" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("_scroll_id",""))' 2>/dev/null)"

        [[ -n "$batch" ]] || break
        echo "$batch" >> "$partial"
        scroll_id="$new_scroll_id"
    done

    # 清理 scroll 上下文
    [[ -n "$scroll_id" ]] && es_curl DELETE "/_search/scroll" "{\"scroll_id\":\"${scroll_id}\"}" >/dev/null 2>&1 || true

    if [[ "$scroll_ok" != "true" ]]; then
        log "✗ ${index}: scroll 中断，备份不完整"
        rm -f "$partial"
        return 1
    fi

    local total_docs=""
    total_docs=$(( $(wc -l < "$partial" 2>/dev/null || echo 0) / 2 ))

    if [[ -s "$partial" ]]; then
        mv -f "$partial" "$data_file" || { log "✗ ${index}: 写入数据文件失败"; return 1; }
    else
        : > "$data_file"
        rm -f "$partial"
    fi

    log "✓ ${index}: ${total_docs} 文档"
    return 0
}

# --- 备份集群级元数据（alias / template / pipeline / ILM）---
# dump 的 Scroll 只能导出索引文档，这些集群级配置在 cluster state 里，需单独 GET
# 返回 0=全部成功，非 0=失败项数
backup_metadata() {
    local backup_path="$1"
    log "备份集群元数据（alias/template/pipeline/ILM）..."
    local failed=0

    es_curl GET "/_alias" > "${backup_path}/aliases.json" 2>/dev/null || failed=$((failed+1))
    es_curl GET "/_ingest/pipeline" > "${backup_path}/pipelines.json" 2>/dev/null || failed=$((failed+1))
    es_curl GET "/_index_template" > "${backup_path}/index_templates.json" 2>/dev/null || failed=$((failed+1))
    es_curl GET "/_component_template" > "${backup_path}/component_templates.json" 2>/dev/null || failed=$((failed+1))
    es_curl GET "/_ilm/policy" > "${backup_path}/ilm_policies.json" 2>/dev/null || failed=$((failed+1))

    if [[ $failed -gt 0 ]]; then
        log "⚠ 元数据导出有 ${failed} 项失败"
    else
        log "✓ 元数据导出完成"
    fi
    return "$failed"
}

# --- 备份完整性：生成 SHA256 manifest ---
gen_sha256() {
    local backup_path="$1"
    ( cd "$backup_path" && find . -type f \
        ! -name 'manifest.sha256' ! -name 'BACKUP_OK' ! -name 'BACKUP_FAILED' \
        -print0 | sort -z | xargs -0 sha256sum 2>/dev/null ) > "${backup_path}/manifest.sha256"
    [[ -s "${backup_path}/manifest.sha256" ]] || return 1
    log "✓ 已生成 SHA256 清单: manifest.sha256"
    return 0
}

# --- 恢复前校验 SHA256 ---
verify_sha256() {
    local backup_path="$1"
    [[ -f "${backup_path}/manifest.sha256" ]] || { log "⚠ 无 manifest.sha256，跳过完整性校验"; return 0; }
    log "校验备份完整性（sha256sum -c）..."
    if ( cd "$backup_path" && sha256sum -c manifest.sha256 >/dev/null 2>&1 ); then
        log "✓ 完整性校验通过"
        return 0
    else
        log "✗ 完整性校验失败，备份文件可能损坏或不完整"
        return 1
    fi
}

# --- 磁盘空间预检（dump 写本地，空间不足会写满磁盘）---
check_disk_space() {
    local dir="$1" free_kb=""
    [[ -n "$MIN_FREE_GB" && "$MIN_FREE_GB" != "0" ]] || return 0
    free_kb="$(df -Pk "$dir" 2>/dev/null | awk 'NR==2 {print $4}')"
    if [[ -n "$free_kb" && "$free_kb" -lt $((MIN_FREE_GB * 1024 * 1024)) ]]; then
        die "备份目录剩余空间不足（可用 $((free_kb / 1024 / 1024)) GB < 要求 ${MIN_FREE_GB} GB）: $dir"
    fi
}

backup_dump() {
    local date_tag="" backup_path=""
    date_tag="$(date +%Y%m%d_%H%M%S)"
    backup_path="${BACKUP_DIR}/${date_tag}"
    mkdir -p "$backup_path" || die "无法创建备份目录: $backup_path"
    check_disk_space "$backup_path"

    log "开始 Dump 备份 -> $backup_path"

    local indices=""
    indices="$(get_indices)" || die "获取索引列表失败"
    if [[ -z "$indices" ]]; then
        die "未找到可备份的业务索引"
    fi
    echo "$indices" > "${backup_path}/indices.txt"
    log "待备份索引: $(echo "$indices" | wc -l | tr -d ' ') 个"

    local total=0 failed=0
    while IFS= read -r index; do
        [[ -n "$index" ]] || continue
        total=$((total + 1))
        if ! backup_one_index "$index" "$backup_path"; then
            failed=$((failed + 1))
        fi
    done <<< "$indices"

    # 备份集群级元数据（alias/template/pipeline/ILM）
    local meta_failed=0
    backup_metadata "$backup_path"
    meta_failed=$?

    # 元信息（含状态标记）
    local cluster_name="" es_version="" status="success"
    cluster_name="$(es_curl GET "/" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("cluster_name",""))' 2>/dev/null)"
    es_version="$(es_curl GET "/" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("version",{}).get("number",""))' 2>/dev/null)"
    [[ $failed -gt 0 || $meta_failed -gt 0 ]] && status="failed"
    cat > "${backup_path}/backup_meta.json" <<METAEOF
{
  "date": "${date_tag}",
  "mode": "dump",
  "cluster": "${cluster_name}",
  "es_version": "${es_version}",
  "indices_count": ${total},
  "failed_count": ${failed},
  "metadata_failed": ${meta_failed},
  "status": "${status}"
}
METAEOF

    if [[ $failed -gt 0 || $meta_failed -gt 0 ]]; then
        touch "${backup_path}/BACKUP_FAILED"
        die "备份完成，但有 ${failed} 个索引失败、${meta_failed} 项元数据失败（共 ${total} 个索引）"
    fi
    # 顺序：先 SHA256，全部成功后才写 BACKUP_OK（OK 必须是最后一步）
    gen_sha256 "$backup_path" || { touch "${backup_path}/BACKUP_FAILED"; die "备份完成但 SHA256 清单生成失败"; }
    touch "${backup_path}/BACKUP_OK"
    log "✓ 备份完成，共 ${total} 个索引 -> $backup_path"
}

# --- 备份：snapshot 模式 ---
backup_snapshot() {
    log "开始 Snapshot 备份（仓库: ${SNAPSHOT_REPO}）..."

    # 预检仓库：仓库必须由管理员预先创建（fs 需 NFS/RWX，s3 需 repository-s3 插件），脚本不再自动创建
    local repo_info=""
    repo_info="$(es_curl GET "/_snapshot/${SNAPSHOT_REPO}")"
    if [[ -z "$repo_info" ]] || echo "$repo_info" | grep -q '"error"'; then
        die "无法查询仓库 ${SNAPSHOT_REPO}，请确认已预配置并验证（fs 需所有节点 path.repo 指向同一共享存储 NFS/RWX，s3 需 repository-s3 插件）: $repo_info"
    fi
    if echo "$repo_info" | grep -q "repository_missing_exception"; then
        die "仓库 ${SNAPSHOT_REPO} 不存在。请先在 ES 中注册仓库（PUT /_snapshot/${SNAPSHOT_REPO}），脚本不会自动创建"
    fi

    # 验证所有节点都能访问仓库
    log "验证仓库（所有节点可访问）..."
    local verify_resp=""
    verify_resp="$(es_curl POST "/_snapshot/${SNAPSHOT_REPO}/_verify")"
    if ! echo "$verify_resp" | grep -q '"nodes"'; then
        die "仓库验证失败: $verify_resp"
    fi
    log "✓ 仓库验证通过"

    local snapshot_name="snap_$(date +%Y%m%d_%H%M%S)"
    local indices_param=""
    [[ "$INDICES" != "_all" ]] && indices_param="\"indices\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$INDICES"),"

    log "创建快照: ${snapshot_name}"
    local resp=""
    resp="$(es_curl PUT "/_snapshot/${SNAPSHOT_REPO}/${snapshot_name}" \
        "{${indices_param}\"ignore_unavailable\":true,\"include_global_state\":false}")"
    if ! echo "$resp" | grep -q '"accepted":true'; then
        die "快照提交失败: $resp"
    fi

    # 轮询快照状态直到完成（不用 wait_for_completion=true，避免大快照超过 CURL_MAX_TIME 被误判失败）
    log "✓ 快照已提交，等待完成..."
    local tries=0 state=""
    while [[ $((tries * 5)) -lt "$SNAPSHOT_MAX_WAIT" ]]; do
        state="$(es_curl GET "/_snapshot/${SNAPSHOT_REPO}/${snapshot_name}" \
            | python3 -c 'import sys,json;print(json.load(sys.stdin).get("snapshots",[{}])[0].get("state",""))' 2>/dev/null)"
        if [[ "$state" == "SUCCESS" ]]; then
            break
        elif [[ "$state" == "FAILED" || "$state" == "PARTIAL" ]]; then
            die "快照创建失败（状态: ${state}，快照: ${snapshot_name}）"
        fi
        sleep 5
        tries=$((tries + 1))
    done

    if [[ "$state" != "SUCCESS" ]]; then
        die "快照超时未完成（快照: ${snapshot_name}，已等 ${SNAPSHOT_MAX_WAIT}s）"
    fi

    log "✓ 快照创建成功: ${snapshot_name}"
    mkdir -p "$BACKUP_DIR" 2>/dev/null || true
    printf '{"snapshot":"%s","repo":"%s","date":"%s","mode":"snapshot","status":"success"}\n' \
        "$snapshot_name" "$SNAPSHOT_REPO" "$(date +%Y%m%d_%H%M%S)" > "${BACKUP_DIR}/${snapshot_name}.snapshot.json"
}

# --- 通过 ES API 清理过期快照（不能直接 rm NFS 文件，快照是增量的）---
cleanup_snapshots() {
    [[ "$RETENTION_DAYS" == "0" ]] && { log "RETENTION_DAYS=0，跳过快照清理"; return 0; }
    log "清理 ${RETENTION_DAYS} 天前的快照（仅 snap_YYYYMMDD_HHMMSS，走 ES Delete API）..."

    local cutoff old_snaps
    cutoff="$(date -d "-${RETENTION_DAYS} days" +%Y%m%d 2>/dev/null || date -v-${RETENTION_DAYS}d +%Y%m%d 2>/dev/null || true)"
    [[ -n "$cutoff" ]] || { log "⚠ 无法计算清理阈值，跳过快照清理"; return 0; }

    old_snaps="$(es_curl GET "/_snapshot/${SNAPSHOT_REPO}/_all" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for s in d.get('snapshots', []):
    name = s.get('snapshot', '')
    state = s.get('state', '')
    # 只清理本脚本命名风格且已完成的快照
    if name.startswith('snap_') and state == 'SUCCESS':
        # snap_YYYYMMDD_HHMMSS
        try:
            day = name.split('_')[1][:8]
        except Exception:
            continue
        if day < '${cutoff}':
            print(name)
" 2>/dev/null)"

    local n=0
    if [[ -n "$old_snaps" ]]; then
        while IFS= read -r snap; do
            [[ -n "$snap" ]] || continue
            if es_curl DELETE "/_snapshot/${SNAPSHOT_REPO}/${snap}" | grep -q '"acknowledged":true'; then
                log "✓ 删除过期快照: ${snap}"
                n=$((n+1))
                rm -f "${BACKUP_DIR}/${snap}.snapshot.json" 2>/dev/null || true
            else
                log "⚠ 删除快照失败: ${snap}"
            fi
        done <<< "$old_snaps"
    fi
    [[ $n -eq 0 ]] && log "无需清理过期快照" || log "✓ 清理 ${n} 个过期快照"
}

# --- 清理旧备份 ---
cleanup_old() {
    if [[ "$RETENTION_DAYS" == "0" ]]; then
        log "RETENTION_DAYS=0，跳过清理"
        return 0
    fi
    log "清理 ${RETENTION_DAYS} 天前的备份..."
    # 只删严格时间戳格式 20YYMMDD_HHMMSS 的备份目录，避免误删其他目录
    find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d \
        -name '20[0-9][0-9][0-9][0-9][0-9][0-9]_[0-9][0-9][0-9][0-9][0-9][0-9]' \
        -mtime "+${RETENTION_DAYS}" -exec rm -rf {} + 2>/dev/null || true
    log "✓ 清理完成"
}

# --- 列出备份 ---
list_backups() {
    require_command python3
    log "备份目录: $BACKUP_DIR"
    [[ -d "$BACKUP_DIR" ]] || die "备份目录不存在: $BACKUP_DIR"

    local found=0
    shopt -s nullglob
    for dir in "$BACKUP_DIR"/*/; do
        local dirname=""
        dirname="$(basename "$dir")"
        # 只列严格时间戳格式（20YYMMDD_HHMMSS）的备份目录，忽略 restore_errors/test 等无关目录
        [[ "$dirname" =~ ^20[0-9]{6}_[0-9]{6}$ ]] || continue
        local meta="${dir}backup_meta.json"

        if [[ -f "$meta" ]]; then
            python3 - "$meta" "$dirname" <<'PYEOF'
import json, sys
meta, dirname = sys.argv[1], sys.argv[2]
try:
    d = json.load(open(meta))
except Exception:
    print(f"  {dirname:22} (元数据解析失败)")
    sys.exit(0)
cluster = d.get('cluster', '?')
ver = d.get('es_version', '?')
n = d.get('indices_count', 0)
status = d.get('status', '?')
print(f"  {dirname:22} 集群:{cluster:16} 版本:{ver:10} 索引数:{n:4} 状态:{status}")
PYEOF
            if [[ -f "${dir}indices.txt" ]]; then
                echo "    索引: $(tr '\n' ', ' < "${dir}indices.txt" | sed 's/,$//')"
            fi
        else
            printf "  %-22s (无元数据)\n" "$dirname"
        fi

        # 完整性标记
        if [[ -f "${dir}BACKUP_OK" ]]; then
            echo "    完整性: BACKUP_OK"
        elif [[ -f "${dir}BACKUP_FAILED" ]]; then
            echo "    完整性: BACKUP_FAILED（备份失败，勿用于恢复）"
        else
            echo "    完整性: INCOMPLETE（无完成标记）"
        fi
        found=$((found + 1))
    done

    # snapshot 本地标记
    for snap in "$BACKUP_DIR"/*.snapshot.json; do
        python3 - "$snap" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    print(f"  {d.get('snapshot','?'):22} 仓库:{d.get('repo','?'):14} 模式:snapshot 状态:success")
except Exception:
    pass
PYEOF
        found=$((found + 1))
    done
    shopt -u nullglob

    [[ $found -gt 0 ]] || log "未找到任何备份"
}

# --- 恢复：dump 模式 ---
create_index_body() {
    local mapping_file="$1" settings_file="$2"
    python3 - "$mapping_file" "$settings_file" <<'PYEOF'
import json, sys
m = json.load(open(sys.argv[1]))
s = json.load(open(sys.argv[2]))
mi = list(m.values())[0]
si = list(s.values())[0]
idx = si.get('settings', {}).get('index', {})
for k in ('creation_date', 'uuid', 'version', 'provided_name', 'history'):
    idx.pop(k, None)
# 恢复提速（官方 tune for indexing speed）：导入阶段关闭 refresh、副本置 0，导入后再还原
idx['refresh_interval'] = '-1'
idx['number_of_replicas'] = 0
body = {'settings': {'index': idx}, 'mappings': mi.get('mappings', {})}
print(json.dumps(body))
PYEOF
}

# 导入完成后恢复原始 refresh_interval 与副本数
restore_index_settings() {
    local index="$1" settings_file="$2"
    [[ -f "$settings_file" ]] || return 0
    local esc_index="" body=""
    esc_index="$(url_encode "$index")"
    body="$(python3 - "$settings_file" <<'PYEOF'
import json, sys
d = json.load(open(sys.argv[1]))
si = list(d.values())[0].get('settings', {}).get('index', {})
ri = si.get('refresh_interval', '1s')
nr = si.get('number_of_replicas', '1')
print(json.dumps({'index': {'refresh_interval': ri, 'number_of_replicas': nr}}))
PYEOF
)"
    if es_curl PUT "/${esc_index}/_settings" "$body" 2>/dev/null | grep -q '"acknowledged":true'; then
        es_curl POST "/${esc_index}/_refresh" >/dev/null 2>&1 || true
        log "✓ ${index}: 已还原 refresh_interval / 副本设置"
        return 0
    else
        log "⚠ ${index}: refresh_interval / 副本设置还原失败"
        return 1
    fi
}

# 保存 bulk 失败批次到 restore_errors/<index>/ 供排查（响应 + 原始 ndjson）
save_bulk_error() {
    local index="$1" chunk_file="$2" resp="$3" seq="$4"
    local err_dir="${RESTORE_ERRORS_DIR}/${index}"
    mkdir -p "$err_dir" 2>/dev/null || return 0
    local bn=""
    bn="$(printf '%03d' "$seq")"
    cp "$chunk_file" "${err_dir}/batch_${bn}.ndjson" 2>/dev/null || true
    echo "$resp" > "${err_dir}/batch_${bn}.response.json" 2>/dev/null || true
    log "⚠ ${index}: 失败批次已留档 -> ${err_dir}/batch_${bn}.*"
}

# 判定 bulk 响应：ok=成功；error=JSON 合法但 errors=true；invalid=非 JSON/空/网络失败
bulk_status() {
    echo "$1" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
    print("error" if d.get("errors", False) else "ok")
except Exception:
    print("invalid")
' 2>/dev/null
}

# 解析 bulk 响应：统计成功/失败条目数，并输出失败条目对应 action 行（_id）
# 输出格式: "<成功数> <失败数>"
bulk_item_stats() {
    echo "$1" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print("0 0"); sys.exit(0)
ok = 0; fail = 0
for item in d.get("items", []):
    for op, r in item.items():
        if isinstance(r, dict) and "error" in r:
            fail += 1
        else:
            ok += 1
print(f"{ok} {fail}")
' 2>/dev/null
}

# 异步 reindex 并轮询 _tasks 等待完成（大索引不会因 curl 单请求超时被误判）
reindex_sync() {
    local src="$1" dst="$2"
    local body="" resp="" task_id=""
    body="$(python3 -c 'import json,sys; print(json.dumps({"source":{"index":sys.argv[1]},"dest":{"index":sys.argv[2]}}))' "$src" "$dst")"
    resp="$(es_curl POST "/_reindex?wait_for_completion=false" "$body")"
    if ! echo "$resp" | grep -q '"task"'; then
        log "✗ reindex 提交失败: $resp"; return 1
    fi
    task_id="$(echo "$resp" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("task",""))' 2>/dev/null)"
    [[ -n "$task_id" ]] || { log "✗ 未获取到 reindex task id"; return 1; }

    local task_path="" tries=0 tresp="" completed=""
    task_path="$(url_encode "$task_id")"
    while [[ $((tries * 5)) -lt "$REINDEX_MAX_WAIT" ]]; do
        tresp="$(es_curl GET "/_tasks/${task_path}")"
        completed="$(echo "$tresp" | python3 -c 'import sys,json;d=json.load(sys.stdin);print("true" if d.get("completed",False) else "false")' 2>/dev/null)"
        if [[ "$completed" == "true" ]]; then
            local failures="" timed_out="" canceled=""
            failures="$(echo "$tresp" | python3 -c 'import sys,json;d=json.load(sys.stdin);print(len(d.get("response",{}).get("failures",[])))' 2>/dev/null)"
            timed_out="$(echo "$tresp" | python3 -c 'import sys,json;d=json.load(sys.stdin);print("true" if d.get("response",{}).get("timed_out",False) else "false")' 2>/dev/null)"
            canceled="$(echo "$tresp" | python3 -c 'import sys,json;d=json.load(sys.stdin);print("true" if d.get("task",{}).get("canceled",False) or d.get("canceled",False) else "false")' 2>/dev/null)"
            if [[ "${failures:-0}" != "0" || "$timed_out" == "true" || "$canceled" == "true" ]]; then
                log "✗ reindex 未完整完成（failures=${failures:-0}, timed_out=${timed_out:-false}, canceled=${canceled:-false}）"
                return 1
            fi
            return 0
        fi
        sleep 5
        tries=$((tries + 1))
    done

    log "✗ reindex 超时未完成（task: ${task_id}），尝试取消后台任务"
    es_curl POST "/_tasks/${task_path}/_cancel" >/dev/null 2>&1 || true
    sleep 2
    return 1
}

restore_one_index() {
    local index="$1" restore_dir="$2"
    local esc_index=""
    esc_index="$(url_encode "$index")"
    local data_file="${restore_dir}/${index}_data.ndjson"
    local mapping_file="${restore_dir}/${index}_mapping.json"
    local settings_file="${restore_dir}/${index}_settings.json"
    local created=false
    local backup_idx=""

    [[ -f "$data_file" ]] || { log "✗ ${index}: 数据文件不存在"; return 1; }

    # 判断索引是否存在（HEAD 状态码，404 表示不存在；空/异常视为失败）
    local code=""
    code="$(es_status_code HEAD "/${esc_index}")"
    if [[ -z "$code" ]]; then
        log "✗ ${index}: HEAD 请求失败，无法判断索引状态"; return 1
    fi

    if [[ "$code" == "404" ]]; then
        :   # 不存在，走创建
    elif [[ "$code" == "200" ]]; then
        if [[ "$RESTORE_MODE" == "replace" ]]; then
            # replace 前先 reindex 旧索引到隐藏索引做人工回滚安全网（. 开头会被 get_indices 排除，不参与后续备份）
            backup_idx=".${index}_pre_restore_$(date +%Y%m%d_%H%M%S)"
            log "⚠ ${index}: replace 模式，先把旧索引备份到 ${backup_idx}"
            if ! reindex_sync "$index" "$backup_idx"; then
                log "✗ ${index}: reindex 安全网备份失败，中止 replace"; return 1
            fi
            log "✓ ${index}: 旧索引已备份到 ${backup_idx}（人工回滚安全网，确认无误后手动删除）"
            local del_resp=""
            del_resp="$(es_curl DELETE "/${esc_index}")"
            if ! echo "$del_resp" | grep -q '"acknowledged":true'; then
                log "✗ ${index}: 删除已存在索引失败: $del_resp"; return 1
            fi
        else
            log "⚠ ${index}: 已存在，merge 模式追加导入"
        fi
    else
        log "✗ ${index}: HEAD 返回异常状态码: $code"; return 1
    fi

    # 需要创建索引时（不存在，或 replace 已删除）
    if [[ "$code" != "200" || "$RESTORE_MODE" == "replace" ]]; then
        local create_body=""
        if [[ -f "$mapping_file" && -f "$settings_file" ]]; then
            create_body="$(create_index_body "$mapping_file" "$settings_file")"
        elif [[ -f "$mapping_file" ]]; then
            create_body="$(python3 - "$mapping_file" <<'PYEOF'
import json, sys
m = json.load(open(sys.argv[1]))
mi = list(m.values())[0]
print(json.dumps({'mappings': mi.get('mappings', {})}))
PYEOF
)"
        fi
        if [[ -z "$create_body" ]]; then
            log "✗ ${index}: mapping/settings 解析失败，无法创建索引"; return 1
        fi
        local resp=""
        resp="$(es_curl PUT "/${esc_index}" "$create_body")"
        if echo "$resp" | grep -q '"acknowledged":true'; then
            created=true
            log "✓ ${index}: 索引创建成功"
            [[ -n "$CREATED_INDICES_FILE" ]] && printf '%s\t%s\n' "$index" "$settings_file" >> "$CREATED_INDICES_FILE"
        else
            log "✗ ${index}: 索引创建失败: $resp"; return 1
        fi
    fi

    # bulk 导入（流式分块，逐批按 item 统计成功/失败数；失败批次留档供排查）
    local total_lines="" total_docs=""
    total_lines="$(wc -l < "$data_file" | tr -d ' ')"
    total_docs=$(( total_lines / 2 ))
    local imported=0 bulk_failed=0 st="" ok="" fail="" bulk_err_seq=0

    if [[ "$total_lines" -gt 0 ]]; then
        local tmp_chunk="/tmp/es_restore_chunk_$$"
        : > "$tmp_chunk"
        local current_size=0 chunk_lines=0 line_num=0
        local saved_lc="${LC_ALL-}"

        # LC_ALL=C 下 ${#line} 返回字节数（而非 UTF-8 字符数），保证 bulk 分块字节准确
        export LC_ALL=C

        while IFS= read -r line; do
            line_num=$((line_num + 1))
            printf '%s\n' "$line" >> "$tmp_chunk"
            chunk_lines=$((chunk_lines + 1))
            current_size=$((current_size + ${#line} + 1))
            if [[ $current_size -ge $BULK_SIZE && $((line_num % 2)) -eq 0 ]]; then
                local resp="" chunk_docs=$(( chunk_lines / 2 ))
                if ! resp="$(es_bulk "$tmp_chunk")"; then
                    # es_bulk 非零退出码 = HTTP 4xx/5xx 或网络失败，整批无法确认，计失败并留档
                    bulk_failed=$((bulk_failed + chunk_docs))
                    bulk_err_seq=$((bulk_err_seq + 1))
                    save_bulk_error "$index" "$tmp_chunk" "$resp" "$bulk_err_seq"
                else
                    st="$(bulk_status "$resp")"
                    if [[ "$st" == "ok" ]]; then
                        imported=$((imported + chunk_docs))
                    elif [[ "$st" == "error" ]]; then
                        read -r ok fail <<< "$(bulk_item_stats "$resp")"
                        ok="${ok:-0}"; fail="${fail:-0}"
                        imported=$((imported + ok))
                        bulk_failed=$((bulk_failed + fail))
                        bulk_err_seq=$((bulk_err_seq + 1))
                        save_bulk_error "$index" "$tmp_chunk" "$resp" "$bulk_err_seq"
                        log "⚠ ${index}: 批次部分失败（成功 ${ok} / 失败 ${fail}）"
                    else
                        # 非 JSON 响应（异常），整批计失败
                        bulk_failed=$((bulk_failed + chunk_docs))
                        bulk_err_seq=$((bulk_err_seq + 1))
                        save_bulk_error "$index" "$tmp_chunk" "$resp" "$bulk_err_seq"
                    fi
                fi
                : > "$tmp_chunk"
                chunk_lines=0
                current_size=0
            fi
        done < "$data_file"

        # 恢复 locale
        if [[ -n "$saved_lc" ]]; then export LC_ALL="$saved_lc"; else unset LC_ALL; fi

        # 最后一批（必须检查响应和退出码）
        if [[ $chunk_lines -gt 0 ]]; then
            local resp="" chunk_docs=$(( chunk_lines / 2 ))
            if ! resp="$(es_bulk "$tmp_chunk")"; then
                bulk_failed=$((bulk_failed + chunk_docs))
                bulk_err_seq=$((bulk_err_seq + 1))
                save_bulk_error "$index" "$tmp_chunk" "$resp" "$bulk_err_seq"
            else
                st="$(bulk_status "$resp")"
                if [[ "$st" == "ok" ]]; then
                    imported=$((imported + chunk_docs))
                elif [[ "$st" == "error" ]]; then
                    read -r ok fail <<< "$(bulk_item_stats "$resp")"
                    ok="${ok:-0}"; fail="${fail:-0}"
                    imported=$((imported + ok))
                    bulk_failed=$((bulk_failed + fail))
                    bulk_err_seq=$((bulk_err_seq + 1))
                    save_bulk_error "$index" "$tmp_chunk" "$resp" "$bulk_err_seq"
                    log "⚠ ${index}: 最后一批部分失败（成功 ${ok} / 失败 ${fail}）"
                else
                    bulk_failed=$((bulk_failed + chunk_docs))
                    bulk_err_seq=$((bulk_err_seq + 1))
                    save_bulk_error "$index" "$tmp_chunk" "$resp" "$bulk_err_seq"
                fi
            fi
        fi
        rm -f "$tmp_chunk"
    fi

    # 新建的索引（无论导入成功与否）先还原 refresh/副本，避免停在 -1/0 状态
    local settings_ok=true
    if [[ "$created" == "true" ]]; then
        if ! restore_index_settings "$index" "$settings_file"; then
            settings_ok=false
        fi
    fi

    # 新建/替换的索引，bulk 全部成功后做文档数校验（恢复后 _count 应等于备份文档数）
    local count_ok=true
    if [[ "$created" == "true" && "$bulk_failed" -eq 0 ]]; then
        local actual_count=""
        actual_count="$(es_curl GET "/${esc_index}/_count" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("count",""))' 2>/dev/null)"
        if [[ -n "$actual_count" && "$actual_count" != "$total_docs" ]]; then
            count_ok=false
            log "⚠ ${index}: 文档数校验不一致（备份 ${total_docs} / 实际 ${actual_count:-?}）"
        fi
    fi

    if [[ "$bulk_failed" -gt 0 || "$settings_ok" != "true" || "$count_ok" != "true" ]]; then
        [[ "$bulk_failed" -gt 0 ]] && log "✗ ${index}: ${bulk_failed} 个文档 bulk 导入失败"
        [[ "$settings_ok" != "true" ]] && log "✗ ${index}: refresh/副本设置还原失败"
        [[ "$count_ok" != "true" ]] && log "✗ ${index}: 文档数校验失败"
        if [[ "$RESTORE_MODE" == "replace" && -n "$backup_idx" ]]; then
            log "⚠ ${index}: replace 未完整恢复，旧数据安全副本保留在 ${backup_idx}，请人工回滚"
        fi
        return 1
    fi

    log "✓ ${index}: 导入 ${imported}/${total_docs} 文档"
    return 0
}

# 幂等恢复：元数据对象已存在或查询失败都返回 0（跳过，不覆盖）；只有确定 404 才返回 1（可 PUT）
# 第三个参数 method 可指定 HEAD 或 GET（ILM policy 部分版本 HEAD 支持不一致，用 GET 更稳）
meta_exists() {
    local name="$1" base="$2" method="${3:-HEAD}" e="" code=""
    e="$(url_encode "$name")"
    code="$(es_status_code "$method" "${base}/${e}")"
    case "$code" in
        200) return 0 ;;   # 已存在，跳过
        404) return 1 ;;   # 确定不存在，可创建
        *)   log "⚠ 无法确认 ${name} 是否存在（HTTP ${code:-空}），保守跳过不覆盖"; return 0 ;;
    esac
}

# --- 恢复集群级元数据（依赖顺序：pipeline -> ILM -> component template -> index template -> alias）---
# 返回失败项数
restore_metadata() {
    local restore_dir="$1"
    local f="" n=0 fail=0

    # 1) ingest pipeline
    f="${restore_dir}/pipelines.json"
    if [[ -s "$f" ]]; then
        n=0
        while IFS=$'\t' read -r name body; do
            [[ -n "$name" && "$name" != .* ]] || continue
            meta_exists "$name" "/_ingest/pipeline" && { log "跳过 pipeline（已存在）: $name"; continue; }
            if es_curl PUT "/_ingest/pipeline/${name}" "$body" 2>/dev/null | grep -q '"acknowledged":true'; then
                n=$((n+1))
            else
                log "⚠ 恢复 pipeline 失败: $name"; fail=$((fail+1))
            fi
        done < <(python3 - "$f" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    if not isinstance(d, dict) or 'error' in d:
        d = {}
except Exception:
    d = {}
for name, body in d.items():
    print(name + "\t" + json.dumps(body))
PYEOF
)
        [[ $n -gt 0 ]] && log "✓ 恢复 ${n} 个 ingest pipeline"
    fi

    # 2) ILM policy（先于模板，模板可能引用 policy）
    f="${restore_dir}/ilm_policies.json"
    if [[ -s "$f" ]]; then
        n=0
        while IFS=$'\t' read -r name body; do
            [[ -n "$name" && "$name" != .* ]] || continue
            meta_exists "$name" "/_ilm/policy" "GET" && { log "跳过 ILM policy（已存在）: $name"; continue; }
            if es_curl PUT "/_ilm/policy/${name}" "$body" 2>/dev/null | grep -q '"acknowledged":true'; then
                n=$((n+1))
            else
                log "⚠ 恢复 ILM policy 失败: $name"; fail=$((fail+1))
            fi
        done < <(python3 - "$f" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    if not isinstance(d, dict) or 'error' in d:
        d = {}
except Exception:
    d = {}
for name, val in d.items():
    print(name + "\t" + json.dumps({'policy': val.get('policy', {})}))
PYEOF
)
        [[ $n -gt 0 ]] && log "✓ 恢复 ${n} 个 ILM policy"
    fi

    # 3) component template
    f="${restore_dir}/component_templates.json"
    if [[ -s "$f" ]]; then
        n=0
        while IFS=$'\t' read -r name body; do
            [[ -n "$name" && "$name" != .* ]] || continue
            meta_exists "$name" "/_component_template" && { log "跳过 component template（已存在）: $name"; continue; }
            if es_curl PUT "/_component_template/${name}" "$body" 2>/dev/null | grep -q '"acknowledged":true'; then
                n=$((n+1))
            else
                log "⚠ 恢复 component template 失败: $name"; fail=$((fail+1))
            fi
        done < <(python3 - "$f" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1])).get('component_templates', [])
except Exception:
    d = []
for t in d:
    print(t.get('name', '') + "\t" + json.dumps(t.get('component_template', {})))
PYEOF
)
        [[ $n -gt 0 ]] && log "✓ 恢复 ${n} 个 component template"
    fi

    # 4) index template
    f="${restore_dir}/index_templates.json"
    if [[ -s "$f" ]]; then
        n=0
        while IFS=$'\t' read -r name body; do
            [[ -n "$name" && "$name" != .* ]] || continue
            meta_exists "$name" "/_index_template" && { log "跳过 index template（已存在）: $name"; continue; }
            if es_curl PUT "/_index_template/${name}" "$body" 2>/dev/null | grep -q '"acknowledged":true'; then
                n=$((n+1))
            else
                log "⚠ 恢复 index template 失败: $name"; fail=$((fail+1))
            fi
        done < <(python3 - "$f" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1])).get('index_templates', [])
except Exception:
    d = []
for t in d:
    print(t.get('name', '') + "\t" + json.dumps(t.get('index_template', {})))
PYEOF
)
        [[ $n -gt 0 ]] && log "✓ 恢复 ${n} 个 index template"
    fi

    # 5) alias（需在索引恢复后执行；目标索引不存在则跳过，不判失败）
    f="${restore_dir}/aliases.json"
    if [[ -s "$f" ]]; then
        n=0
        while IFS=$'\t' read -r idx al body; do
            [[ -n "$idx" && -n "$al" ]] || continue
            [[ "$idx" == .* || "$al" == .* ]] && continue
            local eidx="" eal="" idx_code=""
            eidx="$(url_encode "$idx")"; eal="$(url_encode "$al")"
            idx_code="$(es_status_code HEAD "/${eidx}")"
            if [[ "$idx_code" != "200" ]]; then
                log "⚠ 跳过 alias ${idx}/${al}：目标索引不存在"
                continue
            fi
            if es_curl PUT "/${eidx}/_alias/${eal}" "$body" 2>/dev/null | grep -q '"acknowledged":true'; then
                n=$((n+1))
            else
                log "⚠ 恢复 alias 失败: ${idx}/${al}"; fail=$((fail+1))
            fi
        done < <(python3 - "$f" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    if not isinstance(d, dict) or 'error' in d:
        d = {}
except Exception:
    d = {}
for idx, obj in d.items():
    for al, defn in obj.get('aliases', {}).items():
        print(idx + "\t" + al + "\t" + json.dumps(defn))
PYEOF
)
        [[ $n -gt 0 ]] && log "✓ 恢复 ${n} 个 alias"
    fi

    return "$fail"
}

# 恢复前校验 ES 主版本（跨 major 默认禁止，需 --allow-version-mismatch 显式放行）
check_version_compat() {
    [[ "$ALLOW_VERSION_MISMATCH" == "true" ]] && return 0
    local restore_dir="$1" meta_file="${1}/backup_meta.json"
    [[ -f "$meta_file" ]] || return 0
    local backup_ver="" cur_ver="" bmaj="" cmaj=""
    backup_ver="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("es_version",""))' "$meta_file" 2>/dev/null)"
    cur_ver="$(es_curl GET "/" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("version",{}).get("number",""))' 2>/dev/null)"
    if [[ -z "$backup_ver" || -z "$cur_ver" ]]; then
        die "无法获取 ES 版本（备份 ${backup_ver:-未知} / 目标 ${cur_ver:-未知}），无法校验兼容性，中止恢复"
    fi
    bmaj="${backup_ver%%.*}"; cmaj="${cur_ver%%.*}"
    if [[ "$bmaj" != "$cmaj" ]]; then
        die "备份 ES 主版本 ${bmaj} 与目标 ES 主版本 ${cmaj} 不一致，默认禁止恢复（用 --allow-version-mismatch 显式允许）"
    fi
}

# 中断兜底：恢复被 Ctrl-C/kill 打断时，还原已建索引的 refresh/副本设置，并清理临时 chunk
restore_cleanup_on_exit() {
    local f="$CREATED_INDICES_FILE"
    if [[ -n "$f" && -f "$f" ]]; then
        log "中断兜底：还原已建索引的 refresh/副本设置..."
        local idx="" sf=""
        while IFS=$'\t' read -r idx sf; do
            [[ -n "$idx" ]] || continue
            restore_index_settings "$idx" "$sf" >/dev/null 2>&1 || true
        done < "$f"
        rm -f "$f"
    fi
    rm -f "/tmp/es_restore_chunk_$$" 2>/dev/null || true
}

restore_dump() {
    local restore_dir="$RESTORE_DIR"
    [[ -n "$restore_dir" ]] || die "请指定 --restore-dir <备份目录>"
    [[ -d "$restore_dir" ]] || die "备份目录不存在: $restore_dir"
    [[ "$RESTORE_MODE" == "merge" || "$RESTORE_MODE" == "replace" ]] || die "未知恢复模式: $RESTORE_MODE（支持 merge, replace）"

    # 恢复前校验备份完整性
    verify_sha256 "$restore_dir" || die "备份完整性校验失败，中止恢复"

    # 恢复前校验 ES 主版本兼容性
    check_version_compat "$restore_dir"

    # bulk 失败批次留档目录（按时间戳保留，不覆盖历史失败证据）
    RESTORE_ERRORS_DIR="${restore_dir}/restore_errors/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$RESTORE_ERRORS_DIR" 2>/dev/null || true

    local indices_to_restore=""
    if [[ "$INDICES" != "_all" ]]; then
        indices_to_restore="$(echo "$INDICES" | tr ',' '\n')"
    elif [[ -f "${restore_dir}/indices.txt" ]]; then
        indices_to_restore="$(cat "${restore_dir}/indices.txt")"
    else
        indices_to_restore="$(ls "${restore_dir}"/*_data.ndjson 2>/dev/null | sed 's|.*/||;s|_data\.ndjson||')"
    fi
    [[ -n "$indices_to_restore" ]] || die "未找到可恢复的索引"

    log "待恢复索引: $(echo "$indices_to_restore" | wc -l | tr -d ' ') 个（模式: ${RESTORE_MODE}）"

    # 交互确认
    if [[ "$ASSUME_YES" != "true" ]]; then
        if [[ "$RESTORE_MODE" == "replace" ]]; then
            echo "警告: replace 模式会先删除已存在的同名索引，再导入备份。"
        else
            echo "警告: 即将把备份恢复到 ES 集群，已存在的索引将被追加/覆盖同名文档。"
        fi
        echo "备份目录: $restore_dir"
        if [[ ! -t 0 ]]; then
            die "非交互环境恢复必须显式指定 --yes"
        fi
        local answer=""
        read -r -p "确定继续恢复吗? (y/N): " answer
        [[ "$answer" =~ ^[Yy]$ ]] || { log "恢复操作已取消"; exit 0; }
    fi

    # 中断兜底
    CREATED_INDICES_FILE="/tmp/es_restore_created_$$"
    : > "$CREATED_INDICES_FILE"
    trap restore_cleanup_on_exit EXIT

    local total=0 failed=0
    while IFS= read -r index; do
        [[ -n "$index" ]] || continue
        total=$((total + 1))
        if ! restore_one_index "$index" "$restore_dir"; then
            failed=$((failed + 1))
        fi
    done <<< "$indices_to_restore"

    if [[ $failed -gt 0 ]]; then
        die "恢复完成，但有 ${failed} 个索引失败（共 ${total} 个）"
    fi

    # 恢复集群级元数据（alias/template/pipeline/ILM）
    local meta_failed=0
    restore_metadata "$restore_dir"
    meta_failed=$?

    # 正常完成，清理兜底
    rm -f "$CREATED_INDICES_FILE"
    CREATED_INDICES_FILE=""
    rm -f "/tmp/es_restore_chunk_$$" 2>/dev/null || true
    trap - EXIT

    if [[ $meta_failed -gt 0 ]]; then
        die "索引恢复成功，但 ${meta_failed} 项元数据恢复失败"
    fi

    log "✓ 恢复完成，共 ${total} 个索引"
}

# --- 恢复：snapshot 模式 ---
restore_snapshot() {
    if [[ -z "$SNAPSHOT_NAME" ]]; then
        log "查看可用快照..."
        es_curl GET "/_snapshot/${SNAPSHOT_REPO}/_all" | python3 -c "
import sys, json
d = json.load(sys.stdin)
for s in d.get('snapshots', []):
    print(f\"  {s['snapshot']}  状态:{s['state']}  索引:{','.join(s.get('indices',[]))}\")
" 2>/dev/null || log "无法获取快照列表"
        die "请用 --snapshot-name 指定要恢复的快照"
    fi

    # 交互确认（快照恢复是覆盖性操作）
    if [[ "$ASSUME_YES" != "true" ]]; then
        echo "警告: 快照恢复会覆盖同名索引，且不可回退。"
        echo "快照: ${SNAPSHOT_REPO}/${SNAPSHOT_NAME}"
        if [[ ! -t 0 ]]; then
            die "非交互环境恢复必须显式指定 --yes"
        fi
        local answer=""
        read -r -p "确定继续恢复吗? (y/N): " answer
        [[ "$answer" =~ ^[Yy]$ ]] || { log "恢复操作已取消"; exit 0; }
    fi

    local indices_param=""
    [[ "$INDICES" != "_all" ]] && indices_param="\"indices\":$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$INDICES"),"

    log "从快照恢复: ${SNAPSHOT_REPO}/${SNAPSHOT_NAME}"
    local resp=""
    resp="$(es_curl POST "/_snapshot/${SNAPSHOT_REPO}/${SNAPSHOT_NAME}/_restore" \
        "{${indices_param}\"ignore_unavailable\":true,\"include_global_state\":false}")"
    if ! echo "$resp" | grep -q '"accepted":true'; then
        die "快照恢复失败: $resp"
    fi

    # 等待恢复真正完成（accepted 只表示已提交，ES 在后台异步恢复）
    log "✓ 快照恢复已提交，等待恢复完成..."
    local tries=0 active="" health_status=""
    while [[ $((tries * 5)) -lt "$SNAPSHOT_MAX_WAIT" ]]; do
        if ! active="$(es_curl GET "/_cat/recovery?active_only=true&format=json")"; then
            log "⚠ 查询恢复进度失败，稍后重试"
            sleep 5
            tries=$((tries + 1))
            continue
        fi
        # 只有明确返回空数组 [] 才代表无活跃 recovery（恢复完成）；空响应是请求失败，不能当完成
        if [[ "$active" == "[]" ]]; then
            break
        fi
        sleep 5
        tries=$((tries + 1))
    done

    # 确认真的完成（防止超时或一直失败却误报成功）
    if [[ "$active" != "[]" ]]; then
        die "快照恢复超时未完成（已等 ${SNAPSHOT_MAX_WAIT}s），请检查 _cat/recovery"
    fi

    # 恢复完成后检查集群健康
    health_status="$(es_curl GET "/_cluster/health" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("status",""))' 2>/dev/null)"
    if [[ "$health_status" == "red" ]]; then
        die "快照恢复后集群状态为 RED，请检查分片"
    fi
    log "✓ 快照恢复完成（集群状态: ${health_status:-?}）"
}

# --- 状态检查 ---
status_function() {
    pre_check

    log "Namespace: $NAMESPACE"
    log "集群名: $CLUSTER_NAME"
    log "连接方式: $K8S_MODE"
    if [[ "$K8S_MODE" == "exec" ]]; then
        log "健康 Pod: $POD_NAME"
    else
        log "地址: ${ES_SCHEME}://${ES_HOST}:${ES_PORT}"
    fi

    log "集群健康:"
    es_curl GET "/_cluster/health" | python3 -c "
import sys, json
d = json.load(sys.stdin)
for k in ('status', 'number_of_nodes', 'active_shards', 'relocating_shards', 'unassigned_shards'):
    print(f'  {k} = {d.get(k)}')
" 2>/dev/null

    log "业务索引:"
    es_curl GET "/_cat/indices?h=index,docs.count,store.size&format=json" | python3 -c "
import sys, json
for i in json.load(sys.stdin):
    if not i['index'].startswith('.'):
        print(f\"  {i['index']}  docs={i.get('docs.count','?')}  size={i.get('store.size','?')}\")
" 2>/dev/null

    if [[ -d "$BACKUP_DIR" ]]; then
        local sz="" n=""
        sz="$(du -sh "$BACKUP_DIR" 2>/dev/null | awk '{print $1}')"
        n="$(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
        log "备份目录: $BACKUP_DIR（总大小 ${sz:-0}，备份点 ${n:-0} 个）"
    else
        log "备份目录尚不存在: $BACKUP_DIR"
    fi
}

# 并发锁：防止同秒跑两个备份/恢复互相覆盖；锁文件放备份目录下
acquire_lock() {
    command -v flock >/dev/null 2>&1 || return 0
    local lock_file="${BACKUP_DIR}/.es-backup.lock"
    mkdir -p "$BACKUP_DIR" 2>/dev/null || true
    exec 9>"$lock_file"
    flock -n 9 || die "已有另一个备份/恢复任务在运行（锁: $lock_file）"
}

# --- 主流程 ---
main() {
    local command=""
    case "${1:-}" in
        backup|restore|list|status) command="$1"; shift ;;
        help|-h|--help)            show_usage; exit 0 ;;
        *)                         show_usage; exit 1 ;;
    esac

    parse_options "$@"

    # 未显式指定连接方式时，给了 -H/--host 则默认走 nodeport，否则 exec
    if [[ "$K8S_MODE_EXPLICIT" != "true" && -n "$ES_HOST" ]]; then
        K8S_MODE="nodeport"
    fi

    case "$command" in
        list)
            list_backups
            ;;
        status)
            log "========== ES Status =========="
            status_function
            log "========== ES Status Done =========="
            ;;
        backup)
            log "========== ES Backup Start =========="
            acquire_lock
            pre_check
            case "$BACKUP_MODE" in
                dump)     backup_dump; cleanup_old ;;
                snapshot) backup_snapshot; cleanup_snapshots ;;
                *)        die "未知备份模式: $BACKUP_MODE（支持 dump, snapshot）" ;;
            esac
            log "========== ES Backup Done =========="
            ;;
        restore)
            log "========== ES Restore Start =========="
            acquire_lock
            pre_check
            case "$BACKUP_MODE" in
                dump)     restore_dump ;;
                snapshot) restore_snapshot ;;
                *)        die "未知恢复模式: $BACKUP_MODE（支持 dump, snapshot）" ;;
            esac
            log "========== ES Restore Done =========="
            ;;
        *)
            die "未知命令: $command"
            ;;
    esac
}

main "$@"
