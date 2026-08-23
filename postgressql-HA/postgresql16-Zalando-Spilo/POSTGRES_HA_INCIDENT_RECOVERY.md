# PostgreSQL HA 连接数故障排查与修复实录

> 本文档记录三星人寿 Dify + PostgreSQL HA(Spilo/Patroni)一次真实的连接数故障排查全过程，
> 重点沉淀**通过 REST API(curl)调整 max_connections 的正确步骤**，以及排查中踩过的坑。

## 一、故障现象

Dify 报两类错误：

```
psycopg2.OperationalError: FATAL: sorry, too many clients already
psycopg2.OperationalError: server closed the connection unexpectedly
        This probably means the server terminated abnormally
        before or while processing the request.
```

## 二、根因定位

### 2.1 连接数预算

| 项目 | 值 | 说明 |
|------|-----|------|
| PostgreSQL `max_connections` | **100** | Spilo 按内存自动计算，4Gi 内存算出 100 |
| Dify 单 Pod 连接池 | 40 | `pool_size=30` + `max_overflow=10`（SQLAlchemy 默认） |
| Dify 连接组件数 | 6 个 Pod | api×2 + worker×2 + pluginDaemon×2 |
| Dify 最坏连接数 | **240** | 6 × 40，远超 PostgreSQL 的 100 |

**结论**：连接数打满是必然，`too many clients already` 直接源于此。

### 2.2 关键证据

在 ConfigMap `pg-ha-config` 的 annotation 中（不是 data），找到了权威证据：

```bash
kubectl get cm -n ai pg-ha-config -o yaml
```

annotation 里的 `config` 字段明确写着：

```json
"max_connections":100
```

同时 `pg-ha-leader` 的 annotation 显示 leader 锁正常续租：

```
leader: postgresql-postgresql-ha-2   # 注：这是旧 release 名（pod 前缀），新版本为 pg-postgresql-ha-2
renewTime: "2026-08-20T03:48:46Z"
```

---

## 三、核心操作：通过 curl 调整 max_connections

> ⚠️ **这是本次修复最关键的部分。** 最终通过 **REST API(curl)直接调用 Patroni daemon** 完成，
> 并已在全新测试集群上**实测验证有效**（`SHOW max_connections` 从 100 → 300）。

### 3.1 确认当前配置与 leader

```bash
# 1. 确认真实 leader（用 daemon 自己的视角，最权威）
kubectl exec -n ai pg-postgresql-ha-2 -- curl -s http://localhost:8008/cluster

# 2. 确认当前 max_connections（在 ConfigMap annotation 里）
kubectl get cm -n ai pg-ha-config -o yaml | grep -o '"max_connections":[0-9]*'
```

### 3.2 PATCH 配置（100 → 300）

```bash
# 在 leader 上执行 PATCH，合并写入 max_connections
kubectl exec -n ai pg-postgresql-ha-2 -- curl -s -XPATCH \
  -d '{"postgresql":{"parameters":{"max_connections":"300"}}}' \
  http://localhost:8008/config
```

**要点**：
- PATCH 是**合并语义**，只改 `max_connections`，不会覆盖其他已有参数
- 必须打到 **leader** 的 REST API（本例是 ha-2）
- 此路径与 daemon 13 天前写入初始配置的路径完全一致，格式绝对正确

### 3.3 验证写入成功

```bash
# 应看到 max_connections:300
kubectl get cm -n ai pg-ha-config -o yaml | grep -o '"max_connections":[0-9]*'
```

**关键认知**：此时 `SHOW max_connections` 仍是 100 —— 这是正常的。`max_connections` 是**必须重启 PostgreSQL 才生效**的参数，不能热加载。此时 DCS 里的值已经是 300，`patronictl list` 会显示 `Pending restart: max_connections: 100->300`，意为"配置已改，等待重启生效"。

### 3.4 重启 PostgreSQL 使配置生效

> ⚠️ **坑**：`patronictl restart` 在某些情况下可能表面"成功"但 Pod 无动静（原因见第四节）。
> **最可靠的做法是直接调 Patroni daemon 的 REST API**，副本先行、主库最后，已在测试集群实测通过。

```bash
# 1. 先重启副本 ha-1（不影响业务）
kubectl exec -n ai pg-postgresql-ha-1 -- curl -s -XPOST http://localhost:8008/restart
# 等 30~60 秒验证
kubectl exec -n ai pg-postgresql-ha-1 -- psql -U postgres -tAc "SHOW max_connections;"

# 2. 重启副本 ha-0
kubectl exec -n ai pg-postgresql-ha-0 -- curl -s -XPOST http://localhost:8008/restart
kubectl exec -n ai pg-postgresql-ha-0 -- psql -U postgres -tAc "SHOW max_connections;"

# 3. 最后重启 leader ha-2（⚠️ 写库中断约 10~30 秒，选业务低峰）
kubectl exec -n ai pg-postgresql-ha-2 -- curl -s -XPOST http://localhost:8008/restart
# 等 30~60 秒验证
kubectl exec -n ai pg-postgresql-ha-2 -- psql -U postgres -tAc "SHOW max_connections;"
```

**重要机制**：`POST /restart` 重启的是**容器里的 PostgreSQL 进程**，不是 Pod。所以 `kubectl get pod` 的 `RESTARTS` 列不会变（仍是 0），这是正常的。`SHOW max_connections` 返回 300 即代表 PostgreSQL 已带新配置重启完成。

### 3.5 全量验证

```bash
# 三个节点都应输出 300
for i in 0 1 2; do echo -n "ha-$i: "; kubectl exec -n ai pg-postgresql-ha-$i -- psql -U postgres -tAc "SHOW max_connections;"; done

# 确认集群状态（leader 仍是 ha-2，无 pending restart）
kubectl exec -n ai pg-postgresql-ha-2 -- curl -s http://localhost:8008/cluster
```

### 3.6 备用方案：删除 Pod 触发重建

如果 REST restart 也无动静，可顺序删除 Pod（StatefulSet 会自动重建）：

```bash
kubectl delete pod -n ai pg-postgresql-ha-1
kubectl delete pod -n ai pg-postgresql-ha-0
# 都起来且 SHOW=300 后，再删 leader（触发 30s 内自动 failover 换主）
kubectl delete pod -n ai pg-postgresql-ha-2
```

---

## 四、踩坑记录：`(uninitialized)` 与 `config key does not exist` 的真相

### 4.1 现象

- `patronictl list` 显示 `Cluster: pg-ha (uninitialized)`，三个成员全 Replica
- `patronictl edit-config pg-ha` 报 `Error: The config key does not exist in the cluster pg-ha`
- `patronictl restart pg-ha --force` 显示成功但 Pod 无动静

### 4.2 真相（已实测验证）

**根因是残留的 DCS ConfigMap，不是 patronictl 的 bug。**

Patroni 用 Kubernetes ConfigMap 存 DCS 元数据（两个固定命名的 CM）：
- `<scope>-config` = `pg-ha-config`：存 `initialize` / `config` / `history`（在 annotation 里）
- `<scope>-leader` = `pg-ha-leader`：存 leader 锁 + 成员列表（在 annotation 里）

**这两个 CM 是 Patroni 运行时自建的，不是 helm 模板创建的**，所以 `helm uninstall` **不会删它们**。

当旧集群卸载后这两个 CM 残留，锁里还记录着**旧的 pod 名**（如 `postgresql-postgresql-ha-0`）。新集群用不同的 release 名部署后，pod 名变了（如 `pg-postgresql-ha-0`），新 pod 读 DCS 时发现"leader 叫一个不存在的 pod 名" → 连不上 → 卡在 `bootstrap from leader` / 显示 `(uninitialized)`。

**实测验证**：删除残留 CM 后重新部署，`patronictl list` 立即恢复正常（集群名括号里显示 sysid，Leader/Replica 角色正确）。

### 4.3 结论

- `(uninitialized)` 和 `config key does not exist` 的根因是**残留 DCS 元数据**，不是 patronictl 的 endpoints/configmaps 模式问题（这是早期排查中的错误推断，已更正）
- 正确清理方式：`kubectl delete cm -n <ns> -l cluster-name=<scope>`
- 清理后 patronictl 恢复正常，可用 `patronictl list` 正常查看集群

### 4.4 排查方法

```bash
# 1. 查看残留 DCS ConfigMap（Patroni 自建，helm 不会删）
kubectl get cm -n <ns> -l cluster-name=<scope>

# 2. 确认锁里记录的 leader 是否还是旧 pod 名
kubectl get cm -n <ns> <scope>-leader -o yaml | grep -A5 annotations

# 3. 彻底清理残留（修复根因）
kubectl delete cm -n <ns> -l cluster-name=<scope>
```

---

## 五、集群健康确认（高可用体检）

`patronictl 显示 uninitialized` ≠ 集群不健康。真正判断 HA 是否健康，看这几层：

```bash
# 1. daemon 视角（最权威）：应正好一个 leader + 两个 replica
kubectl exec -n ai pg-postgresql-ha-2 -- curl -s http://localhost:8008/cluster

# 2. 健康端点：主库 200，副本 503
for i in 0 1 2; do echo -n "ha-$i: "; kubectl exec -n ai pg-postgresql-ha-$i -- curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8008/health; done

# 3. leader 锁续租：renewTime 应在当前时间 30 秒内（ttl=30）
kubectl get cm -n ai pg-ha-leader -o jsonpath='{.metadata.annotations}'

# 4. PostgreSQL 复制状态
# 4a. 谁是主库（一个 f，两个 t）
for i in 0 1 2; do echo -n "ha-$i is_recovery: "; kubectl exec -n ai pg-postgresql-ha-$i -- psql -U postgres -tAc "SELECT pg_is_in_recovery();"; done

# 4b. 主库上：两个副本是否在流复制
kubectl exec -n ai pg-postgresql-ha-2 -- psql -U postgres -tAc "SELECT application_name, state, replay_lag FROM pg_stat_replication;"

# 4c. 副本上：是否正常接收 WAL
kubectl exec -n ai pg-postgresql-ha-0 -- psql -U postgres -tAc "SELECT status, sender_host FROM pg_stat_wal_receiver;"
```

**健康判定**：1 个 leader + 2 个 replica、health 200/503/503、pg_stat_replication 两行 streaming、wal_receiver status=streaming。

### 真正的 HA 证明：failover 演练

以上只能证明"现在是一主两从"。要证明"故障时真能自动切换"，需维护窗口演练：

```bash
# 删除 leader Pod，模拟主库节点故障
kubectl delete pod -n ai pg-postgresql-ha-2

# 观察 30~40 秒内（ttl 过期 → 选举）应有副本晋升
kubectl get pod -n ai -l cluster-name=pg-ha -w
```

⚠️ `maximum_lag_on_failover=32MB`：副本落后超 32MB 会拒绝切换。13 天没切换过，不代表一定能切换成功。

---

## 六、收尾清单

| 事项 | 状态 | 说明 |
|------|------|------|
| 三节点 max_connections=300 | 进行中 | REST restart 逐个重启后验证 |
| Dify api/worker 连接池限制 | ⏳ 待做 | `pool_size=20, max_overflow=10`，详见 [DIFY_POSTGRES_CONNECTION_TUNING.md](DIFY_POSTGRES_CONNECTION_TUNING.md) 第四节 |
| patronictl 配置文件修复 | ⏳ 可选 | 加 `-c` 验证，或复制 yml 到默认路径 |
| helm upgrade 对齐 chart | ⏳ 可选 | 等集群彻底稳定后做 |
| failover 演练 | ⏳ 择日 | 维护窗口执行 |

**重要**：`max_connections=300` 只是止血，Dify 侧连接池限制必须跟上，否则业务量上来还会再爆。

---

## 七、关键结论速查

1. **Spilo 自动算 max_connections=100**（4Gi 内存），Dify 默认连接池会打满它
2. **改 max_connections 用 REST API(curl)** 最可靠，直接调 daemon 的 `/config` PATCH + `/restart`
3. **PATCH 是合并语义**，只改目标参数，不覆盖其他配置
4. **max_connections 需重启生效**，`SHOW` 不变时看 `pending restart 100->300` 即正常
5. **REST restart 重启的是 PG 进程不是 Pod**，Pod 的 RESTARTS 列不变是正常的
6. **重启顺序**：副本先行、主库最后，主库重启会有 10~30 秒写中断
7. **`(uninitialized)` / `config key does not exist` 的根因是残留 DCS ConfigMap**（指向不存在的旧 pod），用 `kubectl delete cm -l cluster-name=<scope>` 清掉即恢复，不是 patronictl 的 bug
8. **ConfigMap 的 DATA=0 是正常的**，元数据存在 annotation 里
9. **DCS 的 2 个 ConfigMap 是 Patroni 自建的**，`helm uninstall` 不会删，重装前必须手动清理
