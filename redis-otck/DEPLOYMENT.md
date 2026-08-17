# Redis Operator 部署与调优

> OT-Container-Kit Redis Operator v0.25.0
> 本文档聚焦**部署步骤、参数调优、运维命令**。架构原理请见 [ARCHITECTURE.md](ARCHITECTURE.md)。

## 文件清单

```mermaid
graph LR
    subgraph FILES["redis-otck/"]
        CRD1["crd-standalone.yaml"]
        CRD2["crd-replication.yaml"]
        CRD3["crd-sentinel.yaml"]
        CRD4["crd-cluster.yaml"]
        OP["operator.yaml"]
        CR1["cr-standalone.yaml"]
        CR2["cr-replication.yaml"]
        CR3["cr-sentinel.yaml"]
        CR4["cr-cluster.yaml"]
    end
```

| 文件 | 说明 |
|:---|:---|
| `crd-*.yaml` | CRD 定义（4 个，按模式拆分） |
| `operator.yaml` | Operator Deployment + RBAC |
| `cr-standalone.yaml` | 单节点模式 |
| `cr-replication.yaml` | 主从复制模式 |
| `cr-sentinel.yaml` | 哨兵模式（推荐生产） |
| `cr-cluster.yaml` | 分片集群模式 |

## 部署

### 前置条件

- K8s >= v1.20
- 不需要 cert-manager
- 镜像准备（见下表）

### 镜像清单

| 组件 | 镜像 | 用途 | 哪些模式需要 |
|:---|:---|:---|:---|
| Operator | `swr.cn-southwest-2.myhuaweicloud.com/zqli/quay.io/opstree/redis-operator:v0.25.0` | Operator 本体 | 全部 |
| Redis（通用） | `swr.cn-southwest-2.myhuaweicloud.com/zqli/redis:7.2.14` | 数据节点 | Standalone、Replication、Sentinel(数据层) |
| Redis（Cluster 专用） | `swr.cn-southwest-2.myhuaweicloud.com/zqli/quay.io/opstree/redis:v7.2.13` | Cluster 数据节点 | **仅 Cluster** |
| Redis Sentinel | `swr.cn-southwest-2.myhuaweicloud.com/zqli/redis-sentinel:v7.2.13` | 哨兵节点（**专用**） | **仅 Sentinel** |
| Redis Exporter | `swr.cn-southwest-2.myhuaweicloud.com/zqli/redis-exporter:v1.44.0` | Prometheus 指标（可选） | 全部（可选） |

> ⚠️ **Sentinel 模式必须用专用镜像** `redis-sentinel`。通用 `redis` 镜像的 entrypoint 不认 `SERVER_MODE=sentinel` 环境变量，无法启动 redis-sentinel 进程。
> ⚠️ **Cluster 模式必须用 opstree 定制 redis 镜像**。通用 `redis` 镜像的 entrypoint 不认 `SERVER_MODE=cluster`，无法启用 `cluster-enabled yes`。

### 安装步骤

```bash
# 0. 配置 SWR 私有仓库认证（必须在部署前完成）
#    如果镜像已 ctr import 到所有节点则可跳过此步
kubectl create namespace redis-operator
kubectl create namespace ai 2>/dev/null

kubectl create secret docker-registry swr-auth -n ai \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username='cn-southwest-2@HST3WBRU8484RY3AGAFX' \
  --docker-password='8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd'

kubectl create secret docker-registry swr-auth -n redis-operator \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username='cn-southwest-2@HST3WBRU8484RY3AGAFX' \
  --docker-password='8eb15bd0873dc162d8be3057ba45653764d344d3926484c1bbf1e1836b2a01cd'

kubectl patch serviceaccount default -n ai \
  -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'

kubectl patch serviceaccount redis-operator -n redis-operator \
  -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'

# 1. 安装 CRD（建议全部装上）
kubectl apply -f crd-standalone.yaml
kubectl apply -f crd-replication.yaml
kubectl apply -f crd-sentinel.yaml
kubectl apply -f crd-cluster.yaml --server-side    # 超 256KB 必须用 --server-side

# 2. 部署 Operator
kubectl apply -f operator.yaml

# 3. 创建密码 Secret
kubectl create secret generic redis-password -n ai --from-literal=password='5pX!8b.N7f3j'

# 4. 部署 Redis（选择一种模式）
kubectl apply -f cr-sentinel.yaml -n ai    # 生产推荐

# 5. 验证
kubectl get pod -n ai | grep redis
kubectl get redisreplication -n ai
kubectl get redissentinel -n ai
```

> ⚠️ **SWR 认证说明**：
> - 镜像已本地 load（`ctr -n k8s.io image import`）到所有节点时，不需要 SWR 认证
> - 只有节点**按需从 SWR 拉取**时才需要（新节点加入、镜像清理后重拉、imagePullPolicy=Always）
> - SWR 的 AK/SK 是长期有效的，不是临时 token。AK/SK 轮换时需重建 Secret

### CRD 依赖关系

```mermaid
graph TD
    A["cr-standalone.yaml"] -->|"需要"| C1["crd-standalone.yaml"]
    B["cr-replication.yaml"] -->|"需要"| C2["crd-replication.yaml"]
    D["cr-sentinel.yaml"] -->|"需要"| C2
    D -->|"需要"| C3["crd-sentinel.yaml"]
    E["cr-cluster.yaml"] -->|"需要<br/>(--server-side)"| C4["crd-cluster.yaml"]
```

> ⚠️ 四种模式互斥，只部署一种。切换模式需先删旧 CR 和 PVC。

### 常见部署报错

| 报错 | 原因 | 解决 |
|:---|:---|:---|
| `no matches for kind "Redis"` | CRD 没装 | `kubectl apply -f crd-standalone.yaml` |
| `the server could not find the requested resource` | 缺少依赖 CRD | Sentinel 需要 replication + sentinel 两个 CRD |
| `metadata.annotations: Too long` | CRD 超 256KB | 用 `--server-side` |
| `spec.redisExporter.image: Required value` | CR 里 exporter 缺 image | 即使 `enabled: false` 也必须填 image 字段 |
| Sentinel Pod 起成 redis-server | 用了通用 redis 镜像 | 改用 `redis-sentinel:v7.2.13` 专用镜像 |

---

## 密码配置

推荐使用 `redisSecret`（引用 K8s Secret）：

```yaml
spec:
  kubernetesConfig:
    redisSecret:
      name: redis-password    # Secret 名称
      key: password           # Secret 中的 key
```

```bash
# 创建 Secret
kubectl create secret generic redis-password -n ai --from-literal=password='5pX!8b.N7f3j'
```

> ⚠️ **不推荐** `additionalRedisConfig` 方式设置密码（v0.25.0 有 ConfigMap 名称 bug）。

---

## 参数调优

### Operator 自身参数

| 参数 | 默认 | 说明 |
|:---|:---|:---|
| `--max-concurrent-reconciles` | 1 | 并发 reconcile 数（多集群时调大） |
| `--zap-log-level` | info | 日志级别（debug/info/error） |
| `--leader-elect` | true | 多副本时选举 |

### Redis 自身参数（通过 additionalRedisConfig 或 DCS）

#### 阶梯规模推荐

| 参数 | 小规模<br/>(<1GB 数据/<50连接) | 中规模<br/>(1-10GB/50-200连接) | 大规模<br/>(>10GB/>200连接) |
|:---|:---|:---|:---|
| `maxmemory` | 256mb-512mb | 1gb-2gb | 4gb-8gb |
| `maxmemory-policy` | allkeys-lru | allkeys-lru | volatile-lfu |
| `hz` | 10（默认） | 10 | 50（更快过期清理） |
| `tcp-keepalive` | 300（默认） | 300 | 60（快速检测死连接） |
| `timeout` | 0（不超时） | 300 | 300 |
| `databases` | 16（默认） | 16 | 按需 |

#### 持久化参数

| 参数 | 推荐 | 说明 |
|:---|:---|:---|
| `appendonly` | yes（AOF） | 数据安全优先 |
| `appendfsync` | everysec | 每秒刷盘（性能与安全均衡） |
| `save ""` | 禁用 RDB | 如果用 AOF 就关 RDB 避免双写 |
| `auto-aof-rewrite-percentage` | 100 | AOF 文件增长一倍后重写 |
| `auto-aof-rewrite-min-size` | 64mb | AOF 最小重写阈值 |

#### Sentinel 参数

| 参数 | 值 | 说明 |
|:---|:---|:---|
| `quorum` | 2 | 多少个 Sentinel 同意才触发 failover（建议 N/2+1） |
| `down-after-milliseconds` | 5000 | master 无响应多久判定下线（影响 failover 速度） |
| `failover-timeout` | 30000 | failover 超时时间 |
| `parallel-syncs` | 1 | failover 后同时同步的 replica 数（1=逐个同步，不影响读） |

**调优建议**：

| 场景 | down-after-milliseconds | failover-timeout | 效果 |
|:---|:---|:---|:---|
| 快速 failover | 3000 | 15000 | ~3s 检测 + ~1s 切换 |
| **当前（均衡）** | 5000 | 30000 | ~5s 检测，抗网络抖动 |
| 稳定优先 | 10000 | 60000 | ~10s 检测，几乎不误判 |

#### Cluster 参数

| 参数 | 值 | 说明 |
|:---|:---|:---|
| `cluster-node-timeout` | 15000 | 节点超时（ms），影响 failover 速度 |
| `cluster-require-full-coverage` | yes → **no** | 建议改 no：部分 slot 不可用时其他 slot 仍可服务 |
| `cluster-migration-barrier` | 1 | 迁移时最少保留的 replica 数 |

### 资源配置参考

| 规模 | CPU requests/limits | Memory requests/limits | PVC |
|:---|:---|:---|:---|
| 小（开发测试） | 100m / 500m | 128Mi / 512Mi | 1-5Gi |
| 中（生产标准） | 200m / 1000m | 256Mi / 1Gi | 5-20Gi |
| 大（高负载） | 500m / 2000m | 1Gi / 4Gi | 20-100Gi |

---

## 应用连接

| 模式 | 连接地址 | 端口 | 客户端模式 |
|:---|:---|:---|:---|
| Standalone | `redis:6379` | 6379 | 普通 |
| Replication | `redis-replication:6379` | 6379 | 普通（连 master） |
| Sentinel | `redis-replication:6379` | 6379 + 26379 | Sentinel 模式（推荐） |
| Cluster | `redis-cluster-leader:6379` | 6379 | Cluster 模式（必须） |

### Sentinel 模式客户端配置示例

```python
# Python (redis-py)
from redis.sentinel import Sentinel
sentinel = Sentinel([
    ('redis-sentinel-sentinel-0.redis-sentinel-sentinel-headless', 26379),
    ('redis-sentinel-sentinel-1.redis-sentinel-sentinel-headless', 26379),
    ('redis-sentinel-sentinel-2.redis-sentinel-sentinel-headless', 26379),
], password='5pX!8b.N7f3j')
master = sentinel.master_for('mymaster', password='5pX!8b.N7f3j')
```

```java
// Java (Jedis)
Set<String> sentinels = new HashSet<>();
sentinels.add("redis-sentinel-sentinel-0.redis-sentinel-sentinel-headless:26379");
sentinels.add("redis-sentinel-sentinel-1.redis-sentinel-sentinel-headless:26379");
sentinels.add("redis-sentinel-sentinel-2.redis-sentinel-sentinel-headless:26379");
JedisSentinelPool pool = new JedisSentinelPool("mymaster", sentinels, "5pX!8b.N7f3j");
```

```yaml
# Spring Boot application.yml
spring:
  redis:
    sentinel:
      master: mymaster
      nodes: redis-sentinel-sentinel-0.redis-sentinel-sentinel-headless:26379,redis-sentinel-sentinel-1.redis-sentinel-sentinel-headless:26379,redis-sentinel-sentinel-2.redis-sentinel-sentinel-headless:26379
    password: 5pX!8b.N7f3j
```

---

## 常见运维命令

### 状态检查

```bash
# 查看 CR 状态
kubectl get redis,redisreplication,redissentinel,rediscluster -n ai

# 查看 Pod 状态
kubectl get pod -n ai | grep redis

# 查看 operator 日志
kubectl logs -n redis-operator deploy/redis-operator --tail=30

# 查看 redis 日志
kubectl logs -n ai redis-replication-0 --tail=30
```

### 主从状态

```bash
# 查看 replication 信息
kubectl exec -n ai redis-replication-0 -- redis-cli -a '5pX!8b.N7f3j' INFO replication

# 查看 sentinel 监控的 master
kubectl exec -n ai redis-sentinel-sentinel-0 -- redis-cli -p 26379 -a '5pX!8b.N7f3j' SENTINEL masters

# 查看 sentinel 监控的 replicas
kubectl exec -n ai redis-sentinel-sentinel-0 -- redis-cli -p 26379 -a '5pX!8b.N7f3j' SENTINEL replicas mymaster
```

### 手动 Failover

```bash
# Sentinel 模式：强制切换 master
kubectl exec -n ai redis-sentinel-sentinel-0 -- redis-cli -p 26379 -a '5pX!8b.N7f3j' SENTINEL failover mymaster

# Cluster 模式：手动 failover 某个 shard
kubectl exec -n ai redis-cluster-follower-0 -- redis-cli -a '5pX!8b.N7f3j' CLUSTER FAILOVER
```

### 数据操作

```bash
# 连接 master 写数据
kubectl exec -n ai redis-replication-0 -- redis-cli -a '5pX!8b.N7f3j' SET test "hello"

# 从 replica 读数据
kubectl exec -n ai redis-replication-1 -- redis-cli -a '5pX!8b.N7f3j' GET test

# 查看内存使用
kubectl exec -n ai redis-replication-0 -- redis-cli -a '5pX!8b.N7f3j' INFO memory | grep used_memory_human

# 查看慢查询
kubectl exec -n ai redis-replication-0 -- redis-cli -a '5pX!8b.N7f3j' SLOWLOG GET 10
```

### 扩缩容

```bash
# Replication/Sentinel 加副本：改 CR 的 clusterSize
kubectl patch redisreplication redis-replication -n ai --type merge -p '{"spec":{"clusterSize":5}}'

# Cluster 加节点：改 CR 的 clusterSize（operator 自动 rebalance slots）
kubectl patch rediscluster redis-cluster -n ai --type merge -p '{"spec":{"clusterSize":5}}'
```

### 卸载

```bash
# 删除 CR（会自动删除 Pod/Service/ConfigMap）
kubectl delete redisreplication redis-replication -n ai
kubectl delete redissentinel redis-sentinel -n ai

# PVC 需手动清理
kubectl delete pvc -n ai -l app=redis-replication
kubectl delete pvc -n ai -l app=redis-sentinel

# 删除密码 Secret
kubectl delete secret redis-password -n ai

# 删除 Operator
kubectl delete -f operator.yaml

# 删除 CRD（可选，如果不再需要）
kubectl delete -f crd-standalone.yaml -f crd-replication.yaml -f crd-sentinel.yaml
kubectl delete -f crd-cluster.yaml
```

---

## 实测验证总结

> 在 K8s 1.28 集群上完成四种模式全量测试（2026-08-16）

### 四种模式测试结果

| 模式 | 镜像 | 结果 | 验证内容 |
|:---|:---|:---|:---|
| **Standalone** | `redis:7.2.14`（通用） | ✅ | PING/SET/GET 正常 |
| **Replication** | `redis:7.2.14`（通用） | ✅ | 1 master + 2 slave 同步正常 |
| **Sentinel** | `redis:7.2.14` + `opstree/redis-sentinel:v7.2.13` | ✅ | 监控 mymaster + 自动 failover |
| **Cluster** | `opstree/redis:v7.2.13` | ✅ | 6 节点，16384 slots 全部 ok |

### 镜像需求确认（通过实测）

```mermaid
graph TD
    A["redis:7.2.14<br/>（通用 Docker Hub 镜像）"] -->|"Standalone"| OK1["✅"]
    A -->|"Replication"| OK2["✅"]
    A -->|"Sentinel 数据层"| OK3["✅"]
    A -->|"Sentinel 哨兵层"| FAIL1["❌ entrypoint 不认 SERVER_MODE"]
    A -->|"Cluster"| FAIL2["❌ cluster-enabled=no"]

    B["opstree/redis-sentinel:v7.2.13<br/>（专用哨兵镜像）"] -->|"Sentinel 哨兵层"| OK4["✅"]

    C["opstree/redis:v7.2.13<br/>（定制 redis 镜像）"] -->|"Cluster"| OK5["✅"]
```

| 镜像 | 用途 | 哪些模式需要 | 原因 |
|:---|:---|:---|:---|
| `redis:7.2.14` | 数据节点（redis-server） | Standalone、Replication、Sentinel(数据层) | 默认 entrypoint 就是 redis-server |
| `quay.io/opstree/redis-sentinel:v7.2.13` | 哨兵节点 | **仅 Sentinel** | 专用 entrypoint 识别 `SERVER_MODE=sentinel` |
| `quay.io/opstree/redis:v7.2.13` | 数据节点（含 cluster 支持） | **仅 Cluster** | 专用 entrypoint 识别 `SERVER_MODE=cluster` 并启用 `cluster-enabled yes` |
| `quay.io/opstree/redis-exporter:v1.44.0` | Prometheus 监控 | 全部（可选） | sidecar 暴露 :9121/metrics |

> ⚠️ **关键发现**：通用 `redis:7.2.14` 镜像的 `docker-entrypoint.sh` 只认命令行参数，不认 operator 设置的 `SERVER_MODE` 环境变量。只有 opstree 的定制镜像能正确识别并切换启动模式。

### v0.25.0 已知 Bug 与规避

| Bug | 影响 | 状态 | 规避方式 |
|:---|:---|:---|:---|
| `additionalRedisConfig` 内容被当成 ConfigMap 名 | Pod 创建失败 | ❌ 未修复（v0.12~v0.25 一直存在） | 用 `redisSecret` 设密码 |
| 空 `additionalRedisConfig: ""` 生成无名 ConfigMap volume | StatefulSet 无效 | ❌ | 完全不写 `redisConfig` 段 |
| 通用 redis 镜像不识别 `SERVER_MODE` | Sentinel/Cluster 起错 | 设计如此 | 用 opstree 专用镜像 |
| Operator 缺 CRD 时 crash loop | Operator 无法启动 | 设计如此 | 全部 4 个 CRD 都装 |

### 正确的密码设置方式

```yaml
# ✅ 推荐：redisSecret（引用 K8s Secret）
spec:
  kubernetesConfig:
    redisSecret:
      name: redis-password
      key: password

# ❌ 不推荐：additionalRedisConfig（v0.25.0 有 bug）
# spec:
#   redisConfig:
#     additionalRedisConfig: |
#       requirepass xxx
```

---

## 常见问题

### Sentinel Pod 起成 redis-server（不是 redis-sentinel）

**原因**：用了通用 `redis:7.2.14` 镜像，其 entrypoint 不认 `SERVER_MODE=sentinel` 环境变量。

**解决**：RedisSentinel CR 的 image 改为 `quay.io/opstree/redis-sentinel:v7.2.13`。

### Cluster 模式 cluster-enabled=no

**原因**：用了通用 `redis:7.2.14` 镜像，entrypoint 不认 `SERVER_MODE=cluster`，不会自动加 `--cluster-enabled yes`。

**解决**：RedisCluster CR 的 image 改为 `quay.io/opstree/redis:v7.2.13`（opstree 定制镜像，entrypoint 能识别 cluster 模式）。

### Operator 崩溃循环（CRD cache sync timeout）

**原因**：Operator 需要全部 4 个 CRD 才能启动。缺任何一个 → watch 失败 → 超时重启。

**解决**：全部 4 个 CRD 都装上，然后重启 operator：
```bash
kubectl rollout restart deployment redis-operator -n redis-operator
```

### additionalRedisConfig 导致 ConfigMap 名错误

**原因**：Operator v0.25.0 的已知 bug，`additionalRedisConfig` 的内容被当成了 ConfigMap 名称。

**解决**：改用 `redisSecret` 方式设置密码，不要用 `additionalRedisConfig`。

### PVC 未绑定（Pending）

**原因**：没有默认 StorageClass，或 SC 是 `WaitForFirstConsumer` 模式等待调度。

**解决**：确保有默认 SC（`kubectl get sc`），或在 CR 里指定 `storageClassName`。

### 镜像拉取失败

**原因**：私有仓库需要认证。

**解决**：创建 imagePullSecret 并 patch ServiceAccount：
```bash
kubectl create secret docker-registry swr-auth -n ai \
  --docker-server=<registry> --docker-username=<user> --docker-password=<pass>
kubectl patch serviceaccount default -n ai \
  -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'
```

---

## 监控集成（Prometheus）

启用 Redis Exporter：

```yaml
redisExporter:
  enabled: true
  image: quay.io/opstree/redis-exporter:v1.44.0
```

### 集群内 Prometheus（自动发现）

Pod annotations 自动被 Prometheus 抓取：
```yaml
prometheus.io/scrape: "true"
prometheus.io/port: "9121"
```

### 集群外 Prometheus

```yaml
# prometheus.yml 配置
scrape_configs:
  - job_name: 'redis'
    kubernetes_sd_configs:
      - role: pod
        namespaces:
          names: ['ai']
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
        action: keep
        regex: true
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_port]
        action: replace
        target_label: __address__
        regex: (.+)
        replacement: ${1}:9121
```

### ServiceMonitor（kube-prometheus-stack）

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: redis-metrics
  namespace: ai
spec:
  selector:
    matchLabels:
      app: redis-replication
  endpoints:
    - port: redis-exporter
      interval: 15s
```

---

## Operator 运维

### Operator 需要几个 Pod？

**默认 1 个 Pod 就够**。Operator 是无状态控制器，不存数据：

| 副本数 | 场景 |
|:---|:---|
| 1（默认） | 大多数场景。挂了 Deployment 几秒内重建 |
| 2+（可选） | 极端高可用要求。多副本用 leader election |

### Operator 挂了影响 Redis 吗？

**不影响数据读写。**

```mermaid
flowchart LR
    subgraph NORMAL["正常运行"]
        A["应用"] -->|"读写"| R["Redis Pod"]
        OP["Operator"] -.->|"旁路观察"| R
    end

    subgraph DOWN["Operator 挂了"]
        A2["应用"] -->|"读写正常 ✅"| R2["Redis Pod"]
        OP2["Operator ❌"] -.-x R2
        S["Sentinel"] -->|"failover 独立运行 ✅"| R2
    end
```

- 应用 → Redis 数据路径**不经过 Operator**
- Sentinel failover **独立运行**，不依赖 Operator
- Operator 只负责 reconcile（扩容/修复），挂了期间这些能力暂停

### Sentinel 模式日常维护

#### 定期检查清单

| 频率 | 操作 | 命令 |
|:---|:---|:---|
| 每天 | 检查主从同步延迟 | `redis-cli INFO replication \| grep lag` |
| 每周 | 检查内存使用率 | `redis-cli INFO memory \| grep used_memory_peak_perc` |
| 每周 | 检查慢查询 | `redis-cli SLOWLOG GET 10` |
| 每月 | 手动触发 failover 验证 | `redis-cli -p 26379 SENTINEL failover mymaster` |
| 每月 | 检查 PVC 使用率 | `kubectl exec ... -- df -h /data` |

#### 常见问题处理

| 问题 | 现象 | 处理 |
|:---|:---|:---|
| Sentinel 检测到下线但没 failover | `+sdown` 但不 `+odown` | 确保 ≥2 个 Sentinel 活着（quorum=2） |
| Failover 后双主 | 旧 master 恢复后没变 replica | 手动 `SLAVEOF <new-master-ip> 6379` 或删 Pod |
| Replica 同步延迟大 | `lag` > 1 | 检查网络；调大 `repl-backlog-size` |
| PVC 满 | Pod OOMKilled 或 Evicted | 扩 PVC 或调 AOF rewrite 参数 |
| 密码不生效 | 连接不需要密码 | 部署后 `CONFIG SET requirepass <密码>` |

#### 最坏情况：全挂恢复

```bash
# 等 Operator 自动重建（2-3 分钟）
kubectl get pod -n ai | grep redis

# 如果 Operator 也挂，先恢复
kubectl rollout restart deployment redis-operator -n redis-operator

# 如果 PVC 数据损坏，删 CR 重建
kubectl delete redissentinel redis-sentinel -n ai
kubectl delete redisreplication redis-replication -n ai
kubectl delete pvc -n ai -l app=redis-replication
kubectl apply -f cr-sentinel.yaml -n ai
```
