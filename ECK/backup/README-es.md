# ES Backup Script - Elasticsearch 备份恢复工具

K8s 环境下 Elasticsearch 备份恢复脚本，支持普通 StatefulSet（Helm）部署和 ECK (Elastic Cloud on Kubernetes) 部署。

**默认备份方式：Snapshot（快照）**，走 NFS 共享存储的 `fs` 仓库。dump 模式为辅助/迁移工具。

---

## 一、Snapshot 备份（默认，生产推荐）

通过 ES Snapshot API 创建集群级快照，是 Elasticsearch 官方数据保护机制，具备分片级一致性、增量存储、快速恢复。

**关键前提**：`fs` 快照仓库要求**所有 ES 节点共享同一个目录**（NFS/CephFS），并在每个节点配置 `path.repo`。脚本**不会自动创建仓库**，需管理员按下面步骤手动注册一次。

### 1. 前置：NFS 共享存储

在 NFS Server 上准备目录（ES 容器以 UID/GID 1000 运行）：

```bash
mkdir -p /data/nfs/elasticsearch-snapshot
chown -R 1000:1000 /data/nfs/elasticsearch-snapshot
chmod 0770 /data/nfs/elasticsearch-snapshot

# /etc/exports
echo '/data/nfs/elasticsearch-snapshot *(rw,sync,no_subtree_check)' >> /etc/exports
exportfs -rav
```

> 网段请按实际收紧，例如 `192.168.1.0/24(rw,sync,no_subtree_check)`。不要用 `no_root_squash`；关键是 UID/GID 1000 有写权限。

### 2. 方式一：普通 StatefulSet 集群（Helm 部署）设置仓库

适用于非 ECK 的 Helm/StatefulSet 部署 ES。需要三件事：`path.repo` 配置、NFS 挂载到同一路径、滚动重启。

#### ① 配置 `path.repo`

所有 ES 节点的 `elasticsearch.yml` 加上（路径必须一致）：

```yaml
path.repo:
  - /mnt/es-snapshots
```

Helm chart 一般通过 `esConfig` 或 `extraConfig` 注入。示例（以官方 helm chart 风格为例）：

```yaml
esConfig:
  elasticsearch.yml: |
    path.repo:
      - /mnt/es-snapshots
```

#### ② 挂载 NFS 到所有节点同一路径

给 StatefulSet 的每个 Pod 挂同一个 NFS（用 `extraVolumes` / `volumeClaimTemplates` 里的 RWX PVC，或直接 NFS volume）：

```yaml
extraVolumes:
  - name: es-snapshot-nfs
    nfs:
      server: <NFS-IP>
      path: /data/nfs/elasticsearch-snapshot
      readOnly: false

extraVolumeMounts:
  - name: es-snapshot-nfs
    mountPath: /mnt/es-snapshots
```

> 如果用 RWX PVC（NFS StorageClass），则 `extraVolumes` 换成 `persistentVolumeClaim`。关键是**所有节点挂载路径一致**。

#### ③ 滚动重启并验证写权限

```bash
kubectl rollout restart statefulset <es-sts-name> -n <ns>
kubectl rollout status statefulset <es-sts-name> -n <ns>

# 每个节点验证可写
kubectl exec -n <ns> <es-pod> -- bash -c \
  'touch /mnt/es-snapshots/write-test && rm -f /mnt/es-snapshots/write-test'
```

#### ④ 注册仓库（exec 进 Pod 优先，nodeport 备选）

```bash
# 方式 A：kubectl exec 进 Pod（推荐，无需 NodePort 暴露）
kubectl exec -n <ns> <es-pod> -- \
  curl -s -u 'elastic:你的密码' -X PUT \
  'http://localhost:9200/_snapshot/nfs_backup' \
  -H 'Content-Type: application/json' \
  -d '{"type":"fs","settings":{"location":"nfs_backup","compress":true}}'

# 方式 B：ES 暴露了 NodePort 时从宿主机直连
curl -s -u 'elastic:你的密码' -X PUT \
  'http://<es-host>:<port>/_snapshot/nfs_backup' \
  -H 'Content-Type: application/json' \
  -d '{"type":"fs","settings":{"location":"nfs_backup","compress":true}}'
```

> 普通集群**不强制用 NodePort**：脚本默认 exec 模式会自动发现 Pod（Helm 标签 `app.kubernetes.io/name=elasticsearch` 或 `app=elasticsearch`），无需任何外部暴露。只有 Pod 名对不上时用 `--pod` 显式指定。

### 3. 方式二：ECK 集群设置仓库

适用于 ECK 部署（`Elasticsearch` CR）。

#### ① 修改 `cr.yaml`（master 和 data 两个 nodeSet 都要）

```yaml
spec:
  nodeSets:
  - name: master
    config:
      node.roles: ["master"]
      node.store.allow_mmap: false
      path.repo:
        - /mnt/es-snapshots
    podTemplate:
      spec:
        containers:
        - name: elasticsearch
          volumeMounts:
          - name: es-snapshot-volume
            mountPath: /mnt/es-snapshots
        volumes:
        - name: es-snapshot-volume
          nfs:
            server: <NFS-IP>
            path: /data/nfs/elasticsearch-snapshot
            readOnly: false
  - name: data
    config:
      node.roles: ["data", "ingest"]
      node.store.allow_mmap: false
      path.repo:
        - /mnt/es-snapshots
    podTemplate:
      spec:
        containers:
        - name: elasticsearch
          volumeMounts:
          - name: es-snapshot-volume
            mountPath: /mnt/es-snapshots
        volumes:
        - name: es-snapshot-volume
          nfs:
            server: <NFS-IP>
            path: /data/nfs/elasticsearch-snapshot
            readOnly: false
```

> 若用 NFS StorageClass，`volumes` 换成 `persistentVolumeClaim`（RWX PVC）。`path.repo` 与 `mountPath` 必须完全一致。

#### ② 应用并滚动更新

```bash
kubectl apply -f cr.yaml
kubectl get pods -n <ns> -w   # 等所有 master/data Pod 回到 Running/Ready
```

#### ③ 注册仓库

```bash
kubectl exec -n <ns> elasticsearch-es-data-0 -c elasticsearch -- \
  curl -s -u 'elastic:你的密码' -X PUT \
  'http://localhost:9200/_snapshot/nfs_backup' \
  -H 'Content-Type: application/json' \
  -d '{"type":"fs","settings":{"location":"nfs_backup","compress":true}}'
```

### 4. 验证仓库（必须通过）

```bash
# 普通集群：exec 进 Pod（推荐，无需 NodePort）
kubectl exec -n <ns> <es-pod> -- \
  curl -s -u 'elastic:你的密码' -X POST \
  'http://localhost:9200/_snapshot/nfs_backup/_verify?pretty'

# 普通集群：NodePort 直连（备选）
curl -s -u 'elastic:你的密码' -X POST \
  'http://<es-host>:<port>/_snapshot/nfs_backup/_verify?pretty'

# ECK 集群
kubectl exec -n <ns> elasticsearch-es-data-0 -c elasticsearch -- \
  curl -s -u 'elastic:你的密码' -X POST \
  'http://localhost:9200/_snapshot/nfs_backup/_verify?pretty'
```

`_verify` 结果应包含**所有节点**，不是只有执行命令的那一个。只返回一个节点或报权限错误，说明共享存储没挂好，不能用于生产。

### 5. Snapshot 备份 / 恢复 / 清理

```bash
# 备份（默认模式，仓库名默认 nfs_backup）
./es-backup.sh backup --eck -n ai

# 普通集群：exec 自动发现 Pod（推荐，默认方式）
./es-backup.sh backup --k8s-mode exec -n ai --snapshot-repo nfs_backup

# 普通集群：NodePort（备选，ES 暴露了 NodePort 时）
./es-backup.sh backup -H 192.168.104.197 -p 31001 --snapshot-repo nfs_backup

# 恢复
./es-backup.sh restore -m snapshot --snapshot-name snap_20260911_020000 --yes

# 清理：默认保留 7 天，脚本走 ES Delete API 删除过期快照（不会直接 rm NFS 文件）
```

---

## 二、Dump 备份（辅助 / 迁移用）

通过 ES Scroll API 分批读取索引数据，导出为 ndjson 文件。**不依赖 NFS 或共享存储**，适合：无共享存储的小中规模集群、跨版本/跨环境迁移、人工恢复。

```
┌─────────────┐    Scroll API     ┌──────────────────┐
│  ES Cluster │ ───────────────►  │  Backup Files    │
│  index-A    │  GET /_search      │  (脚本所在机器)   │
│  ...        │  ?scroll=5m       │  index_data.ndjson│
│             │                   │  index_mapping    │
│             │                   │  index_settings   │
└─────────────┘                   └──────────────────┘
```

每个索引备份三个文件：`*_data.ndjson`（bulk 格式数据）、`*_mapping.json`、`*_settings.json`，另导出 alias / ingest pipeline / index template / component template / ILM policy 等集群级元数据。

```bash
# dump 备份（需显式 -m dump）
./es-backup.sh backup --eck -n ai -m dump
./es-backup.sh backup -H 192.168.104.197 -p 31001 -m dump

# dump 恢复
./es-backup.sh restore -H 192.168.104.197 -p 31001 \
    --restore-dir /data/es-backup/20260815_034943 --yes
```

> dump 是 Scroll 在线遍历导出，**不是严格时点一致性快照**，生产灾备应以 Snapshot 为主，dump 作为迁移/应急补充。

### 两种模式对比

| | Snapshot 模式（默认） | Dump 模式 |
|--|--|--|
| 共享存储依赖 | 需要 NFS/CephFS | 不需要 |
| 备份速度 | 快（ES 内部文件级） | 较慢（逐条读取） |
| 一致性 | 分片级一致性 | 在线遍历，非严格快照 |
| 跨版本恢复 | 有版本兼容限制 | 支持（7.x → 8.x 已验证） |
| 备份位置 | ES 节点共享目录 | 脚本运行机器本地 |
| 适用场景 | 生产灾备、大数据量 | 迁移、小中规模、无共享存储 |

---

## 三、连接方式

| 模式 | 参数 | 场景 |
|------|------|------|
| kubectl exec | `--k8s-mode exec`（默认） | ECK/Helm 集群，Pod 内执行，无外部暴露 |
| NodePort | `-H <IP> -p <Port>` | ES 通过 NodePort 暴露 |
| ECK 自动 | `--eck -n <ns>` | ECK 部署，自动发现集群名 + TLS + 健康 Pod |

**普通集群（非 ECK）默认就用 exec**：脚本自动发现 Pod（优先 ECK 标签，其次 Helm 标签 `app.kubernetes.io/name=elasticsearch`、`app=elasticsearch`），无需 NodePort，也无需 `--eck`。NodePort 只在 ES 恰好暴露了 NodePort 时作为备选。

```bash
# 普通集群：exec 自动发现（推荐）
./es-backup.sh backup --k8s-mode exec -n ai --snapshot-repo nfs_backup

# 普通集群：NodePort（备选）
./es-backup.sh backup -H 192.168.104.197 -p 31001 --snapshot-repo nfs_backup
```

- 密码 `ES_PASSWORD` 已明文写入脚本（`chmod 700` 保护），默认无需 `-P`；密码不同时用环境变量 `ES_PASSWORD='xxx'` 覆盖。

---

## 四、使用方式

所有命令都需要带子命令（backup/restore/list/status）。

### 备份

```bash
# Snapshot（默认，仓库需预先注册 + _verify）
./es-backup.sh backup --eck -n ai

# 指定 Pod
./es-backup.sh backup --pod elasticsearch-es-data-0 -n ai

# 普通集群 exec 自动发现 + snapshot（推荐）
./es-backup.sh backup --k8s-mode exec -n ai --snapshot-repo nfs_backup

# 普通集群 NodePort + snapshot（备选）
./es-backup.sh backup -H 192.168.104.197 -p 31001 --snapshot-repo nfs_backup

# dump 模式
./es-backup.sh backup --eck -n ai -m dump

# 备份指定索引
./es-backup.sh backup -i "app-logs,products"
```

### 查看备份

```bash
./es-backup.sh list --backup-dir /data/es-backup
```

### 状态检查

```bash
./es-backup.sh status --eck -n ai
# 输出：k8s 权限、健康 Pod、集群健康、业务索引列表、备份目录统计
```

### 恢复

```bash
# snapshot 恢复
./es-backup.sh restore -m snapshot --snapshot-name snap_20260911_020000 --yes

# dump 恢复（merge 追加 / replace 覆盖重建）
./es-backup.sh restore --restore-dir /data/es-backup/20260815_034943 --yes
```

---

## 五、完整参数

```
命令:
  backup                  备份 ES 数据（snapshot 或 dump）
  restore                 从备份恢复 ES 数据
  list                    列出宿主机上的备份
  status                  检查 k8s 权限、Pod 健康、ES 集群状态、备份目录统计

通用选项:
  --backup-dir DIR        备份根目录（默认 /data/es-backup），-d 为别名
  -n, --namespace NS      K8s 命名空间（默认 ai）
  --cluster NAME          ES 集群名（ECK CR 名 / Helm release 名，默认 elasticsearch）
  --k8s-mode MODE         连接方式 exec|nodeport|portforward（默认 exec）
  --eck                   自动发现 ECK 集群名与 HTTP TLS 配置
  --pod POD               指定 exec 模式使用的 Pod（默认自动发现健康 Pod）
  -H, --host HOST         ES 地址（nodeport/portforward 场景）
  -p, --port PORT         ES 端口（默认 9200）
  -u, --user USER         ES 用户名（默认 elastic）
  -P, --password PASS     ES 密码（默认已写入脚本）
  -s, --scheme SCHEME     协议 http|https（默认 http）
  -m, --mode MODE         备份模式 snapshot|dump（默认 snapshot）
  -i, --indices INDICES   索引列表，逗号分隔（默认 _all，排除系统索引）
  --retain DAYS           备份保留天数（默认 7）
  --scroll-size SIZE      每批获取文档数（默认 5000）
  --scroll-time TIME      Scroll 上下文保持时间（默认 5m）
  --bulk-size BYTES       bulk 请求最大字节数（默认 15000000 ≈ 15MB）

snapshot 专用:
  --snapshot-repo NAME    快照仓库名称（默认 nfs_backup）
  --snapshot-name NAME    恢复时指定快照名称

恢复专用:
  --restore-dir DIR       恢复时指定备份目录
  --restore-mode MODE     恢复模式 merge|replace（默认 merge）
                          merge  = 追加/覆盖同 _id 文档，不删除索引
                          replace = 先 reindex 旧索引到 .*_pre_restore_时间戳 做安全网，再删旧重建
  -y, --yes               跳过交互确认（无人值守）
  --allow-version-mismatch  允许跨 ES 主版本恢复（不代表兼容，可能失败）
```

> replace 模式会把旧索引用 `_reindex` 备份到 `.<索引>_pre_restore_<时间戳>` 后再删除重建，失败可人工回滚（备份索引默认保留，确认无误后手动删除）。
> 元数据（pipeline/template/ILM）恢复采用幂等策略：目标集群已存在同名对象则跳过，不覆盖；alias 恢复前会校验目标索引是否存在。

---

## 六、备份目录结构（dump 模式）

```
/data/es-backup/
└── 20260815_034943/
    ├── backup_meta.json          # 备份元信息（含 status 字段）
    ├── BACKUP_OK                 # 完整性标记：备份成功才会生成
    ├── manifest.sha256           # SHA256 校验清单
    ├── indices.txt               # 索引列表
    ├── app-logs_data.ndjson      # 文档数据（bulk 格式）
    ├── app-logs_mapping.json     # mapping
    ├── app-logs_settings.json    # settings
    ├── aliases.json              # 索引别名
    ├── pipelines.json            # ingest pipeline
    ├── index_templates.json      # 可组合索引模板
    ├── component_templates.json  # 组件模板
    └── ilm_policies.json         # ILM 生命周期策略
```

> Snapshot 模式数据存在 ES 仓库（NFS）里，本地只写一个 `.snapshot.json` 标记文件供 list 显示。

---

## 七、定时备份（Crontab）

```bash
# 每天凌晨 2 点 Snapshot 备份（默认，仓库需预注册 + _verify）
0 2 * * * /opt/scripts/es-backup.sh backup --eck -n ai >> /var/log/es-backup.log 2>&1

# dump 模式（无共享存储 / 迁移）
0 2 * * * /opt/scripts/es-backup.sh backup --eck -n ai -m dump --backup-dir /data/es-backup >> /var/log/es-backup.log 2>&1
```

---

## ECK 兼容

`--eck` 模式自动完成：

1. 通过 `kubectl get elasticsearch` 发现集群 CR，读取集群名
2. 按 ECK 标签 `elasticsearch.k8s.elastic.co/cluster-name=<name>` 找到 Running 状态的 Pod
3. 检测 `spec.http.tls.selfSignedCertificate.disabled` 配置，自动切换 http/https
4. 密码使用脚本内写死的 `ES_PASSWORD`（建议 ECK 集群预先创建 `<name>-es-elastic-user` secret 固定密码）
