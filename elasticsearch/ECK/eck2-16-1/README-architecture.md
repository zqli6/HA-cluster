# ECK Elasticsearch 架构原理

## 什么是 ECK

ECK（Elastic Cloud on Kubernetes）是 Elastic 官方的 Kubernetes Operator，通过 CRD 声明式管理 Elasticsearch 集群的全生命周期：部署、扩缩容、升级、证书管理、密码管理等。

```mermaid
graph TD
    CR["ES CR (CRD)"] -->|watches/reconcile| OP["ECK Operator"]
    OP -->|creates/manages| M0
    OP -->|creates/manages| D0

    subgraph K8s["Kubernetes Cluster"]
        subgraph ES["Elasticsearch Cluster"]
            M0["Master-0"] 
            M1["Master-1"]
            M2["Master-2"]
            D0["Data-0"]
            D1["Data-1"]
            D2["Data-2"]
        end
    end
```

## ES 节点角色

Elasticsearch 节点通过 `node.roles` 配置承担不同职责：

| 角色 | 职责 | 资源特点 |
|------|------|----------|
| master | 集群状态管理、索引创建删除、分片分配决策 | 低 CPU/内存，低存储 |
| data | 存储数据、执行 CRUD、搜索聚合 | 高 CPU/内存，大存储 |
| ingest | 数据预处理管道（pipeline） | 中等 CPU |
| coordinating | 请求路由、结果聚合（不存数据） | 中等 CPU/内存 |
| ml | 机器学习任务 | 高 CPU |
| transform | 数据转换任务 | 中等 CPU |

## 架构模式

### 模式一：全角色节点（Data Only）

每个节点同时承担 master + data + ingest 所有角色。

```mermaid
graph LR
    subgraph cluster["全角色集群"]
        N0["Node-0\nmaster+data+ingest"]
        N1["Node-1\nmaster+data+ingest"]
        N2["Node-2\nmaster+data+ingest"]
    end
    N0 --- N1
    N1 --- N2
    N2 --- N0
```

特点：
- 部署简单，资源利用率高
- master 选举与数据操作共享资源，高负载时可能影响集群稳定性
- 适合数据量 < 50GB、QPS < 500 的场景

### 模式二：Master + Data 分离

master 节点专职管理集群状态，data 节点专职存储和检索。

```mermaid
graph TB
    subgraph master["管理层"]
        M0["Master-0"]
        M1["Master-1"]
        M2["Master-2"]
    end
    subgraph data["存储层"]
        D0["Data-0"]
        D1["Data-1"]
        D2["Data-2"]
    end
    M0 --- M1
    M1 --- M2
    M2 --- M0
    M0 --> D0
    M1 --> D1
    M2 --> D2
```

特点：
- master 不受数据操作干扰，集群管理更稳定
- data 节点可以独立扩缩容
- 适合数据量 50GB ~ 1TB、QPS 500 ~ 5000 的场景

### 模式三：Master + Data + Coordinating（大规模）

增加独立的协调节点，负责请求路由和结果聚合。

```mermaid
graph TB
    Client["客户端"]
    Client --> C0
    Client --> C1

    subgraph coord["路由层"]
        C0["Coordinating-0"]
        C1["Coordinating-1"]
    end

    subgraph master["管理层"]
        M0["Master-0"]
        M1["Master-1"]
        M2["Master-2"]
    end

    subgraph data["存储层"]
        D0["Data-0"]
        D1["Data-1"]
        D2["Data-2"]
        DN["Data-N ..."]
    end

    C0 --> D0
    C0 --> D1
    C1 --> D2
    C1 --> DN
    M0 --- M1
    M1 --- M2
```

特点：
- 协调节点承担聚合压力，data 节点专注 IO
- 适合数据量 > 1TB、高并发聚合查询场景
- data 节点可扩展到几十个

## 规模选型建议

| 规模 | 数据量 | 日增量 | QPS | 推荐模式 | 节点数 |
|------|--------|--------|-----|----------|--------|
| 小型（测试/开发） | < 10GB | < 1GB | < 100 | 全角色 3 节点 | 3 |
| 中小型（轻量生产） | 10~50GB | 1~5GB | 100~500 | 全角色 3 节点 | 3 |
| 中型（生产） | 50GB~500GB | 5~20GB | 500~3000 | Master 3 + Data 3~6 | 6~9 |
| 大型（高负载生产） | 500GB~5TB | 20~100GB | 3000~10000 | Master 3 + Data 6~20 + Coord 2~3 | 11~26 |
| 超大型 | > 5TB | > 100GB | > 10000 | Master 3 + Data 20+ + Coord 3+ | 26+ |

## 关键配置项说明

### JVM Heap

- 设置为物理内存的 **50%**，但不超过 **31GB**（超过后 JVM 压缩指针失效）
- 剩余 50% 留给 OS 文件缓存（Lucene 依赖 page cache）
- 示例：8GB 内存的 data 节点 → `-Xms4g -Xmx4g`

### 分片策略

- 单个分片大小建议 10~50GB
- 分片数 = 数据总量 / 单分片大小
- 每个节点承载的分片数不超过 20 个/GB heap
- 副本数生产至少 1（保证高可用）

### node.store.allow_mmap

- `true`（默认）：使用 mmap 映射文件，性能最优
- `false`：使用 NIO，适合容器环境内存受限或 `vm.max_map_count` 无法调整的场景
- 生产环境建议宿主机设置 `sysctl vm.max_map_count=262144` 后使用默认值

### Master 选举

- master 节点必须为 **奇数**（3、5），避免脑裂
- 3 个 master 允许 1 个故障，5 个允许 2 个故障
- 绝大多数场景 3 个 master 足够

## ECK Operator 工作原理

1. 用户提交 Elasticsearch CR（自定义资源）
2. Operator 监听 CR 变化，计算期望状态与实际状态的差异
3. 自动执行：
   - 创建 StatefulSet、Service、Secret（证书+密码）
   - 滚动升级（逐个重启节点，确保 green 后再处理下一个）
   - 扩缩容（调整 StatefulSet replicas）
   - 证书轮转（自动续期 transport/http 证书）
   - 配置变更检测与热加载

## 数据流向

```mermaid
sequenceDiagram
    participant Client as 客户端
    participant Coord as Coordinating Node
    participant Primary as Primary Shard
    participant Replica as Replica Shard

    Client->>Coord: 请求(写入/搜索)
    Coord->>Primary: 路由到Primary Shard
    Primary->>Primary: 执行写入/搜索
    Primary->>Replica: 复制到副本
    Replica-->>Primary: ACK
    Primary-->>Coord: 返回结果
    Coord-->>Client: 响应
```

## 高可用机制

| 机制 | 说明 |
|------|------|
| 副本分片 | 每个 primary shard 至少 1 个 replica，分布在不同节点 |
| Master 选举 | 3 master 容忍 1 故障，自动选主 |
| Pod Anti-Affinity | ECK 默认配置，同角色 Pod 不调度到同一宿主机 |
| PVC 持久化 | 数据存储在 PVC，Pod 重建后数据不丢失 |
| 滚动升级 | 逐个节点升级，保持集群 green |
