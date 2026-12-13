# PostgreSQL HA Cluster Chart

基于 Zalando Spilo（Patroni）+ HAProxy 的 PostgreSQL 高可用集群。

## 文档导航

| 文档 | 内容 |
|:---|:---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | 架构设计、组件原理、工作机制、读写分离、连接池 |
| [DEPLOYMENT.md](DEPLOYMENT.md) | 部署步骤、配置参数、性能调优、规模参考 |

## 快速开始

```bash
# 1. 镜像准备（每个节点）
docker load -i spilo-16-3.3-p1.tar
docker load -i haproxy-2.9-alpine.tar

# 2. 部署
kubectl create ns ai
helm install pg ./postgresql-ha -n ai

# 3. 验证
kubectl get pod -n ai -l 'app.kubernetes.io/name=postgresql-ha'
```

## 应用连接

```
# 写（主库）
host=pg-postgresql-ha-haproxy port=5432 user=postgres password=<password> dbname=<db>

# 读（从库）
host=pg-postgresql-ha-haproxy port=5433 user=postgres password=<password> dbname=<db>
```

## 组件概览

| 组件 | 镜像 | 作用 |
|:---|:---|:---|
| Spilo | `ghcr.io/zalando/spilo-16:3.3-p1` | PostgreSQL 16 + Patroni，自动主从切换 |
| HAProxy | `haproxy:2.9-alpine` | TCP 路由代理，通过 Patroni API 探测主从 |
