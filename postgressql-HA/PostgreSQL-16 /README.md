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
