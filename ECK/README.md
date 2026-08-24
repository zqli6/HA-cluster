# ECK Elasticsearch 部署指南（SWR 环境）

## 版本信息

| 组件 | 版本 | 镜像 |
|------|------|------|
| ECK Operator | 2.16.1 | swr.cn-southwest-2.myhuaweicloud.com/zqli/docker.elastic.co/eck/eck-operator:2.16.1 |
| Elasticsearch | 8.19.18 | swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch-ik:8.19.18 |

内置插件：analysis-ik（中文分词）、repository-s3（如需 MinIO/S3 备份需构建时加入）

## 构建自定义 ES 镜像

基础镜像加装 IK 分词和 S3 快照插件。

插件地址：
- IK 分词：https://github.com/infinilabs/analysis-ik
- S3 快照：ES 内置，需显式 install

### 方式一：在线构建（可访问 GitHub）

```dockerfile
# Dockerfile
FROM swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch:8.19.18

# IK 中文分词插件
RUN bin/elasticsearch-plugin install --batch \
    https://github.com/infinilabs/analysis-ik/releases/download/v8.19.18/elasticsearch-analysis-ik-8.19.18.zip

# S3 快照插件（备份到 MinIO/OBS/S3）
RUN bin/elasticsearch-plugin install --batch repository-s3
```

构建并推送：
```bash
docker build -t swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch-ik:8.19.18 .
docker push swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch-ik:8.19.18
```

### 方式二：离线构建（无法访问外网）

提前下载插件包放在 Dockerfile 同级目录：
- `elasticsearch-analysis-ik-8.19.18.zip`
- `repository-s3-8.19.18.zip`（从有网环境的 ES 中 `bin/elasticsearch-plugin install repository-s3` 后从 plugins 目录打包）

```dockerfile
# Dockerfile
FROM swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch:8.19.18

COPY elasticsearch-analysis-ik-8.19.18.zip /tmp/
COPY repository-s3-8.19.18.zip /tmp/

RUN bin/elasticsearch-plugin install --batch file:///tmp/elasticsearch-analysis-ik-8.19.18.zip \
    && bin/elasticsearch-plugin install --batch file:///tmp/repository-s3-8.19.18.zip \
    && rm -f /tmp/*.zip
```

### 方式三：仅 IK 分词（不需要 S3 备份）

```dockerfile
FROM swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch:8.19.18

RUN bin/elasticsearch-plugin install --batch \
    https://github.com/infinilabs/analysis-ik/releases/download/v8.19.18/elasticsearch-analysis-ik-8.19.18.zip
```

### 7.x 版本构建（兼容旧集群）

```dockerfile
FROM swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch:7.17.9

RUN bin/elasticsearch-plugin install --batch \
    https://github.com/infinilabs/analysis-ik/releases/download/v7.17.9/elasticsearch-analysis-ik-7.17.9.zip \
    && bin/elasticsearch-plugin install --batch repository-s3
```

### 验证插件

```bash
# 查看已安装插件
kubectl exec elasticsearch-es-data-0 -n <your-ns> -c elasticsearch -- bin/elasticsearch-plugin list
# 预期输出：
# analysis-ik
# repository-s3
```

### 配置 S3/MinIO 快照仓库

安装 `repository-s3` 插件后，配置备份到 MinIO：

```bash
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')

# 注册 S3 快照仓库
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/_snapshot/minio_backup' \
  -H 'Content-Type: application/json' \
  -d '{
    "type": "s3",
    "settings": {
      "bucket": "es-backup",
      "endpoint": "minio.ai.svc:9000",
      "protocol": "http",
      "path_style_access": true
    }
  }'

# 创建快照
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/_snapshot/minio_backup/snap_20260817?wait_for_completion=true'
```

S3 凭证需通过 ES keystore 配置（在镜像构建时或启动后）：
```bash
# 方式一：构建镜像时写入（适合固定凭证）
# Dockerfile 中追加：
# RUN echo "YOUR_ACCESS_KEY" | bin/elasticsearch-keystore add -f s3.client.default.access_key
# RUN echo "YOUR_SECRET_KEY" | bin/elasticsearch-keystore add -f s3.client.default.secret_key

# 方式二：运行时配置（每个 Pod 执行）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -c elasticsearch -- \
  bash -c 'echo "YOUR_ACCESS_KEY" | bin/elasticsearch-keystore add -f s3.client.default.access_key'
kubectl exec elasticsearch-es-data-0 -n <your-ns> -c elasticsearch -- \
  bash -c 'echo "YOUR_SECRET_KEY" | bin/elasticsearch-keystore add -f s3.client.default.secret_key'

# 重载 keystore（无需重启）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X POST 'http://localhost:9200/_nodes/reload_secure_settings'
```

## 部署步骤

### 1. 安装 CRD 和 Operator

```bash
kubectl create -f crds.yaml
kubectl apply -f operator.yaml
```

### 2. 创建 SWR 镜像拉取凭证

```bash
# elastic-system 命名空间（Operator 使用）
kubectl create secret docker-registry swr-auth -n elastic-system \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username=cn-southwest-2@HST3W3J1RZ2K6C17HC7Q \
  --docker-password=788270461b464f62be4fce09e7aace4c2baf17dd3f9ebc03419a8783cb380aac

kubectl patch serviceaccount elastic-operator -n elastic-system \
  -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'

# ES 集群命名空间（按实际替换 <your-ns>）
kubectl create secret docker-registry swr-auth -n <your-ns> \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username=cn-southwest-2@HST3W3J1RZ2K6C17HC7Q \
  --docker-password=788270461b464f62be4fce09e7aace4c2baf17dd3f9ebc03419a8783cb380aac

kubectl patch serviceaccount default -n <your-ns> \
  -p '{"imagePullSecrets": [{"name": "swr-auth"}]}'
```

注意：此为临时 AK/SK，按需更换。

### 3. 等待 Operator 就绪

```bash
kubectl get pods -n elastic-system
# 确认 elastic-operator-0 为 Running 状态
```

### 4. 部署 ES 集群

根据规模选择对应的 CR 文件（见下方规模选型）：

```bash
# 小规模（全角色 3 节点）
kubectl apply -f cr-data-only.yaml

# 中大规模（Master + Data 分离）
kubectl apply -f cr.yaml
```

### 5. 密码管理

ECK 自动生成 elastic 用户密码：

```bash
# 查看密码
kubectl get secret elasticsearch-es-elastic-user -n <your-ns> \
  -o go-template='{{.data.elastic | base64decode}}'
```

自定义密码（在 apply cr.yaml 之前执行）：

```bash
kubectl create secret generic elasticsearch-es-elastic-user -n <your-ns> \
  --from-literal=elastic='YOUR_PASSWORD'
```

### 6. 验证

```bash
kubectl get elasticsearch -n <your-ns>
kubectl get pods -n <your-ns> -l elasticsearch.k8s.elastic.co/cluster-name=elasticsearch

# 测试连接
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cluster/health?pretty
```



## 构建ik分词器es镜像

插件网址：https://github.com/infinilabs/analysis-ik
### 直接能访问该网址
```
# 官方推荐：构建时直接从 GitHub 下载 IK 插件
# FROM elasticsearch:7.17.9
# 推荐使用Lzq SWR镜像
FROM swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch:7.17.9

# 使用官方迁移后的新项目地址下载 v7.17.9 插件
RUN bin/elasticsearch-plugin install --batch \
    https://github.com/infinilabs/analysis-ik/releases/download/v7.17.9/elasticsearch-analysis-ik-7.17.9.zip
```

### 不能直接访问  
提前下载好插件文件并放在 Dockerfile 同级目录下
```
# 适用于网络受限环境：使用本地已下载好的插件文件
FROM elasticsearch:7.17.9

# 将本地的插件包复制到镜像内
COPY elasticsearch-analysis-ik-7.17.9.zip /tmp/

# 从本地文件安装插件
RUN bin/elasticsearch-plugin install --batch file:///tmp/elasticsearch-analysis-ik-7.17.9.zip \
    && rm -f /tmp/elasticsearch-analysis-ik-7.17.9.zip
```





## 规模选型与参数配置

### 小型：测试/开发/POC（< 10GB 数据）

使用 `cr-data-only.yaml`，3 个全角色节点。

| 参数 | 值 |
|------|-----|
| 节点数 | 3 |
| 角色 | master + data + ingest |
| CPU (req/limit) | 1/2 |
| 内存 (req/limit) | 2Gi/4Gi |
| JVM Heap | 1g |
| 存储 | 50Gi |

cr-data-only.yaml 关键配置：
```yaml
nodeSets:
- name: data
  count: 3
  config:
    node.roles: ["master", "data", "ingest"]
    node.store.allow_mmap: false
  podTemplate:
    spec:
      containers:
      - name: elasticsearch
        env:
        - name: ES_JAVA_OPTS
          value: "-Xms1g -Xmx1g"
        resources:
          requests:
            cpu: 1
            memory: 2Gi
          limits:
            cpu: 2
            memory: 4Gi
  volumeClaimTemplates:
  - metadata:
      name: elasticsearch-data
    spec:
      storageClassName: ""
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: 50Gi
```

### 中型：轻量生产（10~200GB 数据）

使用 `cr-data-only.yaml`（调大资源），或切换到 `cr.yaml` 角色分离。

| 参数 | 全角色模式 | Master+Data 分离 |
|------|-----------|-----------------|
| 节点数 | 3 | 3 Master + 3 Data |
| CPU (req/limit) | 2/4 | Master: 1/2, Data: 2/4 |
| 内存 (req/limit) | 4Gi/8Gi | Master: 2Gi/4Gi, Data: 4Gi/8Gi |
| JVM Heap | 2g | Master: 1g, Data: 2g |
| 存储 | 200Gi | Master: 20Gi, Data: 200Gi |

cr.yaml 关键配置：
```yaml
nodeSets:
- name: master
  count: 3
  config:
    node.roles: ["master"]
    node.store.allow_mmap: false
  podTemplate:
    spec:
      containers:
      - name: elasticsearch
        env:
        - name: ES_JAVA_OPTS
          value: "-Xms1g -Xmx1g"
        resources:
          requests:
            cpu: 1
            memory: 2Gi
          limits:
            cpu: 2
            memory: 4Gi
  volumeClaimTemplates:
  - metadata:
      name: elasticsearch-data
    spec:
      storageClassName: ""
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: 20Gi
- name: data
  count: 3
  config:
    node.roles: ["data", "ingest"]
    node.store.allow_mmap: false
  podTemplate:
    spec:
      containers:
      - name: elasticsearch
        env:
        - name: ES_JAVA_OPTS
          value: "-Xms2g -Xmx2g"
        resources:
          requests:
            cpu: 2
            memory: 4Gi
          limits:
            cpu: 4
            memory: 8Gi
  volumeClaimTemplates:
  - metadata:
      name: elasticsearch-data
    spec:
      storageClassName: ""
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: 200Gi
```

### 大型：高负载生产（200GB~2TB 数据）

Master + Data 分离，Data 节点扩展到 6~12 个，加大资源。

| 参数 | 值 |
|------|-----|
| Master | 3 节点, 2C/4Gi, JVM 2g, 20Gi |
| Data | 6~12 节点, 4C/16Gi, JVM 8g, 500Gi~1Ti |
| Coordinating（可选） | 2 节点, 4C/8Gi, JVM 4g |

```yaml
nodeSets:
- name: master
  count: 3
  config:
    node.roles: ["master"]
  podTemplate:
    spec:
      containers:
      - name: elasticsearch
        env:
        - name: ES_JAVA_OPTS
          value: "-Xms2g -Xmx2g"
        resources:
          requests:
            cpu: 2
            memory: 4Gi
          limits:
            cpu: 4
            memory: 8Gi
  volumeClaimTemplates:
  - metadata:
      name: elasticsearch-data
    spec:
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: 20Gi
- name: data
  count: 6
  config:
    node.roles: ["data", "ingest"]
  podTemplate:
    spec:
      containers:
      - name: elasticsearch
        env:
        - name: ES_JAVA_OPTS
          value: "-Xms8g -Xmx8g"
        resources:
          requests:
            cpu: 4
            memory: 16Gi
          limits:
            cpu: 8
            memory: 32Gi
  volumeClaimTemplates:
  - metadata:
      name: elasticsearch-data
    spec:
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: 1Ti
- name: coordinating
  count: 2
  config:
    node.roles: []
  podTemplate:
    spec:
      containers:
      - name: elasticsearch
        env:
        - name: ES_JAVA_OPTS
          value: "-Xms4g -Xmx4g"
        resources:
          requests:
            cpu: 4
            memory: 8Gi
          limits:
            cpu: 8
            memory: 16Gi
```

## 调优参数

### JVM 调优

| 原则 | 说明 |
|------|------|
| Heap = 50% 物理内存 | 另外 50% 留给 Lucene page cache |
| Heap ≤ 31GB | 超过 31GB 后 JVM 压缩指针(CompressedOops)失效，性能反而下降 |
| Xms = Xmx | 避免运行时频繁 GC 调整堆大小 |

### 内核参数（宿主机）

```bash
# 必须设置，否则 ES 启动报错或性能差
sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" >> /etc/sysctl.conf

# 如果宿主机无法修改，CR 中设置：
# node.store.allow_mmap: false （性能有损，但可用）
```

### 存储选择

| 存储类型 | 适用场景 |
|----------|----------|
| 本地 SSD (hostPath) | 性能最优，但 Pod 漂移后数据丢失 |
| Ceph RBD | 生产推荐，数据持久 + 高可用 |
| NFS | 可用但性能差，不推荐做 data 盘 |
| 云盘 (EVS) | 华为云环境推荐 |

### 分片和副本建议

| 数据量 | 主分片数 | 副本数 | 说明 |
|--------|----------|--------|------|
| < 10GB | 1 | 1 | 小索引无需多分片 |
| 10~50GB | 3 | 1 | 每分片 10~15GB |
| 50~200GB | 5~10 | 1 | 每分片 20~30GB |
| > 200GB | 数据量/30GB | 1~2 | 单分片不超过 50GB |

### TLS 配置

当前已关闭 HTTP TLS 方便开发调试：

```yaml
spec:
  http:
    tls:
      selfSignedCertificate:
        disabled: true
```

生产环境建议开启（删除上面的配置即可，ECK 自动管理证书）。

## 常用运维命令

```bash
# 查看集群状态
kubectl get elasticsearch -n <your-ns>

# 查看所有 ES Pod
kubectl get pods -n <your-ns> -l elasticsearch.k8s.elastic.co/cluster-name=elasticsearch

# 查看集群健康
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cluster/health?pretty

# 查看索引列表
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cat/indices?v

# 查看节点资源使用
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cat/nodes?v&h=name,role,heap.percent,disk.used_percent,cpu

# 扩容 data 节点（修改 CR 的 count）
kubectl edit elasticsearch elasticsearch -n <your-ns>
# 修改 data nodeSet 的 count: 3 → count: 5

# 查看 Operator 日志
kubectl logs elastic-operator-0 -n elastic-system --tail=50
```

## ECK Operator 运维

### Operator 状态检查

```bash
# Pod 状态
kubectl get pods -n elastic-system

# Operator 日志（看最近的 reconcile 行为）
kubectl logs elastic-operator-0 -n elastic-system --tail=100

# 查看 Operator 管理的所有 ES 集群
kubectl get elasticsearch --all-namespaces

# 查看 Operator 版本
kubectl get statefulset elastic-operator -n elastic-system -o jsonpath='{.spec.template.spec.containers[0].image}'
```

### Operator 重启

```bash
# 正常重启（删 Pod，StatefulSet 会自动重建）
kubectl delete pod elastic-operator-0 -n elastic-system

# 查看重启原因
kubectl describe pod elastic-operator-0 -n elastic-system | grep -A5 "Last State"
```

### Operator 升级

```bash
# 先更新 CRD，再更新 Operator
kubectl replace -f crds.yaml
kubectl apply -f operator.yaml

# 验证新版本
kubectl get pod elastic-operator-0 -n elastic-system -o jsonpath='{.spec.containers[0].image}'
```

### Operator 日志级别调整

```bash
# 临时调高日志级别排查问题
kubectl patch statefulset elastic-operator -n elastic-system --type='json' \
  -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--log-verbosity=1"}]'
```

## ES 集群运维

### 集群健康与状态

```bash
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')

# 集群健康（green/yellow/red）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cluster/health?pretty

# 节点列表及角色
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/nodes?v&h=name,role,heap.percent,disk.used_percent,cpu,load_1m'

# 索引列表及大小
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/indices?v&s=store.size:desc'

# 分片分配情况
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/shards?v&s=store:desc'

# 查看未分配分片的原因
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cluster/allocation/explain?pretty'
```

### 扩缩容

```bash
# 扩容 data 节点：修改 CR 中 count 字段
kubectl edit elasticsearch elasticsearch -n <your-ns>
# 找到 name: data 的 nodeSet，修改 count: 3 → count: 5
# 保存后 Operator 自动创建新节点

# 验证扩容进度
kubectl get pods -n <your-ns> -l elasticsearch.k8s.elastic.co/cluster-name=elasticsearch -w

# 缩容前先排空节点数据（避免数据丢失）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/_cluster/settings' \
  -H 'Content-Type: application/json' \
  -d '{"transient":{"cluster.routing.allocation.exclude._name":"elasticsearch-es-data-4"}}'
# 等待分片迁移完毕后再修改 count
```

### 滚动重启

```bash
# ECK 方式：给 CR 加 annotation 触发滚动重启
kubectl annotate elasticsearch elasticsearch -n <your-ns> \
  eck.k8s.elastic.co/restart=true --overwrite

# 手动逐个重启（不推荐，ECK 会自动 reconcile）
kubectl delete pod elasticsearch-es-data-0 -n <your-ns>
# 等 green 后再删下一个
```

### 配置变更

```bash
# 修改 JVM 参数
kubectl edit elasticsearch elasticsearch -n <your-ns>
# 修改 ES_JAVA_OPTS，保存后 Operator 自动滚动重启

# 修改 ES 配置（如增加 node.roles）
# 直接编辑 CR 的 config 字段，Operator 自动处理
```

### 索引管理

```bash
# 创建索引
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/my-index' \
  -H 'Content-Type: application/json' \
  -d '{"settings":{"number_of_shards":3,"number_of_replicas":1}}'

# 删除索引
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X DELETE 'http://localhost:9200/my-index'

# 强制合并（减少 segment，释放磁盘）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X POST 'http://localhost:9200/my-index/_forcemerge?max_num_segments=1'

# 关闭索引（不删除但释放内存）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X POST 'http://localhost:9200/my-index/_close'
```

## 常见问题排查

### 1. Pod 启动失败：ImagePullBackOff

原因：SWR 镜像拉取凭证缺失或过期。

```bash
# 检查 Pod 事件
kubectl describe pod <pod-name> -n <your-ns> | grep -A5 Events

# 解决：创建/更新 imagePullSecret
kubectl create secret docker-registry swr-auth -n <your-ns> \
  --docker-server=swr.cn-southwest-2.myhuaweicloud.com \
  --docker-username=cn-southwest-2@HST3W3J1RZ2K6C17HC7Q \
  --docker-password=788270461b464f62be4fce09e7aace4c2baf17dd3f9ebc03419a8783cb380aac \
  --dry-run=client -o yaml | kubectl apply -f -

# 绑定 SA 后删除 Pod 让其重建
kubectl delete pod <pod-name> -n <your-ns>
```

### 2. Pod 启动失败：CrashLoopBackOff

原因：通常是 JVM 内存不足或配置错误。

```bash
# 查看 Pod 日志
kubectl logs <pod-name> -n <your-ns> -c elasticsearch --previous

# 常见原因：
# - JVM heap 超过容器 memory limit → 降低 Xmx 或加大 memory limit
# - vm.max_map_count 不足 → 宿主机执行 sysctl -w vm.max_map_count=262144
# - 磁盘空间不足 → 检查 PVC 使用率
```

### 3. 集群状态 Yellow

原因：有未分配的副本分片（通常是节点数不够）。

```bash
# 查看未分配分片
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/shards?v&h=index,shard,prirep,state,unassigned.reason' | grep UNASSIGNED

# 常见解决：
# - 节点数 < 副本数+1 → 扩容或降低副本数
# - 磁盘水位线超限 → 清理数据或扩容存储
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/allocation?v'
```

### 4. 集群状态 Red

原因：有主分片丢失，数据不可用。

```bash
# 找到哪些索引是 red
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/indices?v&health=red'

# 检查是否有节点挂了
kubectl get pods -n <your-ns> -l elasticsearch.k8s.elastic.co/cluster-name=elasticsearch

# 如果节点 PVC 数据还在，重建 Pod 即可恢复
kubectl delete pod <down-pod> -n <your-ns>

# 如果数据确实丢失，尝试从副本恢复
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X POST 'http://localhost:9200/_cluster/reroute?retry_failed=true'
```

### 5. 磁盘水位线告警

ES 磁盘使用超过 85% 停止分配新分片，超过 90% 尝试迁移分片。

```bash
# 查看磁盘使用
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/allocation?v'

# 临时调高水位线（应急）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/_cluster/settings' \
  -H 'Content-Type: application/json' \
  -d '{"transient":{"cluster.routing.allocation.disk.watermark.low":"90%","cluster.routing.allocation.disk.watermark.high":"95%"}}'

# 根本解决：扩容 PVC 或清理旧索引
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X DELETE 'http://localhost:9200/old-index-2025*'
```

### 6. Operator 无法 reconcile（卡住不动）

```bash
# 查看 Operator 日志中的错误
kubectl logs elastic-operator-0 -n elastic-system --tail=200 | grep -i error

# 常见原因：
# - RBAC 权限不足 → 检查 ClusterRole
# - CRD 版本不匹配 → 重新 apply crds.yaml
# - Webhook 证书过期 → 重启 Operator

# 重启 Operator
kubectl delete pod elastic-operator-0 -n elastic-system
```

### 7. ES 节点 OOMKilled

```bash
# 检查是否被 K8s OOM
kubectl describe pod <pod-name> -n <your-ns> | grep -i oom

# 解决：JVM heap + 其他开销必须 < container memory limit
# 经验公式：memory limit = JVM heap * 2 + 500Mi
# 例如 Xmx=2g → limit 至少 4.5Gi
```

### 8. ServiceAccount 找不到（patch 报错）

```bash
# 先查看命名空间里有哪些 SA
kubectl get sa -n <your-ns>

# ECK 创建的 SA 命名规则：
# - Operator: elastic-operator（在 elastic-system 命名空间）
# - ES Pod: default（在 ES 集群所在命名空间）
```

### 9. 密码忘记/重置

```bash
# 查看当前密码
kubectl get secret elasticsearch-es-elastic-user -n <your-ns> \
  -o go-template='{{.data.elastic | base64decode}}'

# 重置密码（删除 secret，ECK 会重新生成）
kubectl delete secret elasticsearch-es-elastic-user -n <your-ns>
# 等几秒 Operator 重新生成，然后查看新密码
```

### 10. 节点加入集群超时

```bash
# 检查 transport 端口(9300) 连通性
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s telnet://elasticsearch-es-master-0.elasticsearch-es-master.ai.svc:9300

# 检查 discovery 配置
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  cat /usr/share/elasticsearch/config/elasticsearch.yml | grep discovery

# 常见原因：网络策略阻断、DNS 解析失败
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- nslookup elasticsearch-es-master-0
```

## 文件清单

| 文件 | 用途 |
|------|------|
| crds.yaml | ECK CRD 定义 |
| operator.yaml | ECK Operator 部署 |
| cr.yaml | 生产模式：3 Master + 3 Data |
| cr-data-only.yaml | 简化模式：3 全角色节点 |
| kibana-cr.yaml | Kibana 部署（可选） |
| README-architecture.md | 架构原理文档 |
| README-deploy.md | 本部署文档 |
