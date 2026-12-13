# MySQL PXC 一键 Helm 部署

该目录是简化版离线 Chart，一个 Helm Release 同时管理：

- PXC Operator 1.14.0（Helm Chart 1.14.1）
- 3 节点 PXC 8.0.35-27.1
- 3 节点 ProxySQL
- 认证 Secret
- ProxySQL NetworkPolicy

## 部署前

1. 将所需镜像导入所有可能调度 PXC Pod 的 Kubernetes 节点，或改为内网镜像仓库。
2. 修改 `values.yaml` 中 `secrets` 的全部密码。
3. 根据集群修改 `pxc-db.pxc.volumeSpec.persistentVolumeClaim.storageClassName`；留空使用默认 StorageClass。

## 直接使用 Helm

```bash
helm upgrade --install pxc .   -n pxc-prod   --create-namespace   --wait   --timeout 20m
```

也可以执行：

```bash
./install.sh
```

临时覆盖 StorageClass：

```bash
./install.sh   --set-string pxc-db.pxc.volumeSpec.persistentVolumeClaim.storageClassName=nfs-storage
```

## PVC 与数据说明

按当前默认配置，部署后预计创建 **6 个 PVC**，总申请容量约为 **114Gi**：

| 组件 | 预计 PVC 名称 | 数量 | 单个容量 | 保存的数据 |
| --- | --- | ---: | ---: | --- |
| PXC MySQL | `datadir-pxc-cluster-pxc-0`～`2` | 3 | 30Gi | MySQL 业务库、表、索引、InnoDB 数据文件、Redo/Undo Log、Binary Log、系统库和 Galera/PXC 恢复状态 |
| ProxySQL | `proxydata-pxc-cluster-proxysql-0`～`2` | 3 | 8Gi（子 Chart 默认值） | ProxySQL 本地 SQLite 配置库、后端节点列表、用户、查询路由规则及运行状态，不保存 MySQL 业务表数据 |

> PVC 的最终名称可能因 Chart 模板产生细微差异，应以 `kubectl get pvc -n pxc-prod` 的实际结果为准。

### PXC 数据 PVC

3 个 PXC 节点各自保存一份完整的 MySQL 数据副本，用于同步复制、故障接管和节点恢复。因此虽然数据内容相互复制，但每个节点都必须拥有独立的数据盘。

相关配置：

```yaml
pxc-db:
  pxc:
    size: 3
    volumeSpec:
      persistentVolumeClaim:
        storageClassName: nfs-storage
        accessModes:
          - ReadWriteOnce
        resources:
          requests:
            storage: 30Gi
```

PXC 数据 PVC 是最重要的数据卷。删除这些 PVC 会永久删除对应节点的 MySQL 数据，生产环境不得随意删除。

### ProxySQL PVC

当前启用了 3 个 ProxySQL 实例。依赖 Chart 默认开启 ProxySQL 持久化，每个实例默认申请约 8Gi，用于保存 ProxySQL 自身配置和状态，不保存 MySQL 业务数据。

如果希望显式指定容量和 StorageClass，可以在 `values.yaml` 的 `pxc-db.proxysql` 下增加：

```yaml
persistence:
  enabled: true
  storageClass: nfs-storage
  accessMode: ReadWriteOnce
  size: 8Gi
```

如果明确不需要保留 ProxySQL 本地状态，可以关闭其持久化，但生产环境建议保持开启：

```yaml
persistence:
  enabled: false
```

关闭后，默认只创建 3 个 PXC 数据 PVC。

### 不会创建 PVC 的组件

- PXC Operator：使用 Deployment，不需要 PVC；
- PMM：当前 `enabled: false`，不会创建相关存储；
- S3/MinIO 备份：当前 `backup.enabled: false`；以后启用 S3 备份时，备份数据写入 MinIO/S3 Bucket，不作为常驻业务 PVC 保存；
- Secret 和 NetworkPolicy：均不会创建 PVC。

### 部署后检查 PVC

```bash
kubectl get pvc -n pxc-prod -o wide
```

查看名称、容量、StorageClass 和绑定状态：

```bash
kubectl get pvc -n pxc-prod \
  -o custom-columns=NAME:.metadata.name,SIZE:.spec.resources.requests.storage,STORAGECLASS:.spec.storageClassName,STATUS:.status.phase
```

所有 PVC 正常情况下应为：

```text
Bound
```

## 自动创建多个数据库并导入独立 SQL 文件

SQL 文件不再通过 ConfigMap 挂载，而是打包到独立初始化镜像中，因此单个 SQL 文件可以超过 1MiB。

### 构建初始化镜像

将真实 SQL 文件放入：

```text
init-image/sql/
```

例如：

```text
init-image/sql/langwell_ai_db.sql
init-image/sql/langwell_user_db.sql
```

执行：

```bash
cd init-image
bash build-and-save.sh
```

默认生成：

```text
mysql-pxc-init-1.0.0.tar
```

### 初始化镜像配置

```yaml
initSql:
  enabled: true
  image:
    repository: mysql-pxc-init
    tag: 1.0.0
    pullPolicy: IfNotPresent
  sqlBasePath: /opt/init-sql
  waitTimeoutSeconds: 3600
  backoffLimit: 0
  databases:
    - name: langwell_ai_db
      file: langwell_ai_db.sql
    # - name: langwell_user_db
    #   file: langwell_user_db.sql
```

`file` 是相对于镜像内 `/opt/init-sql` 的路径。

如果使用内网 Registry：

```yaml
initSql:
  image:
    repository: 192.168.104.175:5000/mysql-pxc-init
    tag: 1.0.0
```

如果使用离线镜像，需要把镜像导入所有可能运行初始化 Job 的节点：

```bash
ctr -n k8s.io images import mysql-pxc-init-1.0.0.tar
```

首次 `helm install` 时，初始化 Job 会按 `databases` 列表顺序执行：

1. 等待 `pxc-cluster-proxysql` 的 3306 端口可连接；
2. 对每个库执行 `CREATE DATABASE IF NOT EXISTS`；
3. 从初始化镜像读取对应 SQL 文件并导入；
4. 上一个库成功后再处理下一个库。

每个 SQL 文件只需要写本库的表、索引和初始化数据，不必重复写 `CREATE DATABASE`。

注意事项：

- SQL 文件不再进入 ConfigMap，不受 ConfigMap 约 1MiB 限制；
- 初始化镜像本身仍会随 SQL 文件变大，需要纳入离线镜像存储和传输规划；
- 初始化 Job 只在 Helm Release 首次安装时执行，普通 `helm upgrade` 不重复导入；
- `backoffLimit: 0` 防止大 SQL 导入部分成功后自动从头重试；
- 建表和初始化数据建议使用幂等语句；
- 新增数据库时，将 SQL 文件加入 `init-image/sql/`，重新构建镜像并更新镜像 Tag 和 `databases` 列表。

查看日志：

```bash
kubectl logs -n ai job/pxc-cluster-init-sql
```

关闭自动初始化：

```yaml
initSql:
  enabled: false
```



### Kubernetes 集群内

```text
pxc-cluster-proxysql.pxc-prod.svc.cluster.local:3306
```

### Kubernetes 集群外

默认创建固定 NodePort Service：

```text
<任意 Kubernetes 节点 IP>:30306
```

例如：

```text
192.168.104.175:30306
```

相关配置：

```yaml
externalAccess:
  enabled: true
  type: NodePort
  nodePort: 30306

networkPolicy:
  externalCIDRs:
    - 192.168.104.0/24
```

`externalCIDRs` 必须按实际外部客户端来源网段修改，同时还要确认节点防火墙允许该来源访问 TCP 30306。不要在生产环境直接配置 `0.0.0.0/0`。


允许其他命名空间访问：

```bash
kubectl label namespace <业务命名空间> mysql-client-access=true --overwrite
```

## 卸载

必须使用 Bash。默认保留 PVC：

```bash
bash ./uninstall.sh
```

确认数据已备份且不再需要时，删除 PXC 数据 PVC：

```bash
DELETE_PVC=true bash ./uninstall.sh
```

脚本会先在 Operator 仍运行时删除 PXC CR，由 Operator 按顺序停止 PXC/ProxySQL Pod，然后再卸载 Helm Release；请勿先手工执行 `helm uninstall`，否则 CR 可能卡在 `delete-pxc-pods-in-order` finalizer，PVC 也会一直处于 `Terminating`。

默认等待 15 分钟，可按环境调整：

```bash
UNINSTALL_TIMEOUT=30m DELETE_PVC=true bash ./uninstall.sh
```

如果出现 `context deadline exceeded`，先检查：

```bash
kubectl get pxc,pod,pvc -n ai | grep pxc-cluster
kubectl get pxc pxc-cluster -n ai -o jsonpath='{.metadata.finalizers}'
```

> `datadir-pxc-cluster-pxc-*` 保存实际 MySQL 业务数据，删除后不可恢复。
