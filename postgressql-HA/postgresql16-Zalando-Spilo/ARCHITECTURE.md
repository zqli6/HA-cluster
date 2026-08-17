# PostgreSQL HA 架构与原理

> 基于 Zalando Spilo（Patroni）+ HAProxy 的 PostgreSQL 高可用集群。
> 本文档聚焦**架构设计、组件原理、工作机制**。部署和调优请见 [DEPLOYMENT.md](DEPLOYMENT.md)。

## 架构总览

```mermaid
flowchart TB
    subgraph App["应用层"]
        APP["应用 / 业务服务<br/>(Dify / Nacos / 业务)"]
    end

    subgraph Proxy["HAProxy 层（2 副本）"]
        HAP["HAProxy<br/>写 :5432 / 读 :5433 / stats :8404<br/>httpchk Patroni API :8008"]
    end

    subgraph DB["PostgreSQL 集群（Spilo）"]
        P0["Spilo-0<br/><b>Primary</b><br/>PG16 + Patroni"]
        P1["Spilo-1<br/>Replica<br/>PG16 + Patroni"]
        P2["Spilo-2<br/>Replica<br/>PG16 + Patroni"]
    end

    subgraph DCS["DCS 分布式配置存储"]
        CM["K8s ConfigMap<br/>pg-ha-leader / pg-ha-config<br/>（leader election）"]
    end

    APP -->|"写 :5432"| HAP
    APP -->|"读 :5433"| HAP
    HAP -->|"/primary 健康检查 :8008"| P0
    HAP -->|"/replica 健康检查 :8008"| P1
    HAP -->|"数据流量 :5432"| P1
    HAP -->|"数据流量 :5432"| P2
    P0 <-->|"renew leader 锁"| CM
    P1 <-->|"检查 leader 锁"| CM
    P2 <-->|"检查 leader 锁"| CM
    P0 -.->|"WAL 流复制"| P1
    P0 -.->|"WAL 流复制"| P2

    classDef primary fill:#f96,stroke:#333,stroke-width:2px;
    classDef replica fill:#9cf,stroke:#333;
    class P0 primary;
    class P1,P2 replica;
```

## 组件说明

| 组件 | 镜像 | 大小 | 作用 |
|:---|:---|:---|:---|
| Spilo | `ghcr.io/zalando/spilo-16:3.3-p1` | ~1.1G | PostgreSQL 16 + Patroni 3.3.2，自动主从切换 |
| HAProxy | `haproxy:2.9-alpine` | ~30M | TCP 路由代理，通过 Patroni REST API 探测主从角色 |

## 工作原理（简述）

1. **Patroni** 运行在每个 Spilo Pod 中，通过 K8s ConfigMap 做分布式锁（leader election）
2. **Patroni REST API**（:8008）暴露节点角色：`GET /primary` 返回 200 表示主库，`GET /replica` 返回 200 表示从库
3. **HAProxy** 每 3s 向每个 Pod 的 8008 端口发 HTTP 健康检查，自动将写流量路由到 primary、读流量负载均衡到 replica
4. **Failover**：primary 不可用 → Patroni TTL(30s) 过期 → replica 竞选为新 primary → HAProxy ~9s 内感知并切换路由

---

## 深入原理

### Spilo 是什么

Spilo 是 Zalando 开源的 **PostgreSQL + Patroni 一体化 Docker 镜像**。一个镜像包含：

| 内置组件 | 版本（3.3-p1） | 作用 |
|:---|:---|:---|
| PostgreSQL | 16.3 | 数据库引擎 |
| Patroni | 3.3.2 | HA 编排器，管理主从切换 |
| pg_basebackup | 内置 | 从 primary 初始化 replica |
| pg_rewind | 内置 | 旧 primary 降级时回退 timeline |
| WAL-E/WAL-G | 内置 | WAL 归档到对象存储（可选） |
| PgBouncer | 内置（未启用） | 连接池（可通过环境变量启用） |

**为什么选 Spilo 而不是原生 PG 镜像**：原生 PG 镜像只有数据库，没有 HA 能力。要实现高可用需要自己装 Patroni + 配置复制 + 处理 failover。Spilo 把这些全封装好了，通过环境变量配置即可。

### Patroni 工作机制

Patroni 是 PostgreSQL 的**高可用编排器**，核心职责：

```mermaid
flowchart TD
    A["主循环（每 loop_wait=10s）"] --> B["1. 检查自己健康<br/>（PG 进程/查询）"]
    B --> C["2. 检查 DCS 里的 leader 锁"]
    C --> D{"我是 leader？"}
    D -->|"是"| E["3. 续约锁（renew TTL）"]
    D -->|"否"| F{"leader 锁过期？<br/>（now - renewTime > TTL）"}
    F -->|"否"| G["等待，下个循环"]
    F -->|"是"| H["发起竞选（尝试获取锁）"]
    H --> I{"竞选成功？"}
    I -->|"是"| J["promote 自己为 primary<br/>（timeline +1）"]
    I -->|"否"| G
    E --> K["7. 更新 Pod label<br/>（spilo-role: master/replica）"]
    J --> K
    K --> L["8. 暴露 REST API :8008"]
    L --> A
    G --> A
```

#### DCS（Distributed Configuration Store）

Patroni 需要一个分布式存储来做 leader election。支持多种后端：

| DCS 后端 | 适用场景 |
|:---|:---|
| etcd | 独立部署的 HA 集群（最推荐） |
| ZooKeeper | 已有 ZK 集群时 |
| Consul | 已有 Consul 时 |
| **K8s ConfigMap** | K8s 环境，零额外组件（本方案使用） |
| K8s Endpoints | K8s 环境备选 |

本方案使用 **ConfigMap DCS**（`KUBERNETES_USE_CONFIGMAPS=true`），Patroni 自动创建两个 ConfigMap：
- `pg-ha-leader`：存 leader 信息（谁是 primary、renewTime、TTL）
- `pg-ha-config`：存集群配置

#### Leader Election 过程

```mermaid
sequenceDiagram
    participant P0 as Pod-0
    participant P1 as Pod-1
    participant P2 as Pod-2
    participant CM as ConfigMap DCS

    Note over P0,P2: 初始状态：3 个 Pod 新启动，无 leader

    P0->>CM: 尝试创建 pg-ha-leader（atomic create）
    CM-->>P0: 成功 → P0 成为 leader
    P0->>P0: bootstrap（initdb）→ 变成 primary

    P1->>CM: 尝试创建 pg-ha-leader
    CM-->>P1: 失败（已存在）
    P1->>P0: pg_basebackup 复制数据 → 变成 replica

    P2->>CM: 尝试创建 pg-ha-leader
    CM-->>P2: 失败（已存在）
    P2->>P0: pg_basebackup 复制数据 → 变成 replica

    Note over P0,P2: 稳态运行
    loop 每 loop_wait=10s
        P0->>CM: renew leader 锁
        P1->>CM: 检查 leader 锁
        P2->>CM: 检查 leader 锁
    end
```

#### Failover 过程

```mermaid
sequenceDiagram
    participant P0 as Pod-0 (Primary)
    participant P1 as Pod-1 (Replica)
    participant P2 as Pod-2 (Replica)
    participant CM as ConfigMap DCS
    participant HA as HAProxy

    Note over P0: T=0s: Primary 挂了，停止 renew 锁

    Note over P1,P2: T=10s~30s: Replica 检查锁，renewTime 未过期（TTL=30s）

    Note over P1,P2: T=30s: 锁过期（now - renewTime > 30s）

    P1->>CM: 竞选（update ConfigMap）
    P2->>CM: 竞选（update ConfigMap）
    CM-->>P1: 成功（K8s 乐观锁保证只有一个赢）
    CM-->>P2: 失败

    P1->>P1: promote → timeline +1 → 变成新 primary
    P1->>P1: 更新 Pod label → spilo-role: master

    HA->>P1: 健康检查 /primary 返回 200（T=33s）
    HA->>HA: 切换写流量到 Pod-1

    Note over HA: T=33s: Failover 完成 ✅
```

#### Pod Label 动态更新

Patroni 每个循环通过 K8s API PATCH 自己的 Pod label：

```yaml
# Primary Pod 的 label
metadata:
  labels:
    spilo-role: master

# Replica Pod 的 label
metadata:
  labels:
    spilo-role: replica
```

这就是为什么 RBAC 需要 `pods: [patch]` 权限——Patroni 要改自己的 label。

### HAProxy 工作机制

HAProxy 在本方案中是 **L4（TCP）路由代理**，不解析 SQL。

#### 核心配置解读

```
listen primary
    bind *:5000                              # 监听写端口
    option httpchk GET /primary              # 健康检查：HTTP GET Patroni API
    http-check expect status 200             # 只有返回 200 才认为是 primary
    default-server inter 3s fall 3 rise 2 on-marked-down shutdown-sessions
    server pg0 pg-postgresql-ha-0.pg-postgresql-ha-headless:5432 check port 8008
    server pg1 pg-postgresql-ha-1.pg-postgresql-ha-headless:5432 check port 8008
    server pg2 pg-postgresql-ha-2.pg-postgresql-ha-headless:5432 check port 8008

listen replicas
    bind *:5001                              # 监听读端口
    balance roundrobin                       # 读负载均衡
    option httpchk GET /replica              # 只路由到 replica
```

**关键设计**：`check port 8008` 表示健康检查走 Patroni API（8008），但数据流量走 PostgreSQL（5432）。两条路径解耦。

#### 为什么 HAProxy 比 K8s Service label selector 更好

| | K8s Service（label selector） | HAProxy（httpchk） |
|:---|:---|:---|
| 切换机制 | Patroni 改 label → endpoint controller 刷新 → kube-proxy 更新 iptables | HAProxy 直接探测 API |
| 切换延迟 | loop_wait(10s) + endpoint 刷新(~2s) = ~12s | 健康检查 inter(3s) × fall(3) = ~9s |
| 故障检测 | 被动（等 label 变） | 主动探测 |
| 已有连接处理 | 无（旧连接挂着直到超时） | `on-marked-down shutdown-sessions` 立即断开 |
| stats 监控 | 无 | `:8404` stats 页面 |

### PostgreSQL 流复制（Streaming Replication）

Primary 和 Replica 之间通过 **WAL（Write-Ahead Log）流复制** 保持同步：

```mermaid
flowchart LR
    subgraph Primary
        T["事务提交"] --> W["写 WAL"]
        W --> S["WAL sender 进程"]
    end
    S -->|"网络传输 WAL"| R["WAL receiver 进程"]
    subgraph Replica
        R --> L["写入本地 WAL"]
        L --> A["replay 应用"]
    end
```

复制模式：
- **异步复制**（本方案默认）：Primary 不等 Replica 确认就提交。性能高，但 failover 时可能丢最后几个事务。
- **同步复制**（可选）：Primary 等至少一个 Replica 确认才提交。零数据丢失，但延迟增加。

### 完整请求流程（以写入为例）

```mermaid
sequenceDiagram
    participant APP as 应用
    participant HA as HAProxy :5432
    participant P as Primary Pod :5432
    participant R as Replica

    APP->>HA: 连接 pg-postgresql-ha-haproxy:5432
    HA->>HA: 查找 /primary 返回 200 的 backend
    HA->>P: 转发 TCP 连接
    P->>P: 执行 SQL → 写 WAL → 返回结果
    P-->>APP: 返回响应（通过 HAProxy）
    P-->>R: WAL 异步推送（后台）
```

### Failover 后旧 Primary 如何恢复

旧 Primary 恢复后，Patroni 检测到 DCS 中 leader 已经是别人 → 自动降级为 replica：

```mermaid
flowchart TD
    A["旧 Primary 恢复"] --> B["Patroni 启动，检查 DCS"]
    B --> C["发现 leader 是别人（不是自己）"]
    C --> D["执行 pg_rewind<br/>（回退到分叉点）"]
    D --> E["连接新 Primary 开始流复制"]
    E --> F["更新 label → spilo-role: replica"]
    F --> G["作为 replica 正常运行 ✅"]
```

`pg_rewind` 是关键——它让旧 primary 回到与新 primary 一致的 timeline 起点，避免数据分叉。

---

## Service 清单

| Service 名称 | 端口 | 用途 |
|:---|:---|:---|
| `<release>-postgresql-ha-haproxy` | 5432(写), 5433(读), 8404(stats) | **应用连接入口** |
| `<release>-postgresql-ha-primary` | 5432 | 直连主库（label selector 备用） |
| `<release>-postgresql-ha-replica` | 5432 | 直连从库（label selector 备用） |
| `<release>-postgresql-ha-headless` | 5432 | StatefulSet 内部 DNS |

---

## 关于连接池

### 为什么 PostgreSQL 比 MySQL 更需要连接池

| | PostgreSQL | MySQL |
|:---|:---|:---|
| 连接模型 | 每连接 fork 一个**进程**（~5-10MB） | 每连接创建一个**线程**（~256KB-1MB） |
| 建连开销 | 重（进程 fork，~5-10ms） | 轻（线程创建，<1ms） |
| 1000 连接内存 | ~5-10GB | ~256MB-1GB |

PostgreSQL 连接成本远高于 MySQL，这就是为什么 PG 生态有 PgBouncer 而 MySQL 生态在中小规模下很少提连接池。

### 当前方案是否需要连接池

**不需要。** 理由：

- HAProxy 是 TCP 透传（L4），不做连接复用，每个应用连接 1:1 映射到 PG 后端进程
- AI 助手场景总连接数估算：Dify ~30 + Nacos ~10 + 业务 ~20 = **~60 连接**
- PG 16 默认 `max_connections=100`，60 连接完全在承受范围内
- 应用框架（SQLAlchemy、HikariCP、Druid）自带**应用侧连接池**，复用已建好的连接

### 什么时候需要加 PgBouncer

| 总连接数 | 建议 |
|:---|:---|
| < 100 | 不需要，PG 默认配置够用 |
| 100-300 | 调大 `max_connections` 或加 PgBouncer |
| 300+ | 必须加 PgBouncer（微服务多实例场景） |

---

## 读写分离说明

### 当前方案行为

本方案**不支持自动读写分离**。HAProxy 是 TCP 层（L4）代理，不解析 SQL 语句。

- `:5432`（primary listen）→ 所有流量路由到当前 primary 节点
- `:5433`（replicas listen）→ 所有流量 roundrobin 分发到 replica 节点

**应用需要自己选择连哪个端口**。AI 助手项目建议统一连 `:5432`，所有读写都走 primary。两个 replica 的核心价值是**热备高可用**，而非分流。

### 如何实现自动读写分离

| 方案 | 原理 | 镜像大小 |
|:---|:---|:---|
| **Pgpool-II** | 解析 SQL，SELECT 路由 replica，写操作路由 primary | ~38M / ~70M |
| **应用层双数据源** | 配置两个连接池，代码标记读写 | 0 |

```mermaid
flowchart TB
    APP["应用（单一连接串）"] --> PG["Pgpool-II（SQL 解析）"]
    PG -->|"SELECT"| R["Replica (roundrobin)"]
    PG -->|"INSERT/UPDATE/DELETE/DDL"| M["Primary"]
```

### 方案对比与推荐

| | HAProxy（当前） | Pgpool-II | 应用层双数据源 |
|:---|:---|:---|:---|
| 读写分离 | 手动 | 自动 | 手动 |
| Failover 路由 | ✅ ~9s | ✅ | ❌ |
| 连接池 | ❌ | ✅ | 依赖框架 |
| SQL 兼容性 | 无限制 | 有坑 | 无限制 |
| 额外延迟 | <1ms | 2-5ms | 0 |

**推荐**：AI 助手项目保持 HAProxy 方案。不建议换 Pgpool-II（收益小、坑多）。如确需读写分离，优先应用层双数据源。
