# PostgreSQL HA Cluster Chart

基于 Zalando Spilo（Patroni）+ HAProxy 的 PostgreSQL 高可用集群。

## 架构

```
                    ┌─────────────────────────────────┐
                    │         应用 / 业务服务          │
                    └──────────┬──────────┬───────────┘
                               │          │
                          写 :5432    读 :5433
                               │          │
                    ┌──────────▼──────────▼───────────┐
                    │     HAProxy (2 副本 HA)          │
                    │  httpchk /primary  → 路由写流量  │
                    │  httpchk /replica  → 路由读流量  │
                    │  健康检查间隔 3s, fall 3 = ~9s   │
                    └──────────┬──────────┬───────────┘
                               │          │
              ┌────────────────┼──────────┼────────────────┐
              │                │          │                │
    ┌─────────▼──┐   ┌────────▼───┐   ┌──▼───────────┐   │
    │  Spilo-0   │   │  Spilo-1   │   │  Spilo-2     │   │
    │  (Primary) │   │  (Replica) │   │  (Replica)   │   │
    │  PG 16     │   │  PG 16     │   │  PG 16       │   │
    │  Patroni   │   │  Patroni   │   │  Patroni     │   │
    └────────────┘   └────────────┘   └──────────────┘   │
              │                                           │
              └───────── ConfigMap DCS (leader election) ─┘
```

## 组件说明

| 组件 | 镜像 | 大小 | 作用 |
|:---|:---|:---|:---|
| Spilo | `ghcr.io/zalando/spilo-16:3.3-p1` | ~1.1G | PostgreSQL 16 + Patroni 3.3.2，自动主从切换 |
| HAProxy | `haproxy:2.9-alpine` | ~30M | TCP 路由代理，通过 Patroni REST API 探测主从角色 |

## 工作原理

1. **Patroni** 运行在每个 Spilo Pod 中，通过 K8s ConfigMap 做分布式锁（leader election）
2. **Patroni REST API**（:8008）暴露节点角色：`GET /primary` 返回 200 表示主库，`GET /replica` 返回 200 表示从库
3. **HAProxy** 每 3s 向每个 Pod 的 8008 端口发 HTTP 健康检查，自动将写流量路由到 primary、读流量负载均衡到 replica
4. **Failover**：primary 不可用 → Patroni TTL(30s) 过期 → replica 竞选为新 primary → HAProxy ~9s 内感知并切换路由

## Service 清单

| Service 名称 | 端口 | 用途 |
|:---|:---|:---|
| `<release>-postgresql-ha-haproxy` | 5432(写), 5433(读), 8404(stats) | **应用连接入口** |
| `<release>-postgresql-ha-primary` | 5432 | 直连主库（label selector 备用） |
| `<release>-postgresql-ha-replica` | 5432 | 直连从库（label selector 备用） |
| `<release>-postgresql-ha-headless` | 5432 | StatefulSet 内部 DNS |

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

### 卸载

```bash
helm uninstall pg -n ai

# 1清理残留（重要！）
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
# 浏览器访问 http://localhost:8404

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

## 配置参数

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
| `persistence.size` | `100Gi` | 数据卷大小 |
| `persistence.storageClass` | `""` | 存储类（空=默认 SC） |
| `haproxy.replicas` | 2 | HAProxy 副本数 |
| `haproxy.image.repository` | `haproxy` | HAProxy 镜像 |
| `haproxy.image.tag` | `2.9-alpine` | HAProxy 版本 |

## Failover 行为

| 场景 | 恢复时间 | 说明 |
|:---|:---|:---|
| Primary Pod 重启（同节点） | ~15s | Pod 重建后 Patroni 恢复 leader 身份，无切换 |
| Primary 节点故障（NFS 存储） | 30-40s | TTL 过期 + election + HAProxy 感知 |
| Primary 节点故障（local-path） | 30-40s | 同上，Pod 无法重建触发真实 failover |

## 注意事项

- **NFS/RWX 存储**下 Pod 可在任意节点重建并恢复 leader 身份，可能不触发 failover
- **local-path/RWO 存储**绑定节点，节点故障时 Pod 无法重建，Patroni 正常选举新 leader
- HAProxy stats 页面（:8404）默认无认证，生产环境建议在 ConfigMap 中加 `stats auth admin:<password>`
- 本 chart 不含连接池（PgBouncer），如需连接池化请在 HAProxy 前加 PgBouncer 或在应用层配置连接池参数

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
- 三星 AI 助手总连接数估算：Dify ~30 + Nacos ~10 + 业务 ~20 = **~60 连接**
- PG 16 默认 `max_connections=100`，60 连接完全在承受范围内
- 应用框架（SQLAlchemy、HikariCP、Druid）自带**应用侧连接池**，复用已建好的连接，避免反复建连/断开

### 什么时候需要加 PgBouncer

| 总连接数 | 建议 |
|:---|:---|
| < 100 | 不需要，PG 默认配置够用 |
| 100-300 | 调大 `max_connections` 或加 PgBouncer |
| 300+ | 必须加 PgBouncer（微服务多实例场景） |

如果后续业务扩展导致连接数超 100，可在 HAProxy 和 PG 之间加一层 PgBouncer（`transaction` 模式，200 应用连接复用 20 后端连接），chart 里加一个 Deployment 即可。

## 读写分离说明

### 当前方案行为

本方案**不支持自动读写分离**。HAProxy 是 TCP 层（L4）代理，不解析 SQL 语句，无法判断一条 SQL 是读还是写。

- `:5432`（primary listen）→ 所有流量路由到当前 primary 节点
- `:5433`（replicas listen）→ 所有流量 roundrobin 分发到 replica 节点

**应用需要自己选择连哪个端口**。对于三星 AI 助手项目，建议统一连 `:5432`，所有读写都走 primary。两个 replica 的核心价值是**热备高可用**（primary 挂了秒级接管），而非分流。

### 如何实现自动读写分离

如果未来需要自动识别 `SELECT` 走从库、`INSERT/UPDATE/DELETE` 走主库，需要换用 **SQL 解析层代理**：

| 方案 | 原理 | 镜像大小 |
|:---|:---|:---|
| **Pgpool-II** | 解析 SQL 语句，SELECT 路由到 replica，写操作路由到 primary | ~38M (Alpine) / ~70M (Bitnami) |
| **应用层双数据源** | Spring/Django/SQLAlchemy 配置两个连接池，代码标记读写 | 0（无额外组件） |

#### Pgpool-II 自动读写分离架构

```
应用（单一连接串）
    │
    ▼ port 5432
Pgpool-II（SQL 解析）
    │
    ├── SELECT → replica (roundrobin)
    └── INSERT/UPDATE/DELETE/DDL → primary
    │
    ▼
Spilo-0 (Primary) / Spilo-1,2 (Replica)
```

### 方案优缺点对比

| | HAProxy（当前方案） | Pgpool-II（自动读写分离） | 应用层双数据源 |
|:---|:---|:---|:---|
| **读写分离** | 手动（应用选端口） | 自动（SQL 解析） | 手动（代码标注） |
| **Failover 路由** | ✅ httpchk Patroni API, ~9s | ✅ 内置健康检查 | ❌ 依赖 K8s Service |
| **连接池** | ❌ 无（需额外加 PgBouncer） | ✅ 内置 | 依赖应用框架 |
| **镜像大小** | ~30M | ~38-70M | 0 |
| **配置复杂度** | 低（haproxy.cfg 20行） | 高（backend 列表/权重/lb_mode/事务规则） |中（改应用配置） |
| **SQL 兼容性** | 无限制（TCP 透传） | 有坑（事务内 SELECT 必须走 primary、prepared statements、函数调用） | 无限制 |
| **额外延迟** | <1ms（TCP 转发） | 2-5ms（SQL 解析开销） | 0 |
| **适用场景** | 高可用 + 低复杂度 | 读多写少、需要自动分流 | 应用可控、不想加中间件 |

### 推荐

对于三星 AI 助手项目（Dify + Nacos + 业务服务）：

- **当前 HAProxy 方案足够**：业务 QPS 不高，单 primary 读写无压力
- **不建议换 Pgpool-II**：收益小（省的只是 replica 的读分流），坑多（SQL 解析兼容性、事务内行为、配置复杂）
- 如果后续确实需要读写分离：优先考虑**应用层双数据源**（Dify 加 `SQLALCHEMY_POOL_PRE_PING=true` + 配读写两个 DSN），比加 Pgpool-II 更可控

## 文件结构

```
postgresql-ha/
├── Chart.yaml
├── README.md
├── values.yaml
└── templates/
    ├── _helpers.tpl
    ├── rbac.yaml                   # ServiceAccount + RBAC（Patroni 需要 patch pod/configmap）
    ├── secret.yaml                 # 密码 Secret
    ├── statefulset.yaml            # Spilo StatefulSet（3 副本）
    ├── svc-headless.yaml           # Headless Service（内部 DNS）
    ├── svc-primary.yaml            # Label selector 直连 primary/replica（备用）
    ├── svc.yaml                    # 通用 Service
    ├── haproxy-configmap.yaml      # HAProxy 配置（后端列表 + httpchk）
    ├── haproxy-deployment.yaml     # HAProxy Deployment（2 副本）
    └── haproxy-svc.yaml            # HAProxy Service（对外入口）
```
