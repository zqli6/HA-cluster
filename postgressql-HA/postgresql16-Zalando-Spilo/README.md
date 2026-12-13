# PostgreSQL HA Cluster Chart

基于 Zalando Spilo（Patroni）+ HAProxy 的 PostgreSQL 高可用集群，1 primary + 2 replica，自动 failover。

## 文档导航

| 文档 | 内容 |
|:---|:---|
| [架构设计](架构设计.md) | 架构设计、组件原理、工作机制、读写分离、连接池 |
| [部署与运维](部署与运维.md) | 部署步骤、参数详解、日常运维命令、文件结构 |
| [Dify 连接数调优](Dify连接数调优.md) | Dify 连接池预算 + `max_connections` 调整的正确姿势 |
| [连接数故障复盘](连接数故障复盘.md) | 连接数故障修复实录、DCS 残留导致 `(uninitialized)` 的踩坑记录 |

## 快速开始

```bash
# 1. 镜像准备（每个节点都要 load）
docker load -i spilo-16-3.3-p1.tar
docker load -i haproxy-2.9-alpine.tar

# 2. 部署（资源名前缀由 fullnameOverride 固定为 postgres，与 release 名无关）
kubectl create ns ai
DNS_IP=$(kubectl -n kube-system get svc kube-dns -o jsonpath='{.spec.clusterIP}')
helm upgrade --install postgres ./ -n ai --set haproxy.dnsResolver.nameserver="${DNS_IP}"

# 也可以用仓库里的便捷脚本
./startup.sh
```

> `haproxy.dnsResolver.nameserver` 必须填 kube-dns 的 ClusterIP，chart 无法自动获取。不填也能起，但 HAProxy 不会持续重解析后端 Pod DNS，Pod 重建后主库入口可能一直 `MAINT`。

## 验证

```bash
# 3 个 Spilo + 2 个 HAProxy 全 Running
kubectl get pod -n ai -l 'app.kubernetes.io/name=postgresql-ha'

# 一主两从
kubectl exec -n ai postgres-0 -- curl -s http://localhost:8008/cluster

# 业务库（databaseInit Hook Job 创建）
kubectl exec -n ai postgres-0 -- psql -U postgres -tAc "SELECT datname FROM pg_database WHERE datname IN ('dify','dify_plugin','onlyoffice');"

# 集群外写入入口（NodePort 30432 → HAProxy primary）
PGPASSWORD=<password> psql -h <任意节点IP> -p 30432 -U postgres -d dify -c "SELECT 1"
```

资源名由 `fullnameOverride` 决定，默认固定为 `postgres`：`postgres-0..2` / `postgres-haproxy` / `postgres-config`，与 release 名无关。若置空 `fullnameOverride`，则按 release 名生成（如 release=`pg` 时为 `pg-postgresql-ha-0..2`）。注意固定前缀意味着同一 namespace 只能装一个 release；已有数据的环境不要在升级时改这一项，否则会当成新集群重建。详见 [部署与运维.md](部署与运维.md) 安装一节。

如不需要集群外入口：

```yaml
service:
  nodePort:
    enabled: false
```

## 应用连接

```
# 写（主库）
host=postgres-haproxy port=5432 user=postgres password=<password> dbname=<db>

# 读（从库，roundrobin）
host=postgres-haproxy port=5433 user=postgres password=<password> dbname=<db>
```

（release 名不是 `postgres` 时替换前缀。）

## 组件概览

| 组件 | 镜像 | 作用 |
|:---|:---|:---|
| Spilo | `ghcr.io/zalando/spilo-16:3.3-p1` | PostgreSQL 16 + Patroni，自动主从切换 |
| HAProxy | `haproxy:2.9-alpine` | TCP 路由代理，通过 Patroni API 探测主从 |

## 默认开启的运维能力

| 能力 | 说明 |
|:---|:---|
| 探针可调 | startup 容忍 90 次（约 15 分钟），应对首次全量同步慢 |
| HAProxy DNS 重解析 | 后端用 FQDN + resolvers，Pod 换 IP 后自动恢复 |
| 网络策略 | 只限端口、不限来源，不影响 Dify / Patroni / 复制流量 |
| 驱逐保护 | PostgreSQL、HAProxy 各一个 PDB（maxUnavailable=1） |
| 集群外入口 | NodePort 30432 直连 HAProxy primary |
| 业务库初始化 | Helm 安装/升级后幂等创建 dify、dify_plugin、onlyoffice |
