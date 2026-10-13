# K8s RBAC 与 ServiceAccount 完全指南

## 一、核心概念

### 什么是 RBAC？

**RBAC（Role-Based Access Control）= 基于角色的访问控制**。决定"谁"能对"什么资源"做"什么操作"。

```mermaid
flowchart LR
    subgraph WHO["谁（Subject）"]
        U["User（人）"]
        SA["ServiceAccount（程序）"]
        G["Group（组）"]
    end

    subgraph WHAT["什么权限（Role）"]
        R["Role<br/>（namespace 级别）"]
        CR["ClusterRole<br/>（集群级别）"]
    end

    subgraph BIND["绑定"]
        RB["RoleBinding"]
        CRB["ClusterRoleBinding"]
    end

    WHO -->|"通过"| BIND
    BIND -->|"关联"| WHAT
```

**四个核心对象**：

| 对象 | 作用域 | 说明 |
|:---|:---|:---|
| **Role** | namespace 级别 | 定义对某个 namespace 内资源的权限 |
| **ClusterRole** | 集群级别 | 定义对集群范围资源的权限 |
| **RoleBinding** | namespace 级别 | 将 Role 绑定给 Subject |
| **ClusterRoleBinding** | 集群级别 | 将 ClusterRole 绑定给 Subject |

### 什么是 ServiceAccount（SA）？

**ServiceAccount = Pod 的身份证**。每个 Pod 都有一个 SA，决定了这个 Pod 能调用哪些 K8s API、能拉取哪些私有镜像。

```mermaid
flowchart TD
    subgraph NS["namespace: ai"]
        SA["ServiceAccount: default<br/>├── token（API 认证）<br/>└── imagePullSecrets（镜像拉取）"]
        POD["Pod"]
    end

    POD -->|"spec.serviceAccountName"| SA
    SA -->|"token"| API["K8s API Server<br/>（RBAC 鉴权）"]
    SA -->|"imagePullSecrets"| REG["私有镜像仓库<br/>（SWR/Harbor）"]
```

**SA 包含的内容**：

| 字段 | 作用 | 说明 |
|:---|:---|:---|
| `metadata.name` | SA 名称 | 默认每个 namespace 有一个 `default` SA |
| `secrets` | API Token | Pod 内 `/var/run/secrets/...` 挂载的 token |
| `imagePullSecrets` | 镜像拉取凭据 | 关联的 docker-registry Secret |

### SA 与 RBAC 的关系

```mermaid
flowchart TD
    SA["ServiceAccount<br/>(身份)"] --> RB["RoleBinding<br/>(绑定)"]
    RB --> ROLE["Role/ClusterRole<br/>(权限定义)"]
    ROLE --> RES["K8s 资源<br/>(pods/configmaps/secrets...)"]

    SA --> IPS["imagePullSecrets<br/>(镜像拉取，与 RBAC 无关)"]
    IPS --> REG["私有仓库"]
```

**注意**：`imagePullSecrets` 是 SA 的附加能力，**跟 RBAC 权限无关**。RBAC 控制的是"能不能调 K8s API"，imagePullSecrets 控制的是"能不能拉私有镜像"。

---

## 二、查看命令

```bash
# === ServiceAccount ===

# 查看某 namespace 的所有 SA
kubectl get sa -n ai

# 查看 SA 详情（含 imagePullSecrets、secrets）
kubectl get sa default -n ai -o yaml

# 查看 SA 绑定了哪些 imagePullSecrets
kubectl get sa default -n ai -o jsonpath='{.imagePullSecrets}'

# === RBAC ===

# 查看 namespace 级别的 Role
kubectl get role -n ai

# 查看集群级别的 ClusterRole
kubectl get clusterrole | grep redis

# 查看 RoleBinding
kubectl get rolebinding -n ai

# 查看 ClusterRoleBinding
kubectl get clusterrolebinding | grep redis

# 查看某个 Role 的具体权限
kubectl describe role <role-name> -n ai

# 查看某个 SA 有哪些权限（需要 kubectl auth）
kubectl auth can-i --list --as=system:serviceaccount:ai:default -n ai

# === Secret ===

# 查看 docker-registry 类型的 Secret
kubectl get secret -n ai | grep docker

# 查看 Secret 内容（base64 解码）
kubectl get secret swr-auth -n ai -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d
```

---

## 三、什么时候需要 SA + RBAC

### 场景 1：拉取私有镜像（imagePullSecrets）

**需求**：Pod 要从 SWR 私有仓库拉镜像。

**涉及**：SA 的 `imagePullSecrets` 字段（不涉及 RBAC）。

```mermaid
sequenceDiagram
    participant U as 运维人员
    participant K as K8s
    participant KL as kubelet
    participant SWR as 华为云 SWR

    U->>K: 1. 创建 Secret（docker-registry 类型）
    U->>K: 2. patch SA 绑定 imagePullSecrets
    U->>K: 3. apply Pod/CR
    K->>KL: 4. 调度 Pod，附带 imagePullSecrets
    KL->>SWR: 5. 用 Secret 里的账号密码拉镜像
    SWR-->>KL: 6. 认证通过，返回镜像
```

### 场景 2：集群外 Prometheus 监控集群内 metrics

**需求**：集群外的 Prometheus 要访问 K8s API 获取 Pod/Node metrics。

**涉及**：SA + ClusterRole + ClusterRoleBinding（完整 RBAC）。

```mermaid
sequenceDiagram
    participant PROM as 外部 Prometheus
    participant API as K8s API Server
    participant SA as ServiceAccount
    participant RBAC as RBAC 鉴权

    PROM->>API: 请求 /api/v1/nodes（携带 SA token）
    API->>RBAC: 检查 token 对应的 SA 有没有权限
    RBAC->>RBAC: 查找 ClusterRoleBinding → ClusterRole
    RBAC-->>API: 有 nodes/get 权限 ✅
    API-->>PROM: 返回 nodes 列表
```

---

## 四、实例 1：SWR 私有仓库认证

### 背景

华为云 SWR 是私有仓库，K8s 节点按需拉取镜像时需要认证。

### 完整操作
#### 单个pod
```bash
# 1. 创建 Secret（存储 SWR 登录凭据）
kubectl create secret docker-registry swr-auth -n ai \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username='cn-southwest-2@HST3WBRU8484RY3AGAFX' \
  --docker-password='8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd'

# 2. 查看对应服务使用的SA
kubectl get pod -n local-path-storage local-path-provisioner-5d76778c75-mkclc -o yaml | grep serviceAccountName
# 一般SA账号默认为default，但可以根据获取的结果修改SA: default和namespace: ai

# 3. 绑定到 ServiceAccount
kubectl patch serviceaccount default -n ai \
  -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'
```
#### 多个pod同时
1、分步进行patch  
```
# 1. 创建 Secret（存储 SWR 登录凭据）
kubectl create secret docker-registry swr-auth -n ai \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username='cn-southwest-2@HST3WBRU8484RY3AGAFX' \
  --docker-password='8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd'
# 2. 查看对应服务使用的SA
kubectl get pod -n argocd | grep -v NAME| awk '{print $1}' |while read $p;do kubectl get pod -n argocd $p -o yaml | grep serviceAccount:;done  | sort -u

# 3. 绑定到 ServiceAccount
for sa in argocd-application-controller argocd-applicationset-controller \
          argocd-dex-server argocd-notifications-controller \
          argocd-redis argocd-repo-server argocd-server; do
  kubectl patch serviceaccount "$sa" -n argocd \
    -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'
done
```
2. 推荐一键执行(获取sa并自动patch)
```
# 1. 创建 Secret（存储 SWR 登录凭据）
kubectl create secret docker-registry swr-auth -n ai \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username='cn-southwest-2@HST3WBRU8484RY3AGAFX' \
  --docker-password='8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd'
# 2. 绑定到 ServiceAccount
kubectl get pod -n argocd -o jsonpath='{range .items[*]}{.spec.serviceAccountName}{"\n"}{end}' \
  | sort -u \
  | while read sa; do
      [ -z "$sa" ] && continue
      echo ">>> patching SA: $sa"
      kubectl patch serviceaccount "$sa" -n argocd \
        -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'
    done
```

### 等价的 docker 命令（只对当前节点生效）

```bash
docker login -u cn-southwest-2@HST3WBRU8484RY3AGAFX \
  -p 8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd \
  swr.cn-southwest-2.myhuaweicloud.com
```

### 区别

| | docker login | K8s Secret + SA |
|:---|:---|:---|
| 生效范围 | 当前节点 | 整个集群（kubelet 自动用） |
| 对 Pod 有效？ | ❌（containerd 不读 docker config） | ✅ |
| 新节点需要重新配？ | ✅ 每个节点都要 | ❌ 一次配好全集群用 |
| 持久性 | 重启可能丢 | K8s 持久化存储 |

### 什么时候需要

| 场景 | 需要？ |
|:---|:---|
| 镜像已 `ctr import` 到所有节点 | ❌ |
| 节点按需从 SWR 拉取 | ✅ |
| 新节点加入集群 | ✅ |
| `imagePullPolicy: Always` | ✅ |

### 每个 namespace 都要配

Secret 是 namespace 级别的，不能跨 namespace：

```bash
# 每个新 namespace 重复一次
kubectl create secret docker-registry swr-auth -n <新namespace> \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username='cn-southwest-2@HST3WBRU8484RY3AGAFX' \
  --docker-password='8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd'
kubectl patch serviceaccount default -n <新namespace> \
  -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'
```

---

## 五、实例 2：外部 Prometheus 监控 K8s 集群

### 背景

Prometheus 部署在集群外（传统部署），需要通过 K8s API 发现并抓取集群内 Pod 的 metrics。

### 需要的权限

Prometheus 使用 `kubernetes_sd_config` 做服务发现，需要以下 API 权限：

| 资源 | 操作 | 用途 |
|:---|:---|:---|
| nodes | get, list, watch | 发现节点 |
| pods | get, list, watch | 发现 Pod |
| services | get, list, watch | 发现 Service |
| endpoints | get, list, watch | 发现 Endpoints |
| nodes/metrics | get | 获取 kubelet metrics |

### 完整操作

```yaml
# 1. 创建 ServiceAccount
apiVersion: v1
kind: ServiceAccount
metadata:
  name: prometheus
  namespace: monitoring

---
# 2. 创建 ClusterRole（定义权限）
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prometheus
rules:
- apiGroups: [""]
  resources: ["nodes", "nodes/metrics", "nodes/proxy", "services", "endpoints", "pods"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["networking.k8s.io"]
  resources: ["ingresses"]
  verbs: ["get", "list", "watch"]
- nonResourceURLs: ["/metrics", "/metrics/cadvisor"]
  verbs: ["get"]

---
# 3. 创建 ClusterRoleBinding（绑定 SA 和 ClusterRole）
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: prometheus
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: prometheus
subjects:
- kind: ServiceAccount
  name: prometheus
  namespace: monitoring
```

```bash
kubectl apply -f prometheus-rbac.yaml
```

### 获取 Token（给外部 Prometheus 用）

```bash
# K8s 1.24+ 需要手动创建长期 token
kubectl create token prometheus -n monitoring --duration=8760h > prometheus-token.txt

# 或创建 Secret 绑定 token（长期有效）
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Secret
metadata:
  name: prometheus-token
  namespace: monitoring
  annotations:
    kubernetes.io/service-account.name: prometheus
type: kubernetes.io/service-account-token
EOF

# 获取 token
kubectl get secret prometheus-token -n monitoring -o jsonpath='{.data.token}' | base64 -d
```

### 外部 Prometheus 配置

```yaml
# prometheus.yml
scrape_configs:
  - job_name: 'kubernetes-pods'
    kubernetes_sd_configs:
      - role: pod
        api_server: https://<K8s-API-Server>:6443
        tls_config:
          insecure_skip_verify: true    # 或指定 CA 证书
        bearer_token_file: /path/to/prometheus-token.txt
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
        action: keep
        regex: true
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_port]
        action: replace
        target_label: __address__
        replacement: ${1}:${2}
```

### 流程图

```mermaid
flowchart TD
    subgraph EXTERNAL["集群外"]
        PROM["Prometheus Server"]
    end

    subgraph K8S["K8s 集群"]
        API["API Server :6443"]
        SA["SA: prometheus<br/>+ ClusterRoleBinding<br/>+ ClusterRole"]
        PODS["Redis/Milvus/Dify Pods<br/>:9121/metrics :8080/metrics"]
    end

    PROM -->|"1. bearer_token 认证"| API
    API -->|"2. RBAC 鉴权（ClusterRole 允许）"| SA
    API -->|"3. 返回 Pod 列表"| PROM
    PROM -->|"4. 直接 scrape metrics"| PODS
```

---

## 六、总结对比

| | SWR 镜像拉取 | 外部 Prometheus 监控 |
|:---|:---|:---|
| **目的** | 让 Pod 能拉私有镜像 | 让外部程序能读 K8s API |
| **用到 SA** | ✅ | ✅ |
| **用到 RBAC** | ❌（只用 imagePullSecrets） | ✅（需要 ClusterRole） |
| **Secret 类型** | `docker-registry` | `service-account-token` |
| **作用域** | namespace 级别 | 集群级别 |
| **配置复杂度** | 低（2 条命令） | 中（需要 Role + Binding + Token） |

---

## 七、常见问题

### Q: 为什么 patch SA 后旧 Pod 还是拉不到镜像？

A: patch SA 只影响**新创建的 Pod**。已有 Pod 需要删掉重建：
```bash
kubectl delete pod <pod-name> -n ai
# Deployment/StatefulSet 会自动重建，新 Pod 会带上 imagePullSecrets
```

### Q: 一个 namespace 能有多个 SA 吗？

A: 可以。默认有一个 `default` SA，你可以创建自定义 SA 给特定 Pod 用（比如 Patroni 需要 `pods: [patch]` 权限的 SA）。

### Q: imagePullSecrets 和 RBAC 权限冲突吗？

A: 不冲突。它们是两个独立机制：
- imagePullSecrets → kubelet 拉镜像时用（不经过 API Server RBAC）
- RBAC → Pod 内程序调 K8s API 时用

### Q: SWR 的 AK/SK 会过期吗？

A: **不会**。华为云 SWR 的 AK/SK 是长期有效的（除非你在 IAM 控制台手动删除/禁用）。跟"docker login 的临时 token"不同——那个 24h 过期，但 K8s Secret 里存的是 AK/SK，永不过期。

---

## 八、在 Deployment/StatefulSet 中直接引用 imagePullSecrets

除了 patch SA（全局生效），也可以在单个工作负载中**显式指定** imagePullSecrets：

### Deployment 示例

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
  namespace: ai
spec:
  template:
    spec:
      imagePullSecrets:           # ← 在 Pod spec 里直接引用
        - name: swr-auth
      containers:
        - name: app
          image: swr.cn-southwest-2.myhuaweicloud.com/zqli/my-app:v1.0
```

### StatefulSet 示例

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: redis-replication
  namespace: ai
spec:
  template:
    spec:
      imagePullSecrets:           # ← 同样位置
        - name: swr-auth
      containers:
        - name: redis
          image: swr.cn-southwest-2.myhuaweicloud.com/zqli/redis:7.2.14
```

### 命令方式（给已有 Deployment 加）

```bash
# 给 Deployment 加 imagePullSecrets（会触发 Pod 重建）
kubectl patch deployment my-app -n ai -p \
  '{"spec":{"template":{"spec":{"imagePullSecrets":[{"name":"swr-auth"}]}}}}'

# 给 StatefulSet 加
kubectl patch statefulset redis-replication -n ai -p \
  '{"spec":{"template":{"spec":{"imagePullSecrets":[{"name":"swr-auth"}]}}}}'
```

### 三种方式对比

| 方式 | 做法 | 优点 | 缺点 |
|:---|:---|:---|:---|
| **patch SA** | 一次 patch default SA | 全局生效，不改任何资源 | 对用自定义 SA 的 Pod 无效 |
| **Pod spec 显式写** | 每个 Deployment/STS 加字段 | 精确控制哪些 Pod 用 | 要改每个资源 |
| **containerd 节点级配置** | 改 `/etc/containerd/certs.d/` | 所有 Pod 都能拉，无需 Secret | 每个节点都要改 |

---

## 九、containerd + SWR 认证问题（为什么 K8s 拉不到镜像）

### 现象

```
imagePullSecrets 已配置（SA patch 了 swr-auth）
但 Pod 仍然 ErrImagePull / 401 Unauthorized
而 ctr -n k8s.io image pull --user 'AK:SK' 同一个镜像却能拉到
```

### 根因

**SWR 使用非标准的 OAuth2 认证流程**，与标准 Docker Registry v2 不完全兼容：

```mermaid
flowchart TD
    subgraph STANDARD["标准 Registry v2 认证"]
        A1["kubelet 发送 basic auth"] --> B1["Registry 返回镜像"]
    end

    subgraph SWR["华为云 SWR 认证（多一步）"]
        A2["kubelet 发送 basic auth"] --> B2["SWR OAuth endpoint"]
        B2 -->|"获取 token"| C2["用 token 拉镜像"]
        B2 -->|"401 Unauthorized"| FAIL["失败 ❌"]
    end
```

containerd 1.6.x 通过 CRI 接收 imagePullSecrets 时，传给 SWR OAuth endpoint 的认证格式可能不被接受（anonymous token fetch 失败）。但 `ctr pull --user` 走的是直接的 basic auth 路径，能绕过 OAuth。

### 解决方案

#### 方案 A：提前拉到所有节点（推荐，简单可靠）

```bash
# 在每个节点执行（通过 SSH 或 ansible）
ctr -n k8s.io image pull \
  --user 'cn-southwest-2@HST3WBRU8484RY3AGAFX:8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd' \
  swr.cn-southwest-2.myhuaweicloud.com/zqli/ghcr.io/zalando/spilo-16:3.3-p1
```

拉完后设 `imagePullPolicy: IfNotPresent`，K8s 发现本地已有就不再远程拉取。

#### 方案 B：配置 containerd 节点级认证

在每个节点的 `/etc/containerd/certs.d/swr.cn-southwest-2.myhuaweicloud.com/hosts.toml`：

```toml
[host."https://swr.cn-southwest-2.myhuaweicloud.com"]
  capabilities = ["pull", "resolve"]
  [host."https://swr.cn-southwest-2.myhuaweicloud.com".header]
    Authorization = "Basic <base64(AK:SK)>"
```

生成 base64：
```bash
echo -n 'cn-southwest-2@HST3WBRU8484RY3AGAFX:8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd' | base64
```

改完后重启 containerd：`systemctl restart containerd`

#### 方案 C：用 DaemonSet 自动拉镜像到所有节点

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: image-puller
  namespace: kube-system
spec:
  selector:
    matchLabels:
      app: image-puller
  template:
    metadata:
      labels:
        app: image-puller
    spec:
      initContainers:
        - name: pull
          image: docker.io/library/busybox:1.36
          command: ["sh", "-c", "echo done"]
      containers:
        - name: pause
          image: swr.cn-southwest-2.myhuaweicloud.com/zqli/ghcr.io/zalando/spilo-16:3.3-p1
          command: ["sleep", "infinity"]
      imagePullSecrets:
        - name: swr-auth
```

> 这个 DaemonSet 的唯一目的是让每个节点都拉下指定镜像。部署完确认后可删除。

### 为什么 HAProxy 能拉到但 Spilo 拉不到？

| 镜像 | 路径层级 | SWR 处理 |
|:---|:---|:---|
| `swr.../zqli/haproxy:2.9-alpine` | 2 层（org/image） | ✅ 标准路径 |
| `swr.../zqli/ghcr.io/zalando/spilo-16:3.3-p1` | 4 层（org/registry/owner/image） | ⚠️ 多层路径可能触发 OAuth scope 解析问题 |

SWR 对多层 repository 路径的 OAuth scope 构造可能不同，导致 containerd 的 imagePullSecrets 认证流程失败。但 `ctr --user` 绕过了 OAuth 直接 basic auth，所以能通。
