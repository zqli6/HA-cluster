# ECK Elasticsearch 部署指南

## 版本信息

| 组件 | 版本 | 镜像 |
|------|------|------|
| ECK Operator | 2.16.1 | docker.elastic.co/eck/eck-operator:2.16.1 |
| Elasticsearch | 8.19.18 | docker.elastic.co/elasticsearch/elasticsearch:8.19.18 |

## 构建自定义 ES 镜像

基础镜像加装 IK 分词和 S3 快照插件。

插件地址：
- IK 分词：https://github.com/infinilabs/analysis-ik
- S3 快照：ES 内置，需显式 install

### 方式一：在线构建（可访问 GitHub）

```dockerfile
FROM docker.elastic.co/elasticsearch/elasticsearch:8.19.18

# IK 中文分词插件
RUN bin/elasticsearch-plugin install --batch \
    https://github.com/infinilabs/analysis-ik/releases/download/v8.19.18/elasticsearch-analysis-ik-8.19.18.zip

# S3 快照插件（备份到 MinIO/OBS/S3）
RUN bin/elasticsearch-plugin install --batch repository-s3
```

### 方式二：离线构建（无法访问外网）

提前下载插件包放在 Dockerfile 同级目录：

```dockerfile
FROM docker.elastic.co/elasticsearch/elasticsearch:8.19.18

COPY elasticsearch-analysis-ik-8.19.18.zip /tmp/
COPY repository-s3-8.19.18.zip /tmp/

RUN bin/elasticsearch-plugin install --batch file:///tmp/elasticsearch-analysis-ik-8.19.18.zip \
    && bin/elasticsearch-plugin install --batch file:///tmp/repository-s3-8.19.18.zip \
    && rm -f /tmp/*.zip
```

### 方式三：仅 IK 分词（不需要 S3 备份）

```dockerfile
FROM docker.elastic.co/elasticsearch/elasticsearch:8.19.18

RUN bin/elasticsearch-plugin install --batch \
    https://github.com/infinilabs/analysis-ik/releases/download/v8.19.18/elasticsearch-analysis-ik-8.19.18.zip
```

### 7.x 版本构建

```dockerfile
FROM docker.elastic.co/elasticsearch/elasticsearch:7.17.9

RUN bin/elasticsearch-plugin install --batch \
    https://github.com/infinilabs/analysis-ik/releases/download/v7.17.9/elasticsearch-analysis-ik-7.17.9.zip \
    && bin/elasticsearch-plugin install --batch repository-s3
```

### 验证插件

```bash
kubectl exec elasticsearch-es-data-0 -n <your-ns> -c elasticsearch -- bin/elasticsearch-plugin list
# 预期：analysis-ik, repository-s3
```

### 配置 S3/MinIO 快照仓库

```bash
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')

# 注册仓库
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

# S3 凭证配置（每个 Pod 执行）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -c elasticsearch -- \
  bash -c 'echo "YOUR_ACCESS_KEY" | bin/elasticsearch-keystore add -f s3.client.default.access_key'
kubectl exec elasticsearch-es-data-0 -n <your-ns> -c elasticsearch -- \
  bash -c 'echo "YOUR_SECRET_KEY" | bin/elasticsearch-keystore add -f s3.client.default.secret_key'

# 重载 keystore（无需重启）
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X POST 'http://localhost:9200/_nodes/reload_secure_settings'

# 创建快照
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/_snapshot/minio_backup/snap_20260817?wait_for_completion=true'
```

## 部署步骤

### 1. 安装 CRD 和 Operator

```bash
kubectl create -f crds.yaml
kubectl apply -f operator.yaml
```

### 2. 等待 Operator 就绪

```bash
kubectl get pods -n elastic-system
# 确认 elastic-operator-0 为 Running 状态
```

### 3. 部署 ES 集群

根据规模选择对应的 CR 文件（见下方规模选型）：

```bash
# 小规模（全角色 3 节点）
kubectl apply -f cr-data-only.yaml

# 中大规模（Master + Data 分离）
kubectl apply -f cr.yaml
```

### 4. 密码管理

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

### 5. 验证

```bash
kubectl get elasticsearch -n <your-ns>
kubectl get pods -n <your-ns> -l elasticsearch.k8s.elastic.co/cluster-name=elasticsearch

# 测试连接
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cluster/health?pretty
```

## 规模选型与参数配置

### 小型：测试/开发/POC（< 10GB 数据）

使用 `cr-data-only.yaml`，3 个全角色节点。

| 参数 | 值 |
|------|-----|
| 节点数 | 3 |
| 角色 | master + data + ingest |
| CPU | 1 (requests only) |
| 内存 | 8Gi (requests only) |
| JVM Heap | 4g |
| 存储 | 50Gi |

### 中型：轻量生产（10~200GB 数据）

使用 `cr.yaml`，Master + Data 角色分离。

| 参数 | Master | Data |
|------|--------|------|
| 节点数 | 3 | 3 |
| CPU | 500m | 1 |
| 内存 | 6Gi | 8Gi |
| JVM Heap | 2g | 4g |
| 存储 | 50Gi | 50Gi |

如果数据量较大，调整 Data 节点：
- 存储改为 200Gi~500Gi
- 内存改为 16Gi，JVM 改为 8g
- CPU 改为 2~4

### 大型：高负载生产（200GB~2TB 数据）

在 cr.yaml 基础上扩展 Data 节点数量和资源：

| 参数 | Master | Data | Coordinating（可选） |
|------|--------|------|---------------------|
| 节点数 | 3 | 6~12 | 2 |
| CPU (req/limit) | 2/4 | 4/8 | 4/8 |
| 内存 (req/limit) | 4Gi/8Gi | 16Gi/32Gi | 8Gi/16Gi |
| JVM Heap | 2g | 8g | 4g |
| 存储 | 20Gi | 500Gi~1Ti | 无 |

增加 Coordinating 节点的 CR 片段：
```yaml
- name: coordinating
  count: 2
  config:
    node.roles: []
    node.store.allow_mmap: false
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
| Heap ≤ 31GB | 超过后压缩指针失效，性能下降 |
| Xms = Xmx | 避免运行时频繁调整堆大小 |

### 内核参数（宿主机）

```bash
sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" >> /etc/sysctl.conf

# 无法修改宿主机时，CR 中设置 node.store.allow_mmap: false
```

### TLS 配置

当前已关闭 HTTP TLS：
```yaml
spec:
  http:
    tls:
      selfSignedCertificate:
        disabled: true
```

生产环境建议开启（删除上述配置，ECK 自动管理证书）。

### 分片建议

| 数据量 | 主分片数 | 副本数 |
|--------|----------|--------|
| < 10GB | 1 | 1 |
| 10~50GB | 3 | 1 |
| 50~200GB | 5~10 | 1 |
| > 200GB | 数据量/30GB | 1~2 |

## 常用运维命令

```bash
# 集群健康
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cluster/health?pretty

# 索引列表
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cat/indices?v

# 节点资源
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/nodes?v&h=name,role,heap.percent,disk.used_percent,cpu'

# 扩容 Data 节点
kubectl edit elasticsearch elasticsearch -n <your-ns>
# 修改 data nodeSet 的 count

# Operator 日志
kubectl logs elastic-operator-0 -n elastic-system --tail=50
```

## ECK Operator 运维

### Operator 状态检查

```bash
# Pod 状态
kubectl get pods -n elastic-system

# Operator 日志
kubectl logs elastic-operator-0 -n elastic-system --tail=100

# 查看 Operator 管理的所有 ES 集群
kubectl get elasticsearch --all-namespaces

# 查看 Operator 版本
kubectl get statefulset elastic-operator -n elastic-system -o jsonpath='{.spec.template.spec.containers[0].image}'
```

### Operator 重启

```bash
kubectl delete pod elastic-operator-0 -n elastic-system
```

### Operator 升级

```bash
kubectl replace -f crds.yaml
kubectl apply -f operator.yaml
```

## ES 集群运维

### 集群健康与状态

```bash
ES_PASS=$(kubectl get secret elasticsearch-es-elastic-user -n <your-ns> -o go-template='{{.data.elastic | base64decode}}')

# 集群健康
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" http://localhost:9200/_cluster/health?pretty

# 节点列表
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/nodes?v&h=name,role,heap.percent,disk.used_percent,cpu,load_1m'

# 索引列表
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/indices?v&s=store.size:desc'

# 分片情况
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/shards?v&s=store:desc'

# 未分配分片原因
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cluster/allocation/explain?pretty'
```

### 扩缩容

```bash
# 扩容：修改 CR 中 data nodeSet 的 count
kubectl edit elasticsearch elasticsearch -n <your-ns>

# 缩容前排空节点
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/_cluster/settings' \
  -H 'Content-Type: application/json' \
  -d '{"transient":{"cluster.routing.allocation.exclude._name":"elasticsearch-es-data-4"}}'
```

### 滚动重启

```bash
kubectl annotate elasticsearch elasticsearch -n <your-ns> \
  eck.k8s.elastic.co/restart=true --overwrite
```

## 常见问题排查

### 1. CrashLoopBackOff

```bash
kubectl logs <pod-name> -n <your-ns> -c elasticsearch --previous
# 常见原因：JVM heap > container limit, vm.max_map_count 不足
```

### 2. 集群 Yellow（副本未分配）

```bash
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/shards?v' | grep UNASSIGNED
# 解决：扩容节点或降低副本数
```

### 3. 集群 Red（主分片丢失）

```bash
# 查看 red 索引
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/indices?v&health=red'

# 重建 Pod（PVC 数据还在即可恢复）
kubectl delete pod <down-pod> -n <your-ns>

# 重试分片分配
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X POST 'http://localhost:9200/_cluster/reroute?retry_failed=true'
```

### 4. 磁盘水位线告警

```bash
# 查看磁盘使用
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" 'http://localhost:9200/_cat/allocation?v'

# 临时调高水位线
kubectl exec elasticsearch-es-data-0 -n <your-ns> -- \
  curl -s -u "elastic:${ES_PASS}" -X PUT 'http://localhost:9200/_cluster/settings' \
  -H 'Content-Type: application/json' \
  -d '{"transient":{"cluster.routing.allocation.disk.watermark.low":"90%","cluster.routing.allocation.disk.watermark.high":"95%"}}'
```

### 5. 节点 OOMKilled

```bash
kubectl describe pod <pod-name> -n <your-ns> | grep -i oom
# 解决：memory limit >= JVM heap * 2 + 500Mi
```

### 6. 密码重置

```bash
# 查看密码
kubectl get secret elasticsearch-es-elastic-user -n <your-ns> \
  -o go-template='{{.data.elastic | base64decode}}'

# 重置（删除 secret，Operator 自动重新生成）
kubectl delete secret elasticsearch-es-elastic-user -n <your-ns>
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
