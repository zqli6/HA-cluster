# Redis Operator 架构与原理

> OT-Container-Kit Redis Operator v0.25.0
> 本文档聚焦**架构设计、组件原理、工作机制**。部署和调优请见 [DEPLOYMENT.md](DEPLOYMENT.md)。

## 官方资源

| 资源 | 地址 |
|:---|:---|
| Operator GitHub | https://github.com/OT-CONTAINER-KIT/redis-operator |
| 官方文档 | https://ot-container-kit.github.io/redis-operator/ |
| Helm Chart | https://github.com/OT-CONTAINER-KIT/redis-operator/tree/master/helm-charts/redis-operator |
| CRD 定义 | https://github.com/OT-CONTAINER-KIT/redis-operator/tree/v0.25.0/config/crd/bases |
| CR 示例 | https://github.com/OT-CONTAINER-KIT/redis-operator/tree/master/example |
| Releases | https://github.com/OT-CONTAINER-KIT/redis-operator/releases |

## 组件总览

```mermaid
flowchart TB
    subgraph OP["redis-operator namespace"]
        OPR["Redis Operator v0.25.0<br/>监听 CRD → 创建 K8s 资源"]
    end

    subgraph AI["ai namespace"]
        direction TB
        subgraph CRD["Custom Resources"]
            CR1["Redis<br/>(Standalone)"]
            CR2["RedisReplication<br/>(主从)"]
            CR3["RedisSentinel<br/>(哨兵)"]
            CR4["RedisCluster<br/>(分片)"]
        end
        subgraph PODS["Operator 自动创建"]
            STS["StatefulSet<br/>redis Pod"]
            SVC["Service<br/>ClusterIP/Headless"]
            CM["ConfigMap<br/>redis.conf"]
        end
    end

    OPR -->|"watch & reconcile"| CRD
    CRD -->|"生成"| PODS
```

## 四种部署模式

### 模式对比

| 模式 | CRD | 镜像 | 节点 | 自动 Failover | 适用场景 |
|:---|:---|:---|:---|:---|:---|
| **Standalone** | `Redis` | `redis:7.2.14` | 1 | ❌ | 开发/测试 |
| **Replication** | `RedisReplication` | `redis:7.2.14` | 1 master + N replica | ❌ 手动切换 | 读写分离 |
| **Sentinel** | `RedisReplication` + `RedisSentinel` | `redis:7.2.14` + `redis-sentinel:v7.2.13` | 3 数据 + 3 哨兵 | ✅ | 生产 HA |
| **Cluster** | `RedisCluster` | `redis:7.2.14` | 3 master + 3 replica | ✅ | 大数据/高并发 |

### Standalone 模式

```mermaid
flowchart LR
    APP["应用"] -->|":6379"| SVC["redis Service<br/>(ClusterIP)"]
    SVC --> R0["redis-0<br/>(单节点)"]
```

最简单的部署，一个 Pod，无冗余。适合开发测试。

### Replication 模式（主从复制）

```mermaid
flowchart TB
    APP["应用"] -->|"写 :6379"| SVC["redis-replication<br/>Service"]
    SVC --> M["redis-replication-0<br/><b>Master</b>"]
    M -->|"异步复制"| R1["redis-replication-1<br/>Replica"]
    M -->|"异步复制"| R2["redis-replication-2<br/>Replica"]
```

- 1 master 负责写，N replica 同步数据
- Master 挂了需要**手动 failover**（`SLAVEOF NO ONE`）
- Operator 自动选举初始 master

### Sentinel 模式（推荐生产）

```mermaid
flowchart TB
    APP["应用"] -->|":6379"| SVC["redis-replication<br/>Service"]

    subgraph DATA["数据层（RedisReplication）"]
        M["redis-replication-0<br/><b>Master</b>"]
        R1["redis-replication-1<br/>Replica"]
        R2["redis-replication-2<br/>Replica"]
    end

    subgraph SENT["哨兵层（RedisSentinel）"]
        S0["redis-sentinel-0"]
        S1["redis-sentinel-1"]
        S2["redis-sentinel-2"]
    end

    SVC --> M
    M -->|"异步复制"| R1
    M -->|"异步复制"| R2
    S0 -->|"监控 :26379"| M
    S1 -->|"监控"| M
    S2 -->|"监控"| M
    S0 -.->|"failover 投票"| S1
    S1 -.->|"failover 投票"| S2
```

**工作原理**：

1. 3 个 Sentinel 节点（端口 26379）每秒对 master 做心跳检测
2. `down-after-milliseconds=5000`：master 无响应 5s 后标记为**主观下线（SDOWN）**
3. 当 `quorum=2` 个 Sentinel 都认为 SDOWN → 标记为**客观下线（ODOWN）**
4. Sentinel 选举 leader → leader 执行 `SLAVEOF NO ONE` 提升 replica 为新 master
5. 其他 replica 自动 `SLAVEOF` 新 master → 完成 failover

**Failover 时间**：5s（检测）+ 选举（<1s）+ 切换（<1s）≈ **~6-7 秒**

**镜像要求**：

| 组件 | 镜像 | 原因 |
|:---|:---|:---|
| RedisReplication | `redis:7.2.14`（通用） | 数据节点跑 `redis-server` |
| RedisSentinel | `quay.io/opstree/redis-sentinel:v7.2.13`（**专用**） | 哨兵跑 `redis-sentinel`，需要专用 entrypoint |

> ⚠️ 通用 `redis` 镜像的 entrypoint 不认 `SERVER_MODE=sentinel` 环境变量，只有 opstree 专用镜像能正确启动 sentinel 进程。

### Cluster 模式（分片集群）

```mermaid
flowchart TB
    APP["应用<br/>(Redis Cluster Client)"] -->|"MOVED/ASK"| LB["redis-cluster-leader<br/>Service"]

    subgraph SLOTS["16384 slots 分片"]
        L0["leader-0<br/>slots 0-5460"]
        L1["leader-1<br/>slots 5461-10922"]
        L2["leader-2<br/>slots 10923-16383"]
    end

    subgraph REPLICAS["副本"]
        F0["follower-0<br/>(replica of L0)"]
        F1["follower-1<br/>(replica of L1)"]
        F2["follower-2<br/>(replica of L2)"]
    end

    LB --> L0
    LB --> L1
    LB --> L2
    L0 -->|"复制"| F0
    L1 -->|"复制"| F1
    L2 -->|"复制"| F2
```

**工作原理**：

1. 数据按 `CRC16(key) % 16384` 分配到 slot
2. 3 个 leader 各负责一段 slot（自动均分）
3. 每个 leader 有 1 个 follower 做冗余
4. leader 挂了 → follower 自动 promote（cluster 内置 failover）
5. 客户端收到 `MOVED` 重定向 → 自动路由到正确节点

**注意**：应用必须使用 **Redis Cluster 模式客户端**（如 `redis-py-cluster`、Jedis Cluster、`ioredis` cluster mode）。

## Operator 工作机制

```mermaid
sequenceDiagram
    participant U as 用户
    participant K as K8s API
    participant OP as Redis Operator
    participant R as Redis Pods

    U->>K: kubectl apply -f cr-sentinel.yaml
    K->>OP: Watch 事件: RedisReplication/RedisSentinel 创建
    OP->>K: 创建 StatefulSet（3 replica pods）
    OP->>K: 创建 Service（headless + clusterIP）
    OP->>K: 创建 ConfigMap（redis.conf）
    K->>R: 调度 Pod 到节点
    R->>R: 启动 redis-server / redis-sentinel
    OP->>R: 检测 master 选举结果
    OP->>K: 更新 CR status（MASTER=pod-0）

    loop Reconcile Loop
        OP->>K: 检查 CR 期望状态 vs 实际状态
        OP->>K: 自动修复差异（scale/restart/recreate）
    end
```

## 密码管理机制

Operator v0.25.0 支持两种密码设置方式：

| 方式 | 字段 | 作用 |
|:---|:---|:---|
| `redisSecret` | `spec.kubernetesConfig.redisSecret` | 引用 K8s Secret（推荐） |
| `additionalRedisConfig` | `spec.redisConfig.additionalRedisConfig` | 直接写 `requirepass`（⚠️ 有 ConfigMap 名称 bug） |

> ⚠️ `additionalRedisConfig` 在 v0.25.0 存在已知 bug（内容被当成 ConfigMap 名），推荐用 `redisSecret` 方式。

## 监控（Redis Exporter）

每个 Redis Pod 可选启用 `redis-exporter` sidecar，暴露 Prometheus 指标：

```mermaid
flowchart LR
    subgraph Pod["Redis Pod"]
        RS["redis-server<br/>:6379"]
        EX["redis-exporter<br/>:9121/metrics"]
    end
    PROM["Prometheus"] -->|"scrape :9121"| EX
    EX -->|"INFO/SLOWLOG"| RS
```

| 采集方式 | 配置 |
|:---|:---|
| 集群内 Prometheus（自动发现） | Pod annotation: `prometheus.io/scrape: "true"`, `prometheus.io/port: "9121"` |
| 集群外 Prometheus | 暴露 NodePort 或配置 `kubernetes_sd_config` |
| ServiceMonitor（kube-prometheus-stack） | 创建 ServiceMonitor CR 指向 redis exporter service |

启用方式：

```yaml
redisExporter:
  enabled: true
  image: quay.io/opstree/redis-exporter:v1.44.0
```
