# MongoDB Sharded 集群架构说明

> 文档对应部署：`mongo-shard`  
> 命名空间：`ai`  
> 生成时间：2026-08-20

## 1. 集群概览

当前 MongoDB Sharded 集群由以下组件组成：

| 组件 | 当前副本数 | 作用 |
|---|---:|---|
| Config Server | 3 | 保存分片集群元数据、Chunk 路由和拓扑信息 |
| Mongos | 2 | 应用访问入口，负责请求路由 |
| Shard 0 数据节点 | 3 | 保存一部分业务数据，组成一个副本集 |
| Shard 1 数据节点 | 3 | 保存另一部分业务数据，组成一个副本集 |

当前 Pod 状态应通过以下命令确认：

```bash
kubectl get pods -n ai -l app.kubernetes.io/instance=mongo-shard -o wide
```

正常状态应为所有 Pod `1/1 Running`。

## 2. 逻辑架构

```text
                         +-----------------------------+
                         | Config Server Replica Set  |
                         |                             |
                         | configsvr-0                 |
                         | configsvr-1                 |
                         | configsvr-2                 |
                         |                             |
                         | 保存集群元数据和路由信息     |
                         +--------------+--------------+
                                        |
                                        | 查询分片路由
                                        |
+----------------+       +-------------v--------------+
| 业务应用       |------>| Mongos 路由层              |
|                |       | mongos-1                   |
| 连接 27017     |       | mongos-2                   |
+----------------+       +-------------+--------------+
                                        |
                         +--------------+--------------+
                         |                             |
               +---------v---------+         +---------v---------+
               | Shard 0 副本集     |         | Shard 1 副本集     |
               | data-0            |         | data-0            |
               | data-1            |         | data-1            |
               | data-2            |         | data-2            |
               +-------------------+         +-------------------+
```

应用访问路径：

```text
应用
  -> Mongos Service:27017
  -> Mongos 查询 Config Server 获取路由信息
  -> 请求被转发到 Shard 0 或 Shard 1
```

应用不应直接连接 Config Server 或任意 Shard 数据节点。

## 3. Config Server

Config Server 不主要保存业务数据，而是保存分片集群的控制信息，包括：

- 数据库和集合的分片配置；
- Chunk 所属的 Shard；
- Chunk 迁移信息；
- Shard 副本集和集群拓扑；
- Mongos 使用的路由元数据。

当前 Pod 名称：

```text
mongo-shard-mongodb-sharded-configsvr-0
mongo-shard-mongodb-sharded-configsvr-1
mongo-shard-mongodb-sharded-configsvr-2
```

Config Server 使用 StatefulSet 和持久化存储。生产环境建议保持 3 个节点，以保证副本集多数派和故障容忍能力。

## 4. Mongos 路由层

Mongos 是应用访问 MongoDB Sharded 集群的统一入口，负责：

- 接收应用的 MongoDB 请求；
- 向 Config Server 查询最新路由元数据；
- 根据分片键将读写请求转发给正确的 Shard；
- 处理跨 Shard 查询并合并结果；
- 对外隐藏 Shard 的具体节点信息。

当前有 2 个 Mongos Pod：

```text
mongo-shard-mongodb-sharded-mongos-845b9b546d-8qrm2
mongo-shard-mongodb-sharded-mongos-845b9b546d-lpd2h
```

应用应访问 Mongos Service，不要固定某一个 Mongos Pod 名称或 Pod IP。

## 5. Shard 数据分片

### Shard 0

```text
mongo-shard-mongodb-sharded-shard0-data-0
mongo-shard-mongodb-sharded-shard0-data-1
mongo-shard-mongodb-sharded-shard0-data-2
```

Shard 0 保存按照分片规则分配到该分片的一部分业务数据，3 个数据节点组成一个副本集。

### Shard 1

```text
mongo-shard-mongodb-sharded-shard1-data-0
mongo-shard-mongodb-sharded-shard1-data-1
mongo-shard-mongodb-sharded-shard1-data-2
```

Shard 1 保存另一部分业务数据，3 个数据节点组成另一个副本集。

分片并不等同于简单的数据库主从复制：

- Shard 0 和 Shard 1 负责保存不同的数据范围；
- 每个 Shard 内部的 3 个节点负责副本和高可用；
- Mongos 根据分片键把数据路由到对应的 Shard。

## 6. Kubernetes Service

当前有两个 Service：

### 6.1 Mongos NodePort Service

```text
名称：mongo-shard-mongodb-sharded
类型：NodePort
集群端口：27017
NodePort：30027
```

Selector：

```text
app.kubernetes.io/component=mongos
app.kubernetes.io/instance=mongo-shard
app.kubernetes.io/name=mongodb-sharded
```

该 Service 只选择 Mongos Pod，不会直接转发到 Config Server 或 Shard 数据节点。

查看 Endpoints：

```bash
kubectl get endpoints -n ai mongo-shard-mongodb-sharded
```

当前集群内访问地址：

```text
mongo-shard-mongodb-sharded:27017
```

完整 DNS 地址：

```text
mongo-shard-mongodb-sharded.ai.svc.cluster.local:27017
```

集群外访问地址：

```text
<任意Kubernetes节点IP>:30027
```

例如：

```text
192.168.104.175:30027
192.168.104.174:30027
192.168.104.170:30027
192.168.104.172:30027
```

### 6.2 Mongos Headless Service

```text
名称：mongo-shard-mongodb-sharded-headless
类型：Headless Service
ClusterIP：None
端口：27017
```

该 Service 主要用于：

- Mongos Pod 的 DNS 发现；
- 集群内部节点发现；
- 通过 DNS 返回多个 Mongos Pod 地址。

一般业务应用不需要直接使用 Headless Service，优先使用普通的 Mongos Service：

```text
mongo-shard-mongodb-sharded:27017
```

## 7. 应用连接方式

### 7.1 集群内应用

同一 `ai` 命名空间内：

```text
mongodb://<用户名>:<密码>@mongo-shard-mongodb-sharded:27017/<数据库名>?authSource=admin
```

跨命名空间：

```text
mongodb://<用户名>:<密码>@mongo-shard-mongodb-sharded.ai.svc.cluster.local:27017/<数据库名>?authSource=admin
```

### 7.2 集群外应用

通过 NodePort 访问：

```text
mongodb://<用户名>:<密码>@192.168.104.175:30027/<数据库名>?authSource=admin
```

如果客户端支持多个地址，建议配置多个 Kubernetes 节点 IP：

```text
192.168.104.175:30027,192.168.104.174:30027,192.168.104.170:30027
```

具体连接串参数以客户端驱动和认证配置为准。

## 8. 常用检查命令

查看所有 MongoDB Sharded Pod：

```bash
kubectl get pods -n ai -l app.kubernetes.io/instance=mongo-shard -o wide
```

查看 Service：

```bash
kubectl get svc -n ai | grep mongo-shard
```

查看 Mongos Endpoints：

```bash
kubectl get endpoints -n ai mongo-shard-mongodb-sharded
```

查看 Mongos 日志：

```bash
kubectl logs -n ai -l app.kubernetes.io/component=mongos --tail=100
```

查看 Config Server 日志：

```bash
kubectl logs -n ai mongo-shard-mongodb-sharded-configsvr-0 --tail=100
```

查看 Shard 节点日志：

```bash
kubectl logs -n ai mongo-shard-mongodb-sharded-shard0-data-0 --tail=100
kubectl logs -n ai mongo-shard-mongodb-sharded-shard1-data-0 --tail=100
```

查看 PVC：

```bash
kubectl get pvc -n ai -l app.kubernetes.io/instance=mongo-shard
```

查看 Helm 配置：

```bash
helm get values mongo-shard -n ai -a
```

## 9. 故障判断

### Pod 为 `0/1 Running`

表示容器已启动，但尚未通过 readinessProbe。先查看：

```bash
kubectl describe pod -n ai <Pod名称>
kubectl logs -n ai <Pod名称> --tail=200
```

### Service 没有 Endpoints

检查 Pod 是否 Ready 以及标签是否匹配：

```bash
kubectl get endpoints -n ai mongo-shard-mongodb-sharded
kubectl get pods -n ai --show-labels | grep mongos
```

### 应用不能连接

按以下顺序检查：

1. Mongos Pod 是否为 `1/1 Running`；
2. `mongo-shard-mongodb-sharded` 是否存在 Endpoints；
3. 集群内 DNS 是否能解析 Service；
4. 集群外 NodePort `30027` 是否被防火墙放行；
5. 用户名、密码和 `authSource=admin` 是否正确；
6. Config Server 和各 Shard 副本集是否正常。

## 10. 重要注意事项

- 应用统一连接 `mongo-shard-mongodb-sharded:27017`，不要连接 Pod IP；
- 不要直接连接 Config Server；
- 不要直接连接 `shard0-data-*` 或 `shard1-data-*`；
- 不要把具体 Mongos Pod 名称写死到应用配置；
- MongoDB 认证密码不应硬编码在应用镜像或公开文档中，建议使用 Kubernetes Secret；
- 修改 Helm Chart 的本地文件不会自动影响已部署资源，修改后必须执行 `helm upgrade`；
- 调整副本数、存储大小或镜像版本前，应先确认 PVC、数据备份和滚动升级策略。
