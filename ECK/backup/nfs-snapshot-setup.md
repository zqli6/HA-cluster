# Elasticsearch NFS Snapshot 备份仓库配置示例

> 用途：给 ECK Elasticsearch（cr.yaml）增加 NFS 共享仓库，用于官方 Snapshot 备份。
> 前提：已有可被所有 K8s 节点访问的 NFS Server 与导出目录。

## 一、NFS Server 端准备

假设 NFS Server = `192.168.1.50`，导出目录 = `/data/nfs/elasticsearch-snapshot`。

```bash
# 1. 创建目录（ES 容器通常以 UID/GID 1000 运行）
mkdir -p /data/nfs/elasticsearch-snapshot
chown -R 1000:1000 /data/nfs/elasticsearch-snapshot
chmod 0770 /data/nfs/elasticsearch-snapshot

# 2. 导出（/etc/exports）
echo '/data/nfs/elasticsearch-snapshot *(rw,sync,no_subtree_check)' >> /etc/exports
exportfs -rav
```

> 网段请按实际收紧，例如 `192.168.1.0/24(rw,sync,no_subtree_check)`。
> 不要用 `no_root_squash`；关键是 UID/GID 1000 有写权限。

## 二、方式 A：NFS StorageClass 动态创建 PVC（推荐，你已有 SC）

```yaml
# es-snapshot-pvc.yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: es-snapshot-pvc
  namespace: <your-ns>
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: <你的-nfs-sc>
  resources:
    requests:
      storage: 500Gi
```

```bash
kubectl apply -f es-snapshot-pvc.yaml
kubectl get pvc es-snapshot-pvc -n <your-ns>
# 必须看到 STATUS=Bound，且 accessModes 含 ReadWriteMany
```

## 三、方式 B：直接挂载 NFS export（无需 StorageClass）

跳过 PVC，直接在 ECK `podTemplate` 里用 `nfs` 卷。

## 四、修改 ECK cr.yaml（master 和 data 都要加）

两个 nodeSet 都要：`config.path.repo` + `podTemplate` 挂载同一个卷。

### master nodeSet 片段

```yaml
  - name: master
    count: 3
    config:
      node.roles: ["master"]
      node.store.allow_mmap: false
      path.repo:
        - /mnt/es-snapshots
    podTemplate:
      spec:
        containers:
        - name: elasticsearch
          env:
          - name: ES_JAVA_OPTS
            value: "-Xms2g -Xmx2g"
          resources:
            requests:
              cpu: 500m
              memory: 6Gi
          volumeMounts:
          - name: es-snapshot-volume
            mountPath: /mnt/es-snapshots
        volumes:
        - name: es-snapshot-volume
          persistentVolumeClaim:
            claimName: es-snapshot-pvc
    volumeClaimTemplates:
    - metadata:
        name: elasticsearch-data
      spec:
        storageClassName: ""
        accessModes:
        - ReadWriteOnce
        resources:
          requests:
            storage: 50Gi
```

### data nodeSet 片段

```yaml
  - name: data
    count: 3
    config:
      node.roles: ["data", "ingest"]
      node.store.allow_mmap: false
      path.repo:
        - /mnt/es-snapshots
    podTemplate:
      spec:
        containers:
        - name: elasticsearch
          env:
          - name: ES_JAVA_OPTS
            value: "-Xms4g -Xmx4g"
          resources:
            requests:
              cpu: 1
              memory: 8Gi
          volumeMounts:
          - name: es-snapshot-volume
            mountPath: /mnt/es-snapshots
        volumes:
        - name: es-snapshot-volume
          persistentVolumeClaim:
            claimName: es-snapshot-pvc
    volumeClaimTemplates:
    - metadata:
        name: elasticsearch-data
      spec:
        storageClassName: ""
        accessModes:
        - ReadWriteOnce
        resources:
          requests:
            storage: 50Gi
```

> 若用方式 B（直接 NFS），把 `volumes` 里的 `persistentVolumeClaim` 换成：
>
> ```yaml
>         - name: es-snapshot-volume
>           nfs:
>             server: 192.168.1.50
>             path: /data/nfs/elasticsearch-snapshot
>             readOnly: false
> ```

## 五、应用并等待滚动更新

```bash
kubectl apply -f cr.yaml
kubectl get pods -n <your-ns> -l elasticsearch.k8s.elastic.co/cluster-name=elasticsearch -o wide -w
```

> ECK 会按 nodeSet 滚动重启 Pod，逐个替换，保持集群可用。等所有 Pod 回到 Running/Ready。

## 六、验证挂载与写权限

```bash
# 每个 nodeSet 至少验一个 Pod（master 和 data 都要）
kubectl exec -n <your-ns> elasticsearch-es-data-0 -c elasticsearch -- \
  bash -c 'ls -ld /mnt/es-snapshots && touch /mnt/es-snapshots/write-test && rm -f /mnt/es-snapshots/write-test'

kubectl exec -n <your-ns> elasticsearch-es-master-0 -c elasticsearch -- \
  bash -c 'ls -ld /mnt/es-snapshots && touch /mnt/es-snapshots/write-test && rm -f /mnt/es-snapshots/write-test'
```

## 七、注册并验证仓库

```bash
ES_PASS='你的密码'

kubectl exec -n <your-ns> elasticsearch-es-data-0 -c elasticsearch -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT \
  'http://localhost:9200/_snapshot/nfs_backup' \
  -H 'Content-Type: application/json' \
  -d '{"type":"fs","settings":{"location":"nfs_backup","compress":true}}'

# 必须验证所有节点可访问
kubectl exec -n <your-ns> elasticsearch-es-data-0 -c elasticsearch -- \
  curl -s -u "elastic:${ES_PASS}" -X POST \
  'http://localhost:9200/_snapshot/nfs_backup/_verify?pretty'
```

> `location: "nfs_backup"` 对应 Pod 内 `/mnt/es-snapshots/nfs_backup`，ES 会自动创建，无需手动 mkdir。
> `_verify` 结果应包含多个节点，不是只有执行命令的那个 Pod。

## 八、用脚本备份

```bash
./es-backup.sh backup --mode snapshot --snapshot-repo nfs_backup --eck -n <your-ns>
# 保留 7 天：默认 RETENTION_DAYS=7，会通过 ES Delete API 清理过期快照
```

## 关键注意事项

1. `path.repo` 与 `mountPath` 必须完全一致（`/mnt/es-snapshots`）。
2. 不要手动 `rm -rf` NFS 仓库里的文件——快照是增量的，必须用 ES Delete API。
3. 不要把这个目录用作 ES `path.data`。
4. 每个 nodeSet（master/data）都要挂载，缺一个节点就无法验证通过。
5. UID/GID 1000 必须有写权限，否则 `_verify` 会报权限错误。
