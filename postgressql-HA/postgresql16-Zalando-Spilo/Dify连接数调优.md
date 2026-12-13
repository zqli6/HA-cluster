# Dify PostgreSQL 连接数调优指南

## 概述

本文档说明如何为 Dify 1.14.2 + PostgreSQL HA (Spilo) 配置合理的数据库连接数，避免 `too many clients already` 和 `server closed the connection unexpectedly` 错误。

---

## 一、问题背景

### 典型错误信息

```
psycopg2.OperationalError: FATAL: sorry, too many clients already
psycopg2.OperationalError: server closed the connection unexpectedly
        This probably means the server terminated abnormally
        before or while processing the request.
```

### 根本原因

1. **PostgreSQL 侧**：`max_connections` 默认按内存自动计算（4Gi 内存约 100~136 个连接）
2. **Dify 侧**：每个 Pod 默认 `SQLALCHEMY_POOL_SIZE=30` + `SQLALCHEMY_MAX_OVERFLOW=10` = 40 个连接
3. **连接数爆炸**：api(2 副本) + worker(2 副本) + pluginDaemon(2 副本) = 6 个 Pod × 40 = **240 个连接** > PostgreSQL 上限

---

## 二、连接数预算规划

### 2.1 PostgreSQL 可用连接数

**Spilo 默认计算公式**：
```
max_connections = min(max(100, int(memory_mb / 30)), 1000)
```

| 内存限制 | 计算值 | 实际可用（扣除系统保留） |
|---------|--------|------------------------|
| 4Gi     | 136    | ~125                   |
| 6Gi     | 204    | ~190                   |
| 8Gi     | 273    | ~260                   |
| 16Gi    | 546    | ~530                   |

**系统保留连接**：
- superuser: 3 个（PostgreSQL 保留）
- replication: 每个 replica 占 1 个（3 副本 = 3 个）
- patroni 健康检查: 1~2 个
- 运维/监控: 预留 3~5 个

### 2.2 Dify 组件连接需求

#### Dify 1.14.2 默认值（来自源码 `api/configs/middleware/__init__.py`）

| 环境变量 | 默认值 | 说明 |
|---------|--------|------|
| `SQLALCHEMY_POOL_SIZE` | 30 | 每个进程的常驻连接池大小 |
| `SQLALCHEMY_MAX_OVERFLOW` | 10 | 高峰时可额外创建的临时连接数 |
| `SQLALCHEMY_POOL_RECYCLE` | 3600 | 连接回收时间（秒），防止长时间 idle 被断开 |
| `SQLALCHEMY_POOL_PRE_PING` | false | 使用前是否先验证连接有效性 |
| `SQLALCHEMY_POOL_USE_LIFO` | false | 是否优先复用最近使用的连接 |
| `SQLALCHEMY_POOL_TIMEOUT` | 30 | 等待连接超时时间（秒） |

**每个 Pod 最大连接数** = `pool_size` + `max_overflow` = 30 + 10 = **40**

#### 默认部署配置下的连接数

| 组件 | 副本数 | 每 Pod 最大连接 | 总连接数 |
|------|--------|----------------|----------|
| api | 2 | 40 | 80 |
| worker | 2 | 40 | 80 |
| pluginDaemon | 2 | 40 | 80 |
| **合计** | 6 | - | **240** |

**结论**：6Gi PostgreSQL（约 190 可用连接）无法支撑默认配置（240 连接）。

### 2.3 推荐配置（按规模）

#### 小规模（≤500 人，4~6Gi PostgreSQL，max_connections=300）

| 组件 | pool_size | max_overflow | 每 Pod 最大 | 副本 | 总连接 |
|------|-----------|-------------|------------|------|--------|
| api | 15 | 10 | 25 | 2 | 50 |
| worker | 15 | 10 | 25 | 2 | 50 |
| pluginDaemon | 10 | 5 | 15 | 2 | 30 |
| **小计** | - | - | - | 6 | **130** |
| PostgreSQL 保留 | - | - | - | - | 10 |
| **余量** | - | - | - | - | **160/300** |

#### 中等规模（500~2000 人，6~8Gi PostgreSQL，max_connections=300）

| 组件 | pool_size | max_overflow | 每 Pod 最大 | 副本 | 总连接 |
|------|-----------|-------------|------------|------|--------|
| api | 20 | 10 | 30 | 2 | 60 |
| worker | 20 | 10 | 30 | 2 | 60 |
| pluginDaemon | 10 | 5 | 15 | 2 | 30 |
| **小计** | - | - | - | 6 | **150** |
| PostgreSQL 保留 | - | - | - | - | 10 |
| **余量** | - | - | - | - | **140/300** |

#### 大规模（>2000 人，8Gi+ PostgreSQL，max_connections=400+）

| 组件 | pool_size | max_overflow | 每 Pod 最大 | 副本 | 总连接 |
|------|-----------|-------------|------------|------|--------|
| api | 25 | 15 | 40 | 3 | 120 |
| worker | 25 | 15 | 40 | 3 | 120 |
| pluginDaemon | 15 | 10 | 25 | 2 | 50 |
| **小计** | - | - | - | 8 | **290** |
| PostgreSQL 保留 | - | - | - | - | 10 |
| **余量** | - | - | - | - | **100/400** |

---

## 三、PostgreSQL 侧配置

### 3.1 先确认当前生效值（必做）

```bash
# 1. 找到 leader（REST API 视角最权威）
kubectl exec -n ai postgres-0 -- curl -s http://localhost:8008/cluster

# 2. 看 PostgreSQL 实际生效值
kubectl exec -n ai <leader-pod> -- psql -U postgres -tAc "SHOW max_connections;"

# 3. 看 DCS 里记录的值（在 ConfigMap 的 annotation 里，data 为空是正常的）
kubectl get cm -n ai postgres-config -o yaml | grep -o '"max_connections":[0-9]*'
```

三者不一致时，**以 DCS + 重启后的 `SHOW` 为准**，不要以 values.yaml 为准。

### 3.2 改 DCS（已运行集群唯一可靠的方式）

**方式 A：REST API PATCH（合并语义，只改这一项；必须打到 leader）**

```bash
kubectl exec -n ai <leader-pod> -- curl -s -XPATCH \
  -d '{"postgresql":{"parameters":{"max_connections":"300"}}}' \
  http://localhost:8008/config

kubectl get cm -n ai postgres-config -o yaml | grep -o '"max_connections":[0-9]*'
```

**方式 B：patronictl 交互式编辑**

```bash
kubectl exec -it -n ai <leader-pod> -- patronictl edit-config postgres
```

在编辑器里改 `postgresql.parameters.max_connections`，保存退出即可（保留其他已有参数）。

**重启生效（副本先行、主库最后）**

```bash
# 副本先重启，等 30~60 秒验证
kubectl exec -n ai postgres-1 -- curl -s -XPOST http://localhost:8008/restart
kubectl exec -n ai postgres-1 -- psql -U postgres -tAc "SHOW max_connections;"

# leader 最后重启（写中断 10~30 秒，选业务低峰）
kubectl exec -n ai <leader-pod> -- curl -s -XPOST http://localhost:8008/restart
kubectl exec -n ai <leader-pod> -- psql -U postgres -tAc "SHOW max_connections;"
```

要点：

- `max_connections` **必须重启才生效**，`SHOW` 没变时先看 `patronictl list` 是否显示 `Pending restart: max_connections: 100->300`——显示即代表配置已改、等重启
- `POST /restart` 重启的是容器里的 PostgreSQL 进程，不是 Pod，所以 `kubectl get pod` 的 `RESTARTS` 列不变是正常的
- `patronictl restart` 偶发「提示成功但 Pod 无动静」（DCS 有残留时），此时用 REST `/restart` 更可靠
- 若 `patronictl list` 显示 `(uninitialized)`、`edit-config` 报 `config key does not exist`，是**残留 DCS ConfigMap**（锁里记着旧 Pod 名），先 `kubectl delete cm -n ai -l cluster-name=postgres` 再重装。完整排查过程见 [连接数故障复盘.md](连接数故障复盘.md)

**验证生效**：

```bash
kubectl exec -n ai <leader-pod> -- psql -U postgres -c "SHOW max_connections;"

# 当前连接数 + 各组件占用
kubectl exec -n ai <leader-pod> -- psql -U postgres -c "
SELECT usename, application_name, state, count(*)
FROM pg_stat_activity
WHERE usename != 'replicator'
GROUP BY usename, application_name, state
ORDER BY count(*) DESC;"
```

### 3.3 为什么不能只改 values.yaml

`values.yaml` 里的 `postgresql.parameters` 是通过 `SPILO_CONFIGURATION` 的 `bootstrap.dcs` 段注入的，**只在新集群首次 bootstrap 时参与初始化**；而 `max_connections` 恰恰是 Spilo `configure_spilo.py` 会按内存重算的参数之一：

```python
max_connections = min(max(100, int(os_memory_mb / 30)), 1000)
```

实测结论（4Gi 全新集群）：在 values 里写 `max_connections: 300`，部署完成后 `SHOW max_connections` 仍是 **100**。所以：

- values 里的值只能算「期望值 / 记录」，**不能当作生效保证**
- 每次部署或重建后都要执行 3.1 的验证
- 不一致就按 3.2 改 DCS，然后重启
- 本 chart 在 `values.yaml` 里保留 `max_connections: 300`（与 Dify 连接预算对应），并在 部署与运维.md 中标注了同一结论

### 3.4 内存与 max_connections 的关系

每个 PostgreSQL 连接约占用 **5~10MB** 内存（取决于 `work_mem` 等参数）。

| max_connections | 预估内存占用 | 推荐 PostgreSQL 内存限制 |
|----------------|-------------|------------------------|
| 100            | 0.5~1GB     | 2Gi                    |
| 200            | 1~2GB       | 4Gi                    |
| 300            | 1.5~3GB     | 4Gi~8Gi                |
| 400            | 2~4GB       | 8Gi                    |

**公式**：`PostgreSQL memory > (max_connections × 10MB) + shared_buffers + 1GB`

**对本 chart（`limits.memory=6Gi`）的结论**：

- 300 连接：300×10MB + shared_buffers(约 1.2GB) + 1GB ≈ **5.2GB**，6Gi 放得下
- 400 连接：约 **6.2GB**，超过 6Gi，会被 OOM kill（然后触发 failover）
- 要上 400+：先把 `resources.limits.memory` 提到 8Gi，再按第三节改 DCS；否则应限额 Dify 连接池或引入 PgBouncer

---

## 四、Dify 侧配置

### 4.1 配置位置

Dify Helm Chart 通过 `values.yaml` 中的 `extraEnv` 注入环境变量到各个组件。

**需要配置的组件**：
- `api.extraEnv` — 处理前端请求的 API 服务
- `worker.extraEnv` — 处理后台任务的 Celery Worker
- `pluginDaemon.extraEnv` — 插件服务（Go 服务，配置变量不同）

### 4.2 API 组件配置

编辑 `dify-1.14.2/values.yaml`，找到 `api.extraEnv` 段落（约 201 行）：

```yaml
api:
  enabled: true
  replicas: 2
  # ... 其他配置 ...
  extraEnv:
  - name: LANG
    value: "C.UTF-8"
  - name: REDIS_SERIALIZATION_PROTOCOL
    value: "2"
  - name: CHECK_UPDATE_URL
    value: ""
  
  # ========== PostgreSQL 连接池配置 ==========
  # 基础连接池大小（常驻连接数）
  - name: SQLALCHEMY_POOL_SIZE
    value: "20"                      # 推荐值：小规模 15，中等 20，大规模 25
  
  # 高峰时额外临时连接数
  - name: SQLALCHEMY_MAX_OVERFLOW
    value: "10"                      # 推荐值：小规模 10，中等 10，大规模 15
  
  # 连接回收时间（秒），防止长时间 idle 被 PostgreSQL 断开
  - name: SQLALCHEMY_POOL_RECYCLE
    value: "3600"                    # 1 小时
  
  # 使用前先 ping 验证连接有效性（防止 "server closed unexpectedly"）
  - name: SQLALCHEMY_POOL_PRE_PING
    value: "true"                    # 强烈推荐启用
  
  # 优先复用最近使用的连接（提高缓存命中率）
  - name: SQLALCHEMY_POOL_USE_LIFO
    value: "true"                    # 推荐启用
  
  # 等待连接超时时间（秒）
  - name: SQLALCHEMY_POOL_TIMEOUT
    value: "30"
  
  # 连接归还时的重置行为（commit/rollback/None）
  - name: SQLALCHEMY_POOL_RESET_ON_RETURN
    value: "rollback"
```

### 4.3 Worker 组件配置

找到 `worker.extraEnv` 段落（约 418 行），**完全相同**的配置：

```yaml
worker:
  enabled: true
  replicas: 2
  extraEnv:
  - name: TZ
    value: "Asia/Shanghai"
  - name: REDIS_SERIALIZATION_PROTOCOL
    value: "2"
  # ... 其他已有配置 ...
  
  # ========== PostgreSQL 连接池配置（与 API 相同）==========
  - name: SQLALCHEMY_POOL_SIZE
    value: "20"
  - name: SQLALCHEMY_MAX_OVERFLOW
    value: "10"
  - name: SQLALCHEMY_POOL_RECYCLE
    value: "3600"
  - name: SQLALCHEMY_POOL_PRE_PING
    value: "true"
  - name: SQLALCHEMY_POOL_USE_LIFO
    value: "true"
  - name: SQLALCHEMY_POOL_TIMEOUT
    value: "30"
  - name: SQLALCHEMY_POOL_RESET_ON_RETURN
    value: "rollback"
```

### 4.4 pluginDaemon 组件配置

pluginDaemon 是 **Go 服务**，不使用 SQLAlchemy，配置变量不同。

找到 `pluginDaemon.extraEnv` 段落（约 1048 行）：

```yaml
pluginDaemon:
  enabled: true
  replicas: 2
  extraEnv:
  - name: TZ
    value: "Asia/Shanghai"
  # ... 其他已有配置 ...
  
  # ========== Go database/sql 连接池配置 ==========
  # 最大打开连接数（包括使用中和空闲的）
  - name: DB_MAX_OPEN_CONNS
    value: "15"                      # 推荐值：小规模 10，中等 15，大规模 20
  
  # 最大空闲连接数
  - name: DB_MAX_IDLE_CONNS
    value: "5"                       # 推荐值：max_open_conns 的 1/3
  
  # 连接最大生存时间（秒）
  - name: DB_CONN_MAX_LIFETIME
    value: "3600"                    # 1 小时
```

**注意**：如果 Dify pluginDaemon 源码不支持这些环境变量，可以暂时不配置，只调整 api 和 worker。

### 4.5 应用配置

```bash
# 进入 Dify chart 目录
cd dify/

# 更新部署
helm upgrade dify . -n <namespace> -f values.yaml

# 等待 Pod 滚动更新完成
kubectl rollout status deployment/dify-api -n <namespace>
kubectl rollout status deployment/dify-worker -n <namespace>
kubectl rollout status deployment/dify-plugin-daemon -n <namespace>
```

### 4.6 验证配置生效

```bash
# 1. 检查 Pod 环境变量
kubectl exec -it <dify-api-pod> -n <namespace> -- env | grep SQLALCHEMY

# 应该看到：
# SQLALCHEMY_POOL_SIZE=20
# SQLALCHEMY_MAX_OVERFLOW=10
# SQLALCHEMY_POOL_PRE_PING=true
# ...

# 2. 在 PostgreSQL 查看实际连接数
kubectl exec -it postgres-0 -n <namespace> -- psql -U postgres -c "
SELECT 
  application_name, 
  state, 
  count(*) 
FROM pg_stat_activity 
WHERE usename NOT IN ('replicator', 'postgres')
GROUP BY application_name, state 
ORDER BY count(*) DESC;
"

# 3. 查看 Dify 日志确认无连接错误
kubectl logs -f <dify-api-pod> -n <namespace> --tail=50
```

---

## 五、连接池工作原理

### 5.1 SQLAlchemy 连接池机制

**不是按用户 1:1 分配连接**，而是：

1. 进程启动时预创建 `pool_size` 个连接放在池里
2. 请求进来时从池里**借**一个连接
3. 执行 SQL（通常几毫秒~几百毫秒）
4. **立刻归还**连接到池里
5. 如果池里连接都被借出去了，创建临时连接（直到 `max_overflow` 上限）
6. 超过 `pool_size + max_overflow` 的请求会**排队等待**（最多等 `pool_timeout` 秒）

**关键结论**：
- 1000 个用户同时在线 ≠ 需要 1000 个连接
- 实际并发 SQL 查询数 << 用户数（因为每次 SQL 很快就归还了）
- 典型场景：100 个并发请求可能同一时刻只有 5~10 个连接在用

### 5.2 什么情况会耗尽连接？

| 场景 | 原因 | 表现 |
|------|------|------|
| **慢查询 / 长事务** | 连接被借出很久不归还 | 池子被占满，新请求排队 |
| **大型 Workflow** | Workflow 节点多、执行时间长 | Worker 持有连接时间长 |
| **连接泄漏** | 代码 bug 没正确关闭连接 | 连接数持续增长 |
| **并发突增** | 短时间大量请求同时命中数据库 | 瞬时打满 pool + overflow |

### 5.3 pool_size 设置原则

**不是越大越好**：
- 太大：浪费 PostgreSQL 内存和连接槽位
- 太小：高并发时请求排队等待，响应变慢

**推荐值**：
- API 服务：`pool_size = (预期并发 SQL 数 × 2) / Pod 数`
  - 示例：100 并发 SQL，2 个 Pod → pool_size = 100 × 2 / 2 = 100（偏大，实际设 20~30 即可）
- Worker 服务：`pool_size = (Celery concurrency × 2)`
  - Celery 默认 concurrency=CPU 核数，假设 4 核 → pool_size = 8~16

**经验值**：
- 小规模（<500 人）：`pool_size=15, max_overflow=10`
- 中等规模（500~2000 人）：`pool_size=20, max_overflow=10`
- 大规模（>2000 人）：`pool_size=25, max_overflow=15`

---

## 六、参数详解

### 6.1 SQLAlchemy 参数（api/worker）

| 参数 | 默认值 | 推荐值 | 说明 |
|------|--------|--------|------|
| `SQLALCHEMY_POOL_SIZE` | 30 | 15~25 | 常驻连接数。降低此值可直接减少连接占用 |
| `SQLALCHEMY_MAX_OVERFLOW` | 10 | 10~15 | 高峰时临时连接数。总连接 = pool_size + max_overflow |
| `SQLALCHEMY_POOL_RECYCLE` | 3600 | 3600 | 连接回收时间（秒）。防止 idle 连接被 PostgreSQL 超时断开 |
| `SQLALCHEMY_POOL_PRE_PING` | false | **true** | 使用前先 ping 验证连接。**强烈推荐启用**，避免用到已断开的连接 |
| `SQLALCHEMY_POOL_USE_LIFO` | false | **true** | LIFO（后进先出）复用连接。提高缓存命中率，推荐启用 |
| `SQLALCHEMY_POOL_TIMEOUT` | 30 | 30 | 等待连接超时（秒）。超时会抛异常，不是创建新连接 |
| `SQLALCHEMY_POOL_RESET_ON_RETURN` | rollback | rollback | 连接归还时重置行为。rollback 最安全 |
| `SQLALCHEMY_ECHO` | false | false | 打印所有 SQL 语句。仅调试时启用，生产环境关闭 |

### 6.2 PostgreSQL 参数

| 参数 | Spilo 默认 | 推荐值 | 说明 |
|------|-----------|--------|------|
| `max_connections` | 自动计算（4Gi≈100，6Gi≈204） | 300 | 最大连接数。需重启生效；以 DCS 为准，见第三节 |
| `shared_buffers` | 内存/5（6Gi→1.2GB） | 交给 Spilo | 共享内存缓冲区，不要手改 |
| `work_mem` | 4MB | 4MB~16MB | 每个查询操作的内存。太大会 OOM |
| `maintenance_work_mem` | 128MB | 256MB | VACUUM、CREATE INDEX 等操作的内存 |
| `effective_cache_size` | 4GB（本 chart） | 内存×0.75 | 告诉优化器可用的系统缓存大小 |

### 6.3 Go database/sql 参数（pluginDaemon）

| 参数 | 默认值 | 推荐值 | 说明 |
|------|--------|--------|------|
| `DB_MAX_OPEN_CONNS` | 0（无限） | 10~20 | 最大打开连接数（使用中 + 空闲） |
| `DB_MAX_IDLE_CONNS` | 2 | 5 | 最大空闲连接数。建议为 max_open 的 1/3 |
| `DB_CONN_MAX_LIFETIME` | 0（永不过期） | 3600 | 连接最大生存时间（秒） |

**注意**：需要确认 Dify pluginDaemon 源码是否支持这些环境变量。如不支持，可暂时不配置。

---

## 七、监控与排查

### 7.1 PostgreSQL 连接监控

```sql
-- 查看当前连接数
SELECT count(*) FROM pg_stat_activity;

-- 查看各组件连接占用
SELECT 
  usename, 
  application_name, 
  state, 
  count(*) 
FROM pg_stat_activity 
WHERE usename != 'replicator'
GROUP BY usename, application_name, state 
ORDER BY count(*) DESC;

-- 查看 idle 连接（可能是泄漏）
SELECT 
  pid, 
  usename, 
  application_name, 
  state, 
  state_change,
  now() - state_change AS idle_time
FROM pg_stat_activity 
WHERE state = 'idle' 
  AND usename != 'replicator'
ORDER BY idle_time DESC;

-- 查看慢查询（持有连接时间长）
SELECT 
  pid, 
  usename, 
  query, 
  now() - query_start AS duration
FROM pg_stat_activity 
WHERE state != 'idle'
  AND usename != 'replicator'
ORDER BY duration DESC;
```

### 7.2 Dify 侧排查

```bash
# 1. 检查环境变量是否生效
kubectl exec -it <dify-api-pod> -- env | grep SQLALCHEMY

# 2. 查看 Dify 日志
kubectl logs -f <dify-api-pod> --tail=100 | grep -E "pool|connection|psycopg2"

# 3. 查看 Pod 资源使用
kubectl top pod <dify-api-pod>

# 4. 查看 Pod 重启情况（OOM 会导致重启）
kubectl describe pod <dify-api-pod> | grep -A 10 "Last State"
```

### 7.3 常见问题排查

| 错误信息 | 原因 | 解决方案 |
|---------|------|---------|
| `FATAL: too many clients already` | PostgreSQL 连接数达到上限 | 调大 `max_connections` 或降低 Dify 连接池 |
| `server closed the connection unexpectedly` | 连接被 PostgreSQL 断开（idle 超时/OOM/crash） | 启用 `SQLALCHEMY_POOL_PRE_PING=true` + 检查 PG 日志 |
| `QueuePool limit of size X overflow Y reached` | Dify 侧连接池耗尽 | 调大 `SQLALCHEMY_POOL_SIZE` 或 `MAX_OVERFLOW` |
| `TimeoutError: QueuePool limit exceeded` | 等待连接超时 | 检查是否有慢查询占住连接 + 调大 `POOL_TIMEOUT` |
| 大量 `idle in transaction` | 连接泄漏或事务未正确提交/回滚 | 检查代码 + 设置 `idle_in_transaction_session_timeout` |

---

## 八、生产最佳实践

### 8.1 必须启用的配置

```yaml
# Dify 侧（api/worker 的 extraEnv）
- name: SQLALCHEMY_POOL_PRE_PING
  value: "true"           # ✅ 防止使用已断开的连接

- name: SQLALCHEMY_POOL_USE_LIFO
  value: "true"           # ✅ 提高连接复用率

- name: SQLALCHEMY_POOL_RECYCLE
  value: "3600"           # ✅ 定期回收连接，防止 idle 超时
```

### 8.2 PostgreSQL 侧配置

```sql
-- 设置 idle 连接超时（防止连接泄漏）
ALTER SYSTEM SET idle_in_transaction_session_timeout = '10min';

-- 设置空闲连接超时
ALTER SYSTEM SET idle_session_timeout = '30min';  -- PostgreSQL 14+

-- 重新加载配置
SELECT pg_reload_conf();
```

### 8.3 部署 PgBouncer（推荐）

如果连接数压力持续很大，建议在 PostgreSQL 前加 **PgBouncer** 做连接池中间件。

**优势**：
- 前端可以有 1000 个连接，后端只需 50 个连接到 PostgreSQL
- `pool_mode=transaction` 模式下，每个事务结束立刻归还连接
- 降低 PostgreSQL 内存压力

**部署示例**（Helm）：
```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm install pgbouncer bitnami/pgbouncer \
  --set postgresql.host=postgres-primary \
  --set postgresql.port=5432 \
  --set postgresql.database=dify \
  --set pooler.poolMode=transaction \
  --set pooler.maxClientConnections=1000 \
  --set pooler.defaultPoolSize=25
```

然后修改 Dify 的 `DB_HOST` 指向 PgBouncer 而不是直连 PostgreSQL。

### 8.4 连接数优化策略

| 阶段 | 策略 | 目标连接数 |
|------|------|-----------|
| **第一阶段**：快速止血 | 调大 PostgreSQL `max_connections` 到 300 | 满足当前需求 |
| **第二阶段**：精细控制 | 降低 Dify 各组件 `pool_size` | 降到总需求 150 以内 |
| **第三阶段**：长期优化 | 部署 PgBouncer | PostgreSQL 只需 50 连接 |

### 8.5 监控告警

建议配置以下告警：

```yaml
# Prometheus 告警规则示例
- alert: PostgreSQLConnectionsHigh
  expr: sum(pg_stat_activity_count) > 250
  for: 5m
  labels:
    severity: warning
  annotations:
    summary: "PostgreSQL 连接数过高"
    description: "当前 {{ $value }} 个连接，接近上限 300"

- alert: DifyPoolExhausted
  expr: rate(sqlalchemy_pool_overflow[5m]) > 0.5
  for: 5m
  labels:
    severity: warning
  annotations:
    summary: "Dify 连接池频繁触发 overflow"
    description: "{{ $labels.pod }} 连接池不足"
```

### 8.6 扩容指南

当需要扩容 Dify Pod 数量时：

1. **先算连接预算**：新总连接数 = (新 Pod 数 × pool_size × 组件数)
2. **检查 PostgreSQL 余量**：`max_connections` - 当前连接数 > 新增连接数
3. **如果不足**：
   - 优先降低单 Pod 的 `pool_size`
   - 再考虑调大 `max_connections`（需评估内存）
   - 最后考虑部署 PgBouncer

**示例**：
```
当前：api(2 pod × 20 pool) + worker(2 pod × 20 pool) = 80 连接
计划：api 扩到 3 pod
新增：1 × 20 = 20 连接
总需求：100 连接 < 300 上限 ✅ 可以直接扩容
```

### 8.7 灾难恢复

如果 PostgreSQL 因连接数打满而不可用：

```bash
# 1. 紧急降低 Dify Pod 数量
kubectl scale deployment dify-api --replicas=1
kubectl scale deployment dify-worker --replicas=1

# 2. 强制断开所有非 superuser 连接（慎用！）
kubectl exec -it postgres-0 -- psql -U postgres -c "
SELECT pg_terminate_backend(pid) 
FROM pg_stat_activity 
WHERE usename != 'postgres' 
  AND usename != 'replicator';
"

# 3. 调大 max_connections（参考第三节）
kubectl exec -it postgres-0 -- patronictl edit-config postgres

# 4. 重启 PostgreSQL
kubectl exec -it postgres-0 -- patronictl restart postgres --force

# 5. 逐步恢复 Dify Pod 数量
kubectl scale deployment dify-api --replicas=2
kubectl scale deployment dify-worker --replicas=2
```

---

## 九、参考资料

### 9.1 官方文档

- [Dify 1.14.2 源码 - DatabaseConfig](https://github.com/langgenius/dify/blob/1.14.2/api/configs/middleware/__init__.py)
- [SQLAlchemy Connection Pooling](https://docs.sqlalchemy.org/en/20/core/pooling.html)
- [PostgreSQL max_connections](https://www.postgresql.org/docs/current/runtime-config-connection.html)
- [Spilo Configuration](https://github.com/zalando/spilo/blob/master/ENVIRONMENT.rst)
- [Patroni Configuration](https://patroni.readthedocs.io/en/latest/SETTINGS.html)

### 9.2 相关 Issue

- [Dify #30536 - Celery worker pool_size 不生效](https://github.com/langgenius/dify/issues/30536)
- [Dify #24479 - Pool settings 未正确应用](https://github.com/langgenius/dify/issues/24479)
- [Dify #22307 - pool_use_lifo 优化建议](https://github.com/langgenius/dify/issues/22307)
- [Dify #25297 - 生产环境配置参考](https://github.com/langgenius/dify/issues/25297)

### 9.3 连接池计算工具

在线计算器：
```
Dify 总连接数 = (api_replicas × api_pool_size × (1 + overflow_ratio)) 
              + (worker_replicas × worker_pool_size × (1 + overflow_ratio))
              + (plugin_replicas × plugin_max_conns)

overflow_ratio = max_overflow / pool_size（通常 0.3~0.5）
```

示例：
```
= (2 × 20 × 1.5) + (2 × 20 × 1.5) + (2 × 15)
= 60 + 60 + 30
= 150 连接
```

---

## 十、变更记录

| 日期 | 版本 | 变更内容 | 作者 |
|------|------|---------|------|
| 2026-08-19 | 1.0 | 初始版本，基于 Dify 1.14.2 + Spilo 3.3-p1 | - |

---

## 附录 A：快速配置模板

### 小规模（≤500 人）

```yaml
# PostgreSQL
max_connections: 300

# Dify api/worker extraEnv
- name: SQLALCHEMY_POOL_SIZE
  value: "15"
- name: SQLALCHEMY_MAX_OVERFLOW
  value: "10"
- name: SQLALCHEMY_POOL_PRE_PING
  value: "true"
- name: SQLALCHEMY_POOL_USE_LIFO
  value: "true"
- name: SQLALCHEMY_POOL_RECYCLE
  value: "3600"
```

### 中等规模（500~2000 人）

```yaml
# PostgreSQL
max_connections: 300

# Dify api/worker extraEnv
- name: SQLALCHEMY_POOL_SIZE
  value: "20"
- name: SQLALCHEMY_MAX_OVERFLOW
  value: "10"
- name: SQLALCHEMY_POOL_PRE_PING
  value: "true"
- name: SQLALCHEMY_POOL_USE_LIFO
  value: "true"
- name: SQLALCHEMY_POOL_RECYCLE
  value: "3600"
```

### 大规模（>2000 人）

```yaml
# PostgreSQL（需 8Gi+ 内存）
max_connections: 400

# Dify api/worker extraEnv
- name: SQLALCHEMY_POOL_SIZE
  value: "25"
- name: SQLALCHEMY_MAX_OVERFLOW
  value: "15"
- name: SQLALCHEMY_POOL_PRE_PING
  value: "true"
- name: SQLALCHEMY_POOL_USE_LIFO
  value: "true"
- name: SQLALCHEMY_POOL_RECYCLE
  value: "3600"
```

---

**文档路径**：`Dify连接数调优.md`

**维护者**：AI Cluster 运维团队

**最后更新**：2026-08-19
