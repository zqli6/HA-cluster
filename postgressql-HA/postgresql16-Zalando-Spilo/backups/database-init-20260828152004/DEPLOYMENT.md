# PostgreSQL HA 部署与参数调优

> 基于 Zalando Spilo（Patroni）+ HAProxy 的 PostgreSQL 高可用集群。
> 本文档聚焦**部署步骤、配置参数、性能调优**。架构和原理请见 [ARCHITECTURE.md](ARCHITECTURE.md)。

## 部署

### 前置条件

- K8s >= v1.20
- Helm >= v3.0.3
- StorageClass（或使用默认 SC）
- 镜像已 load 到所有节点

### 镜像准备

```bash
# 每个节点执行
docker load -i spilo-16-3.3-p1.tar
docker load -i haproxy-2.9-alpine.tar
```

### 安装

```bash
kubectl create ns ai
helm install pg ./postgresql-ha -n ai
```

### 升级

```bash
helm upgrade pg ./postgresql-ha -n ai
```

### 网络策略与驱逐保护

默认启用两个 NetworkPolicy，但**不限制访问来源**：

- 任何来源都可以访问 PostgreSQL Pod 的 `5432` 和 Patroni `8008`；
- 任何来源都可以访问 HAProxy 的写端口 `5432`、读端口 `5433` 和 stats `8404`；
- 只限制目标端口，不配置来源白名单；
- 默认不限制 Egress，避免影响 DNS、Kubernetes API、Patroni DCS 和 PostgreSQL 主从复制。

如需完全关闭 NetworkPolicy，可设置：

```yaml
networkPolicy:
  enabled: false
```

默认启用两个 PodDisruptionBudget：

```yaml
podDisruptionBudget:
  enabled: true
  postgresql:
    maxUnavailable: 1
  haproxy:
    maxUnavailable: 1
```

PDB 只限制节点维护等主动驱逐，不保护节点突然宕机，也不阻止手动删除 Pod。生产环境建议保留 PostgreSQL 的 3 副本和 HAProxy 的 2 副本，否则 PDB 可能使主动驱逐等待。

不再需要配置 `additionalPostgresqlIngress` 或 `additionalHaproxyIngress`，因为当前策略不限制访问来源。
## 卸载

```bash
helm uninstall pg -n ai

# 清理残留（重要！）
kubectl delete configmap -n ai pg-ha-leader pg-ha-config 2>/dev/null

# PVC 需手动清理
kubectl delete pvc -n ai -l app.kubernetes.io/name=postgresql-ha
```

## 验证

```bash
# 查看 Pod 状态（3 个 Spilo + 2 个 HAProxy 全 Running）
kubectl get pod -n ai -l 'app.kubernetes.io/name=postgresql-ha'

# 查看 Patroni 集群状态
kubectl exec -n ai pg-postgresql-ha-0 -- curl -s http://localhost:8008/cluster

# HAProxy stats 页面
kubectl port-forward -n ai svc/pg-postgresql-ha-haproxy 8404:8404

# 写入测试（通过 HAProxy primary 端口）
PGPASSWORD=<password> psql -h pg-postgresql-ha-haproxy -p 5432 -U postgres -c "SELECT 1"

# 只读测试（通过 HAProxy replica 端口）
PGPASSWORD=<password> psql -h pg-postgresql-ha-haproxy -p 5433 -U postgres -c "SELECT pg_is_in_recovery()"
```

## 应用连接串

```
# 写（主库）— 应用统一连这个
host=pg-postgresql-ha-haproxy port=5432 user=postgres password=<password> dbname=<db>

# 读（从库，roundrobin 负载均衡）
host=pg-postgresql-ha-haproxy port=5433 user=postgres password=<password> dbname=<db>
```

---

## 配置参数总览

| 参数 | 默认值 | 说明 |
|:---|:---|:---|
| `replicaCount` | 3 | Spilo 实例数（1 primary + N-1 replica） |
| `image.repository` | `ghcr.io/zalando/spilo-16` | Spilo 镜像 |
| `image.tag` | `3.3-p1` | Spilo 版本 |
| `auth.superuserPassword` | - | postgres 超级用户密码 |
| `auth.replicationUser` | `replicator` | 复制用户名 |
| `auth.replicationPassword` | - | 复制用户密码 |
| `patroni.scope` | `pg-ha` | Patroni 集群名 |
| `patroni.ttl` | 30 | Leader 锁 TTL（秒） |
| `patroni.loopWait` | 10 | Patroni 主循环间隔（秒） |
| `patroni.retryTimeout` | 10 | 重试超时（秒） |
| `patroni.maximumLagOnFailover` | 33554432 (32MB) | failover 允许的最大复制延迟 |
| `persistence.size` | `100Gi` | 数据卷大小 |
| `persistence.storageClass` | `""` | 存储类（空=默认 SC） |
| `haproxy.replicas` | 2 | HAProxy 副本数 |
| `haproxy.image.repository` | `haproxy` | HAProxy 镜像 |
| `haproxy.image.tag` | `2.9-alpine` | HAProxy 版本 |

---

## 参数详解与调优

### 1. Patroni 核心参数

#### ttl / loopWait / retryTimeout 三者的关系

这三个参数是 Patroni 故障检测的核心，**必须满足约束关系**：

```
ttl > loopWait + retryTimeout
```

| 参数 | 值 | 含义 | 约束 |
|:---|:---|:---|:---|
| `ttl` | 30s | Leader 锁有效期。leader 必须在 ttl 内续约，否则锁过期 | 必须 > loopWait + retryTimeout |
| `loopWait` | 10s | Patroni 主循环间隔，检查健康、续约锁 | 越小故障检测越快，但 CPU 开销越高 |
| `retryTimeout` | 10s | 单次操作失败后的重试窗口 | 网络抖动时防止误判 |

**为什么是 30 / 10 / 10**：

```
30 > 10 + 10 = 20 ✅ 满足约束
```

- `ttl=30` 意味着 primary 最多失联 30s 才被判定死亡
- `loopWait=10` 意味着 leader 每 10s 续约一次，30s 内能续约 3 次，抗 1-2 次抖动
- `retryTimeout=10` 意味着网络抖动 10s 内不会触发 failover

**调优档位参考**：

| 场景 | ttl | loopWait | retryTimeout | 效果 |
|:---|:---|:---|:---|:---|
| 快速 failover（牺牲稳定性） | 15 | 5 | 5 | ~15s 检测，但易误判 |
| **当前配置（均衡）** | 30 | 10 | 10 | ~30s 检测，抗抖动 |
| 稳定优先（网络差时） | 60 | 10 | 15 | ~60s 检测，几乎不误判 |

> ⚠️ **不要盲目调小 ttl**。ttl 太小会导致网络抖动时频繁 failover（脑裂风险），ttl 太大导致故障恢复慢。30s 是生产环境的经验值。

#### maximumLagOnFailover（32MB）

**数据安全与可用性的权衡参数**。

```yaml
maximumLagOnFailover: 33554432   # 32MB
```

| 值 | 含义 | 影响 |
|:---|:---|:---|
| 小（如 1MB，Patroni 默认） | replica 落后超过 1MB 就**拒绝 failover** | 保护数据，但可能 failover 失败 |
| 大（如 32MB，当前） | replica 落后 32MB 以内都**允许 failover** | failover 更易成功，但最坏丢 32MB |

**场景参考**：

| 业务类型 | 建议值 |
|:---|:---|
| 金融交易/订单 | 1-5MB，甚至同步复制（零丢失） |
| AI 助手/日志分析 | 32MB 或更大，容忍少量数据丢失换高可用 |
| 需要零丢失 | 同步复制 |

### 2. PostgreSQL 运行参数

#### Spilo 自动调优的真相（源码确认）

Spilo 镜像通过 `/scripts/configure_spilo.py` 只自动计算 **2 个参数**：

```python
# K8s 环境取内存的 1/5，非 K8s 取 1/4
sb_ratio = 5 if USE_KUBERNETES else 4
shared_buffers = int(os_memory_mb / sb_ratio)

# 每 30MB 内存一个连接，最少 100，最多 1000
max_connections = min(max(100, int(os_memory_mb/30)), 1000)
```

| 参数 | 自动公式 | 4Gi 内存实测值 |
|:---|:---|:---|
| `shared_buffers` | 内存 / 5 | 819MB |
| `max_connections` | 内存 / 30（100~1000） | 100（受 Patroni 管控，实际未覆盖） |

**除此之外，Spilo 还内置一批生产级默认参数**（日志、autovacuum、WAL 等），这些是写死的，见下表。

#### 参数注入方式（重要！）

| 方式 | 是否生效 | 说明 |
|:---|:---|:---|
| `PATRONI_POSTGRESQL_PARAMETERS` 环境变量 | ❌ 不生效 | 会被 Spilo 自动计算覆盖 |
| `SPILO_CONFIGURATION` 环境变量（bootstrap 段） | ⚠️ 仅首次 bootstrap | 集群已存在后无效 |
| **REST API 改 DCS** | ✅ **立即生效** | 对已运行集群唯一有效方式 |

**对已运行集群改参数的正确方式**：

```bash
# 进入 primary Pod
kubectl exec -it -n ai <primary-pod> -- bash

# REST API PATCH（立即生效，需要重启的参数会触发滚动重启）
curl -s -XPATCH -d '{"postgresql":{"parameters":{"<参数名>":"<值>"}}}' \
  http://localhost:8008/config

# 或用 patronictl（交互式）
patronictl edit-config
```

> ⚠️ **关键**：改 `shared_buffers` 等需要重启的参数，Patroni 会自动触发滚动重启（先 replica 后 primary，不中断服务）。

#### 常见性能参数详解与阶梯规模参考

| 参数 | 作用 | 小规模<br/><10GB/<50连接 | 中规模<br/>10-100GB/50-200连接 | 大规模<br/>>100GB/>200连接 |
|:---|:---|:---|:---|:---|
| `shared_buffers` | 共享内存缓存（自动调优） | 自动（内存/5） | 自动 | 自动，可手动调大 |
| `effective_cache_size` | 告诉规划器 OS 缓存多大 | 内存 50% | 内存 60-75% | 内存 75% |
| `work_mem` | 排序/哈希单操作内存 | 4MB | 8-16MB | 32-64MB |
| `maintenance_work_mem` | VACUUM/索引维护 | 64MB | 128-256MB | 512MB-1GB |
| `max_wal_size` | WAL 大小（影响 checkpoint 频率） | 1GB | 2GB | 4GB |
| `checkpoint_timeout` | checkpoint 间隔 | 5min | 5-10min | 10-15min |
| `default_statistics_target` | 统计信息采样精度 | 100 | 100-200 | 200-500 |
| `random_page_cost` | 随机页访问成本（SSD 调小） | 1.1（SSD） | 1.1 | 1.1 |
| `effective_io_concurrency` | 并发 IO 数（SSD 可调高） | 200 | 200 | 200-400 |
| `max_connections` | 最大连接数（Patroni 管控） | 100 | 200-300 | 500+（配合 PgBouncer） |

#### Spilo 内置的生产级默认参数（无需改）

以下参数 Spilo 在 bootstrap 时自动设置，通常**不用改**：

| 参数 | 值 | 作用 |
|:---|:---|:---|
| `wal_level` | hot_standby | 复制必需 |
| `hot_standby` | on | replica 可读 |
| `max_replication_slots` | 10 | 复制槽 |
| `max_wal_senders` | 10 | WAL 发送进程 |
| `wal_compression` | on | WAL 压缩 |
| `archive_mode` | on | WAL 归档 |
| `checkpoint_completion_target` | 0.9 | 平滑 checkpoint |
| `autovacuum_vacuum_scale_factor` | 0.05 | 触发 VACUUM 阈值 |
| `autovacuum_analyze_scale_factor` | 0.02 | 触发 ANALYZE 阈值 |
| `autovacuum_max_workers` | 5 | autovacuum 并发 |
| `log_min_duration_statement` | 500ms | 慢查询日志 |
| `log_statement` | ddl | 记录 DDL |
| `tcp_keepalives_idle` | 900s | 连接保活 |

#### 当前 chart 的手动参数配置

`values.yaml` 中的 `postgresql.parameters` 配置了以下**非管控参数**（通过 `SPILO_CONFIGURATION` 注入）：

```yaml
postgresql:
  parameters:
    effective_cache_size: "3GB"      # 查询规划器缓存估算
    work_mem: "4MB"                  # 排序内存
    maintenance_work_mem: "128MB"    # VACUUM 内存
    max_wal_size: "1GB"              # WAL 大小
    checkpoint_timeout: "5min"       # checkpoint 间隔
    synchronous_commit: "on"         # 本地 WAL 刷盘
    default_statistics_target: "100" # 统计采样
    random_page_cost: "1.1"          # SSD 优化
    effective_io_concurrency: "200"  # SSD 并发 IO
```

> ⚠️ **注意**：这些参数通过 `SPILO_CONFIGURATION` 注入后，只在**全新集群 bootstrap 时**生效。对已运行集群，需用 REST API 改 DCS（见上文）。

#### 当前场景建议

当前是小规模（<10GB 数据、~60 连接），推荐参数：

```yaml
effective_cache_size: "3GB"    # 4Gi 内存的 75%
work_mem: "4MB"                # 简单查询，默认即可
maintenance_work_mem: "128MB"  # VACUUM 够用
random_page_cost: "1.1"        # SSD 存储
effective_io_concurrency: "200" # SSD 存储
```

**结论**：`shared_buffers` 让 Spilo 自动调（819MB 够用），其余参数按上表的小规模档设置即可，这些对 AI 助手场景已经足够，不是瓶颈。

### 3. 复制模式

#### 异步复制（当前默认）

- ✅ 性能好，写入延迟低
- ❌ Primary 崩溃时可能丢最后几个已提交事务

#### 同步复制（零丢失，未启用）

```yaml
# 需要在 DCS 配置里加（不是 values.yaml）
postgresql:
  parameters:
    synchronous_mode: on
    synchronous_commit: remote_apply   # 或 remote_write
```

- ✅ 零数据丢失
- ❌ 写入延迟增加，replica 挂掉时 primary 可能阻塞

**选择**：当前 AI 助手场景用异步 + 32MB lag 上限合理。有交易类业务再评估同步。

### 4. 资源参数

```yaml
resources:
  requests:
    cpu: 500m
    memory: 512Mi
  limits:
    cpu: 2
    memory: 4Gi
```

| 参数 | 作用 | 建议 |
|:---|:---|:---|
| `memory.limits` 4Gi | 内存上限 | 防止 OOM 杀死 PG，触发不必要的 failover |
| `cpu.requests` 500m | 保证的基础 CPU | 写负载高时调大 |

> ⚠️ 内存 limit 要 > shared_buffers + (work_mem × 并发) + 连接开销，否则 OOM。

### 5. 持久化参数

```yaml
persistence:
  size: 100Gi
  storageClass: ""      # 空 = 用默认 SC
  accessMode: ReadWriteOnce
```

| 场景 | 建议 |
|:---|:---|
| RWO + local-path | 数据绑定节点，节点故障触发真实 failover（**推荐生产**） |
| RWX + NFS | 数据跨节点可访问，Pod 可任意重建，failover 可能延迟 |

> ⚠️ **关键**：用 NFS（RWX）时，primary Pod 被杀后 StatefulSet 会在其他节点重建，Patroni 恢复 leader 身份而非 failover。要真正测试 failover，需要 local-path（RWO）。

### 6. podManagementPolicy: Parallel

```yaml
podManagementPolicy: Parallel
```

- **OrderedReady（默认）**：Pod 0 Ready 后才启动 Pod 1
- **Parallel（当前）**：所有 Pod 同时启动

**为什么用 Parallel**：Patroni 通过 DCS 协调，不依赖启动顺序，并行启动加快初始化。

### 7. HAProxy 健康检查参数

```
default-server inter 3s fall 3 rise 2 on-marked-down shutdown-sessions
```

| 参数 | 值 | 含义 |
|:---|:---|:---|
| `inter` | 3s | 健康检查间隔 |
| `fall` | 3 | 连续 3 次失败才 DOWN（9s 判故障） |
| `rise` | 2 | 连续 2 次成功才 UP（6s 恢复） |
| `on-marked-down shutdown-sessions` | — | DOWN 时立即断开已有连接 |

**调优**：
- 更快 failover → `inter 1s fall 2`（2s 检测）
- 更稳 → `inter 5s fall 5`（25s 检测，抗抖动）

---

## Failover 行为

| 场景 | 恢复时间 | 说明 |
|:---|:---|:---|
| Primary Pod 重启（同节点） | ~15s | Pod 重建后 Patroni 恢复 leader 身份 |
| Primary 节点故障（NFS） | 30-40s | TTL 过期 + election + HAProxy 感知 |
| Primary 节点故障（local-path） | 30-40s | Pod 无法重建触发真实 failover |

---

## 注意事项

- **NFS/RWX** 下 Pod 可任意重建并恢复 leader，可能不触发 failover
- **local-path/RWO** 绑定节点，节点故障触发真实 failover
- HAProxy stats（:8404）默认无认证，生产建议加 `stats auth`
- 本 chart 不含 PgBouncer，连接数超 100 时再加

---

## 文件结构

```
postgresql-ha/
├── Chart.yaml
├── README.md            # 入口（指向两个文档）
├── ARCHITECTURE.md      # 架构与原理
├── DEPLOYMENT.md        # 部署与调优（本文档）
├── values.yaml
└── templates/
    ├── _helpers.tpl
    ├── rbac.yaml
    ├── secret.yaml
    ├── statefulset.yaml
    ├── svc-headless.yaml
    ├── svc-primary.yaml
    ├── svc.yaml
    ├── haproxy-configmap.yaml
    ├── haproxy-deployment.yaml
    └── haproxy-svc.yaml
```
