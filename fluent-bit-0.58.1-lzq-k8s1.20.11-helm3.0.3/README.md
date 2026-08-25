# Fluent Bit 0.58.1 · LZQ 部署与原理说明

本目录是 Fluent Bit 官方 Helm Chart 0.58.1 的 LZQ 适配版。

| 项目 | 版本 |
|---|---|
| Helm Chart | 0.58.1 |
| Fluent Bit 镜像 | 5.1.1 |
| 目标 Helm | 3.0.3 |
| 目标 Kubernetes | 1.20+ |
| 部署形态 | DaemonSet |

## 适配环境与 Helm 3.0.3 最小修改

本适配版针对以下环境验证：

```text
操作系统：Linux
Kubernetes：1.20+（当前目标环境为 K8s 1.20 系列）
Helm：v3.0.3
Chart：fluent-bit 0.58.1
Fluent Bit：5.1.1
```

官方 Chart 0.58.1 在 Helm 3.0.3 执行 `helm lint` 时，会因为旧 Helm 对空值比较的处理方式不同而报错：

```text
error calling ne: invalid type for comparison
```

涉及的原始模板判断是：

```gotemplate
{{- if ne .Values.serviceAccount.automountServiceAccountToken nil }}
```

本适配版只在以下两个模板删除了这段 `ne ... nil` 判断：

```text
templates/serviceaccount.yaml
templates/_pod.tpl
```

删除后，ServiceAccount 和 Pod 仍然使用 Kubernetes 默认的 ServiceAccount Token 自动挂载行为；没有改变 DaemonSet、输入、filter、ES output、RBAC 或其他 Chart 功能。官方默认文件 `values.yaml` 保留不动，环境覆盖写入 `values-lzq.yaml`。

验证命令：

```bash
helm lint . -f values-lzq.yaml
helm template fluent-bit . -n logging -f values-lzq.yaml > fluent-bit-manifest.yaml
```

注意：Helm 3.0.3 不支持新版本 Helm 的部分参数，例如 `helm template --kube-version`；不要因为该参数报错误判 Chart 模板有问题。
## 一、目录说明

```text
Chart.yaml               # Chart 元数据
values.yaml              # 官方默认值，保留，不要删除
values-lzq.yaml         # 本环境覆盖值
README.chart.md         # 官方原始 README
README.md               # 本部署说明
templates/              # 官方模板，仅做 Helm 3.0.3 最小兼容修复
```

`values-lzq.yaml` 不是完整 values 文件，而是覆盖文件。Helm 会先加载 Chart 自带的 `values.yaml`，再使用 `-f values-lzq.yaml` 覆盖同名配置；没有覆盖的配置继续使用默认值。

## 二、日志收集链路

```text
节点上的容器日志
  /var/log/containers/*.log
          |
          v
Fluent Bit DaemonSet（每个节点一个 Pod）
  tail 输入 -> multiline parser -> kubernetes filter -> es output
          |
          v
Elasticsearch
          |
          v
Kibana 查询、筛选和可视化
```

### 2.1 为什么使用 DaemonSet

DaemonSet 会在每个符合调度条件的节点运行一个 Fluent Bit Pod。每个 Pod 挂载本机 `/var/log`，只读取本节点产生的容器日志，因此不会漏采某个节点的日志，也不需要多个 Pod 共享日志目录。

`values-lzq.yaml` 中的：

```yaml
tolerations:
  - operator: Exists
```

允许 Fluent Bit 调度到带有 taint 的节点，例如 master 节点。

### 2.2 输入与 CRI 解析

Chart 0.58.1 默认镜像为 Fluent Bit 5.1.1。当前输入配置使用 Fluent Bit 内置 parser：

```ini
[INPUT]
    Name              tail
    Path              /var/log/containers/*.log
    multiline.parser  docker, cri
    Tag               kube.*
```

`/var/log/containers/*.log` 通常是 Kubernetes 容器日志软链接，实际文件位于 `/var/log/pods`。Chart 默认挂载 `/var/log`，因此可以读取这些日志路径。

`multiline.parser docker, cri` 会使用内置的 Docker/CRI 多行解析器，不再重复定义名为 `cri` 的自定义 parser，避免与 Fluent Bit 5.1.1 内置 parser 重名。

### 2.3 Kubernetes filter

Kubernetes filter 根据日志 tag 和容器日志路径解析 namespace、Pod、容器名等信息，并通过 Kubernetes API 查询 Pod 元数据。Chart 默认创建：

- ServiceAccount
- ClusterRole
- ClusterRoleBinding

ClusterRole 至少需要读取 `namespaces` 和 `pods` 的 `get/list/watch` 权限。不要关闭 `rbac.create`，否则 Kubernetes 元数据补全会失败。

### 2.4 Elasticsearch output

输出使用 Elasticsearch 插件：

```ini
[OUTPUT]
    Name              es
    Match             *
    Host              <ES Service DNS>
    Port              9200
    HTTP_User         elastic
    HTTP_Passwd       ${ES_PASSWORD}
    Logstash_Format   On
    Logstash_Prefix   k8s-logs
```

`Logstash_Format On` 会按日期生成类似以下索引：

```text
k8s-logs-2026.08.25
```

Kibana 中建议使用索引模式：

```text
k8s-logs-*
```

## 三、创建 Elasticsearch Secret

Secret 必须创建在 Fluent Bit 所在的 namespace。本文假设 Fluent Bit 部署在 `logging` namespace：

```bash
kubectl create namespace logging
kubectl -n logging create secret generic fluent-bit-es \
  --from-literal=ES_PASSWORD='<Elasticsearch密码>'
```

检查 Secret 是否存在，但不要直接打印 Secret 内容：

```bash
kubectl get secret fluent-bit-es -n logging
kubectl describe secret fluent-bit-es -n logging
```

生产环境建议避免密码进入 shell history：

```bash
read -s ES_PASSWORD
kubectl -n logging create secret generic fluent-bit-es \
  --from-literal=ES_PASSWORD="$ES_PASSWORD"
unset ES_PASSWORD
```

更新已有 Secret：

```bash
kubectl -n logging create secret generic fluent-bit-es \
  --from-literal=ES_PASSWORD='<新密码>' \
  --dry-run=client -o yaml | kubectl apply -f -
```

## 四、values-lzq.yaml 如何使用 Secret

覆盖文件使用：

```yaml
envFrom:
  - secretRef:
      name: fluent-bit-es
```

输出配置使用：

```ini
HTTP_Passwd       ${ES_PASSWORD}
```

职责划分如下：

- Secret 保存 ES 密码，并注入为 `ES_PASSWORD`；
- ConfigMap 保存 Fluent Bit pipeline 配置；
- Fluent Bit output plugin 初始化时读取环境变量。

Secret 不会被 `helm template` 自动创建，因为它是外部运行时凭据。使用离线 manifest 时，先创建 Secret，再应用 manifest：

```bash
kubectl apply -f fluent-bit-es-secret.yaml
kubectl apply -f fluent-bit-manifest.yaml
```

## 五、部署步骤（推荐顺序）

**必须先创建 `fluent-bit-es` Secret，再执行 Helm 安装。** `values-lzq.yaml` 通过 `envFrom` 引用该 Secret；如果 Secret 不存在，Pod 将无法正确获得 `ES_PASSWORD`。

### 5.1 部署前检查

```bash
ls Chart.yaml values.yaml values-lzq.yaml templates
kubectl config current-context
kubectl version --short
helm version --short
kubectl get svc -A | grep -i elastic
kubectl get pods -A | grep -i elastic
```

确认 `values-lzq.yaml` 中的 ES Service DNS、端口和用户正确：

```yaml
Host              elasticsearch-es-http.ai.svc.cluster.local
Port              9200
HTTP_User         elastic
HTTP_Passwd       ${ES_PASSWORD}
```

如果 ES Service 名称或 namespace 不同，先修改 values 文件再继续。

### 5.2 创建 ES Secret

Secret 必须位于 Fluent Bit 的 `logging` namespace：

```bash
kubectl create namespace logging --dry-run=client -o yaml | kubectl apply -f -

read -s ES_PASSWORD
printf '\\n'
kubectl -n logging create secret generic fluent-bit-es \\
  --from-literal=ES_PASSWORD="$ES_PASSWORD" \\
  --dry-run=client -o yaml | kubectl apply -f -
unset ES_PASSWORD
```

检查 Secret（不要使用 `-o yaml` 打印密码）：

```bash
kubectl get secret fluent-bit-es -n logging
kubectl describe secret fluent-bit-es -n logging
```

### 5.3 Lint、渲染和检查

```bash
helm lint . -f values-lzq.yaml
helm template fluent-bit . \\
  -n logging \\
  -f values-lzq.yaml \\
  > /tmp/fluent-bit-manifest.yaml

grep '^kind:' /tmp/fluent-bit-manifest.yaml
grep 'image:' /tmp/fluent-bit-manifest.yaml
```

预期包含 `ServiceAccount`、`ClusterRole`、`ClusterRoleBinding`、`ConfigMap`、`Service` 和 `DaemonSet`。Secret 是外部运行时凭据，不会由 Helm 自动创建，manifest 只会引用它。

### 5.4 安装或升级

```bash
helm upgrade --install fluent-bit . \\
  -n logging \\
  --create-namespace \\
  -f values-lzq.yaml

helm status fluent-bit -n logging
kubectl rollout status daemonset/fluent-bit -n logging --timeout=10m
```

### 5.5 部署后验证

```bash
kubectl get daemonset -n logging
kubectl get pods -n logging -l app.kubernetes.io/name=fluent-bit -o wide
kubectl logs -n logging -l app.kubernetes.io/name=fluent-bit --tail=100
```

DaemonSet 的 `DESIRED`、`CURRENT`、`READY` 应与计划采集的节点数相符。

### 5.6 离线 manifest 部署（二选一）

```bash
helm template fluent-bit . -n logging -f values-lzq.yaml > fluent-bit-manifest.yaml
kubectl apply --dry-run=client -f fluent-bit-manifest.yaml
```

目标集群仍要先创建 Secret，再应用 manifest：

```bash
kubectl apply -f fluent-bit-es-secret.yaml
kubectl apply -f fluent-bit-manifest.yaml
```

Helm 部署和 `kubectl apply` manifest 二选一，不要同时管理同一组资源。

### 5.7 验证 ES 索引

```bash
kubectl exec -n <es-namespace> <elasticsearch-pod> -- \\
  curl -s -u 'elastic:<密码>' \\
  'http://localhost:9200/_cat/indices/k8s-logs-*?v'
```

预期能看到当天的 `k8s-logs-YYYY.MM.DD` 索引。


### 附：旧版部署命令（不再使用）

先检查 Chart 和覆盖文件：

```bash
helm lint . -f values-lzq.yaml
helm upgrade --install fluent-bit . \
  -n logging \
  --create-namespace \
  -f values-lzq.yaml
```

查看状态：

```bash
helm status fluent-bit -n logging
helm get values fluent-bit -n logging
```

### 5.2 生成离线 manifest

```bash
helm template fluent-bit . \
  -n logging \
  -f values-lzq.yaml \
  > fluent-bit-manifest.yaml

kubectl apply --dry-run=client -f fluent-bit-manifest.yaml
kubectl apply -f fluent-bit-manifest.yaml
```

Helm 部署和直接 `kubectl apply` manifest 二选一，不要同时管理同一组资源。

## 六、部署后验证

### 6.1 DaemonSet 和 Pod

```bash
kubectl get daemonset -n logging
kubectl get pods -n logging -l app.kubernetes.io/name=fluent-bit -o wide
```

DaemonSet 的 `DESIRED`、`CURRENT`、`READY` 应与计划采集的节点数相符。

### 6.2 Fluent Bit 日志

```bash
kubectl logs -n logging -l app.kubernetes.io/name=fluent-bit --tail=100
```

常见错误：

| 日志现象 | 排查方向 |
|---|---|
| `could not pack/flush records` | ES 地址、端口、网络或 ES 状态 |
| `HTTP status=401` | Secret 中 ES 密码或用户错误 |
| `DNS resolution failed` | ES Service DNS 写错，先执行 `kubectl get svc -A` |
| `cannot get pod metadata` | ClusterRole/ClusterRoleBinding 或 API Server 权限 |
| `parser ... is not registered` | 检查是否错误覆盖 `config.service` 或 parser 配置 |
| Pod 未调度到目标节点 | 检查节点 taint、tolerations 和资源余量 |

### 6.3 验证 Elasticsearch 索引

先确认 ES Service 或 Pod：

```bash
kubectl get svc -A | grep -i elastic
kubectl get pods -A | grep -i elastic
```

在 ES Pod 内查询索引：

```bash
kubectl exec -n <es-namespace> <elasticsearch-pod> -- \
  curl -s -u 'elastic:<密码>' \
  'http://localhost:9200/_cat/indices/k8s-logs-*?v'
```

预期能看到：

```text
k8s-logs-2026.08.25
```

## 七、在 Kibana 查看日志

### 7.1 打开 Kibana

```bash
kubectl get svc -A | grep -i kibana
```

没有外部入口时使用端口转发：

```bash
kubectl port-forward -n <kibana-namespace> svc/<kibana-service> 5601:5601
```

浏览器打开：

```text
http://127.0.0.1:5601
```

### 7.2 创建 Data View / Index Pattern

Kibana 8.x：

```text
Stack Management -> Data Views -> Create data view
```

Kibana 7.x：

```text
Management -> Kibana -> Index Patterns -> Create index pattern
```

填写：

```text
k8s-logs-*
```

时间字段优先选择：

```text
@timestamp
```

如果没有该字段，先展开一条文档确认实际时间字段，或选择不使用时间字段。

### 7.3 让 Kibana 直接显示日志正文

默认情况下，Kibana Discover 可能只显示时间和一个 `kubernetes` 对象列，日志正文被放在文档详情中，需要点击每条记录才能查看。**不需要修改 Fluent Bit 或 Elasticsearch 数据结构**，只要把日志正文和元数据字段添加为 Discover 表格列，就可以直接在列表中查看日志。

当前采集到的日志文档结构类似：

```json
{
  "@timestamp": "2026-08-25T15:25:41.796Z",
  "log": "具体日志内容",
  "stream": "stdout",
  "time": "2026-08-25T15:25:41.796Z",
  "kubernetes": {
    "namespace_name": "ai",
    "pod_name": "elasticsearch-es-data-0",
    "container_name": "elasticsearch",
    "host": "k8s-node1"
  }
}
```

在 Kibana 中按以下步骤设置：

1. 打开 `Discover`；
2. 选择 Data View：`k8s-logs-*`；
3. 在左侧字段列表搜索并添加：

   ```text
   @timestamp
   kubernetes.namespace_name
   kubernetes.pod_name
   kubernetes.container_name
   kubernetes.host
   log
   ```

4. 将 `log` 字段拖到靠前位置，作为主要日志正文列；
5. 根据需要调整列顺序和列宽；
6. 点击页面上的 `Save`，保存为常用查询。

建议的列顺序：

```text
@timestamp | kubernetes.namespace_name | kubernetes.pod_name | kubernetes.container_name | log
```

保存后，Discover 列表会直接显示每条日志的正文，不需要再逐条点击 JSON 展开。`log` 字段太长时，Kibana 可能在表格中截断显示；点击该单元格仍可查看完整内容，但筛选和定位不受影响。

如果字段列表中没有 `log`，先展开任意一条文档确认正文实际字段。有些应用或解析规则可能把正文放在 `message` 字段，此时将表格列和查询字段从 `log` 改为 `message`。

### 7.4 保存常用 Saved Search

建议至少保存以下查询。每次配置好 KQL 和表格列后点击 `Save`，以后直接从 Saved Searches 打开，不需要重复设置时间、字段和筛选条件。

**AI 空间全部日志**：

```text
kubernetes.namespace_name : "ai"
```

建议列：

```text
@timestamp
kubernetes.pod_name
kubernetes.container_name
log
```

保存名称：

```text
AI 全部日志
```

**Elasticsearch 日志**：

```text
kubernetes.namespace_name : "ai"
and kubernetes.container_name : "elasticsearch"
```

建议列：

```text
@timestamp
kubernetes.pod_name
kubernetes.host
log
```

保存名称：

```text
ES 日志
```

**Kibana 日志**：

```text
kubernetes.namespace_name : "ai"
and kubernetes.container_name : "kibana"
```

建议列：

```text
@timestamp
kubernetes.pod_name
log
```

保存名称：

```text
Kibana 日志
```

**AI 错误日志**：

```text
kubernetes.namespace_name : "ai"
and (log : "ERROR" or log : "error" or message : "error")
```

建议列：

```text
@timestamp
kubernetes.pod_name
kubernetes.container_name
log
```

保存名称：

```text
AI 错误日志
```

创建 Saved Search 后，日常使用方式是：

```text
Discover -> 打开已保存的查询 -> 修改右上角时间范围 -> 查看日志正文
```

Saved Search 保存的是 Kibana 的查询、字段列和排序设置，不会修改 ES 中的原始日志，也不会影响 Fluent Bit 采集。

### 7.6 Discover 中查询

按 namespace：

```text
kubernetes.namespace_name : "ai"
```

按 Pod：

```text
kubernetes.pod_name : "document-*"
```

按容器：

```text
kubernetes.container_name : "api"
```

查询错误：

```text
message : "error" or log : "ERROR"
```

字段名可能因 Fluent Bit 版本、filter 解析结果和应用日志格式不同而变化，首次使用时先展开一条文档确认字段。

### 7.7 Kibana 中查看日志的完整流程

1. 确认 Elasticsearch 和 Kibana 已正常运行：

   ```bash
   kubectl get pods -A | grep -Ei 'elasticsearch|kibana'
   kubectl get svc -A | grep -Ei 'elasticsearch|kibana'
   ```

2. 如果 Kibana 没有 Ingress 或 NodePort，建立本地端口转发：

   ```bash
   kubectl port-forward -n <kibana-namespace> svc/<kibana-service> 5601:5601
   ```

3. 浏览器访问：

   ```text
   http://127.0.0.1:5601
   ```

4. 首次使用先创建 Data View：

   - Kibana 8.x：`Stack Management` -> `Data Views` -> `Create data view`
   - Kibana 7.x：`Management` -> `Kibana` -> `Index Patterns` -> `Create index pattern`
   - Index pattern 填写：`k8s-logs-*`
   - 时间字段选择：优先选择 `@timestamp`
   - 如果没有时间字段，选择不使用时间字段，然后点击创建

5. 进入 `Analytics` -> `Discover`（Kibana 7.x 可直接进入 `Discover`）：

   - 右上角选择时间范围，例如 `Last 15 minutes`、`Last 24 hours` 或自定义范围；
   - 左侧字段列表可以添加 `kubernetes.namespace_name`、`kubernetes.pod_name`、`kubernetes.container_name`、`log` 等字段；
   - 点击字段旁的添加按钮，将字段加入结果表格；
   - 点击一条日志左侧的展开按钮，可以查看完整 JSON 文档；
   - 使用查询栏按 KQL 过滤。

   常用 KQL：

   ```text
   kubernetes.namespace_name : "ai"
   kubernetes.pod_name : "document-*"
   kubernetes.container_name : "api"
   kubernetes.namespace_name : "ai" and log : "ERROR"
   message : "error" or log : "ERROR"
   ```

6. 如果查询不到数据，按以下顺序检查：

   ```bash
   kubectl get pods -n logging -l app.kubernetes.io/name=fluent-bit
   kubectl logs -n logging -l app.kubernetes.io/name=fluent-bit --tail=100
   kubectl get svc -A | grep -i elastic
   ```

   然后在 ES 中确认当天索引是否存在。注意 Data View 的 `k8s-logs-*` 必须覆盖实际索引名称，Kibana 的时间范围也必须覆盖日志产生时间。

### 7.8 为什么 Kibana 里看不到某些组件的日志

Kibana 里没有某个组件的日志，**不能直接判断为 Fluent Bit 没采集**。首先要区分：该组件是否产生了可采集的 stdout/stderr 日志。

### 7.8.1 组件确实没有产生容器日志

Kubernetes 日志采集的来源是节点上的容器标准输出和标准错误：

```text
/var/log/containers/*.log
```

如果组件：

- 没有 Pod；
- Pod 没有运行或没有产生日志；
- 应用把日志写到容器内部文件而不是 stdout/stderr；
- 应用日志级别过高，当前时间段没有输出；
- 组件是一个很少输出日志的 exporter、sidecar 或长期空闲服务；

那么 Fluent Bit 没有日志记录可以采集，Kibana 中自然不会出现该组件。

先直接检查源 Pod：

```bash
kubectl get pods -A | grep -i <组件名>
kubectl logs -n <namespace> <pod名> --since=1h
```

如果 `kubectl logs` 本身没有输出，问题不在 Fluent Bit 或 Kibana，而是组件没有向 stdout/stderr 写日志。此时应检查组件的日志配置、日志级别、启动状态和容器内文件日志路径。

### 7.8.2 组件有日志，但 Kibana 查不到

先按以下顺序排查：

```bash
# 1. 确认 Pod 标准输出有内容
kubectl logs -n <namespace> <pod名> --since=10m

# 2. 确认 Fluent Bit 运行在该 Pod 所在节点
kubectl get pod -n <namespace> <pod名> -o wide
kubectl get pods -n logging -o wide

# 3. 确认 Fluent Bit 没有输出错误
kubectl logs -n logging -l app.kubernetes.io/name=fluent-bit --since=10m

# 4. 确认当天 ES 索引存在
kubectl exec -n <es-namespace> <elasticsearch-pod> -- \\
  curl -s -u 'elastic:<密码>' \\
  'http://localhost:9200/_cat/indices/k8s-logs-*?v'
```

### 7.8.3 首次部署不会补采旧日志

当前 tail input 没有设置 `Read_from_Head On`，Fluent Bit 首次发现一个没有 offset 记录的日志文件时，默认从文件尾部开始读取。这是为了避免 DaemonSet 首次部署时一次性把节点上很久以前的所有日志全部发送到 ES。

因此，下面两类日志可能不会出现在 Kibana：

- Fluent Bit 启动之前已经存在、且之后没有新增内容的旧日志文件；
- 组件在 Fluent Bit 启动前产生、启动后没有继续输出的新日志。

这不是 Fluent Bit 丢失正在产生的新日志。先触发一条新的组件日志，再观察 ES/Kibana：

```bash
kubectl logs -n <namespace> <pod名> --since=1m
kubectl rollout restart deployment/<deployment名> -n <namespace>  # 仅在确认可以重启时执行
```

如果确实需要首次部署时补采已有日志，可以临时在 input 中增加：

```ini
Read_from_Head On
```

但要注意：

- 可能一次性产生大量历史日志，增加 ES 写入压力和磁盘占用；
- 当前配置没有为 tail input 持久化 DB offset，Pod 重启后可能重复或重新读取部分文件；
- 补采完成后是否恢复为默认行为，要根据日志量和重复日志容忍度决定；
- 生产环境建议同时设计 `DB` offset 文件和持久化/节点本地存储，不要简单长期打开 `Read_from_Head On`。

### 7.8.4 常见 Kibana 查询问题

- Data View 必须使用 `k8s-logs-*`，不能只填某一天的旧索引；
- 时间范围必须覆盖日志产生时间；
- 首次创建 Data View 时，时间字段优先选择 `@timestamp`；
- 实际字段名应先展开一条文档确认，不同日志结构可能使用 `log`、`message` 或嵌套字段；
- Pod 重启后，旧容器日志可能已被 kubelet/container runtime 清理；
- 查看指定 Pod 时，Kubernetes filter 元数据必须成功，否则文档中可能没有预期的 namespace 或 Pod 字段；
- 如果只有少量日志，Discover 的时间范围或采样结果可能让人误以为没有日志。

### 7.8.5 应用写文件日志的情况

Fluent Bit 当前 Chart 采集的是容器标准输出，不会自动读取任意容器内部路径。如果应用只把日志写入例如 `/app/logs/app.log`，需要单独设计：

1. 将应用改为同时输出到 stdout/stderr；或
2. 用共享 volume 将日志文件挂载到 Fluent Bit 可读取的路径，并增加额外 tail input；或
3. 使用应用自身的日志采集/转发机制。

通常优先选择 stdout/stderr，因为它符合 Kubernetes 日志模型，避免额外共享卷、权限和文件轮转问题。



### 8.1 当前方案的默认行为

Fluent Bit 只负责采集和写入日志，**不会自动删除 Elasticsearch 中的日志**。当前 Chart 和 `values-lzq.yaml` 没有配置日志过期时间；如果不额外配置 ES ILM 或清理任务，`k8s-logs-YYYY.MM.DD` 索引会一直保留，直到磁盘满或人工删除。

按天生成索引也不等于按天过期：

```text
k8s-logs-2026.08.25
k8s-logs-2026.08.26
```

只是索引命名和滚动方式，不能自动决定保留多少天。

### 8.2 推荐：Elasticsearch ILM 自动删除指定日志索引

生产环境推荐用 Elasticsearch ILM 设置保留周期。下面示例保留 30 天，**只针对名称匹配 `k8s-logs-*` 的 Fluent Bit 日志索引**，不会删除其他业务索引，例如 `dify-*`、`nacos-*` 或其他不匹配的索引。

ILM policy 本身不会自动作用于所有 ES 索引；只有被绑定该 policy 的索引才会进入删除阶段。绑定时必须把 index pattern 限定为：

```text
k8s-logs-*
```

先确认 ES 版本、已有模板和认证方式，再创建 policy：

```bash
kubectl exec -n <es-namespace> <elasticsearch-pod> -- sh -c \
  'curl -s -u "elastic:<密码>" -X PUT "http://localhost:9200/_ilm/policy/k8s-logs-30d" \\
    -H "Content-Type: application/json" \\
    -d '\''{
      "policy": {
        "phases": {
          "hot": { "actions": {} },
          "delete": {
            "min_age": "30d",
            "actions": { "delete": {} }
          }
        }
      }
    }'\'''
```

为 `k8s-logs-*` 新索引绑定 policy：

```bash
kubectl exec -n <es-namespace> <elasticsearch-pod> -- sh -c \
  'curl -s -u "elastic:<密码>" -X PUT "http://localhost:9200/_template/k8s-logs-template" \\
    -H "Content-Type: application/json" \\
    -d '\''{
      "index_patterns": ["k8s-logs-*"],
      "order": 100,
      "settings": {
        "index.lifecycle.name": "k8s-logs-30d"
      }
    }'\'''
```

这里没有配置 `index.lifecycle.rollover_alias`，因为当前 Fluent Bit 使用 `Logstash_Format On` 直接生成按天命名的索引，并不是通过 ILM rollover alias 写入。删除阶段仍然可以按索引创建时间执行。

**安全边界：**

- 该模板只匹配 `k8s-logs-*`；
- 不匹配的索引不会被这个 policy 删除；
- 不要把 `index_patterns` 改成 `*`；
- 不要直接覆盖已有业务模板；如果已经存在 `k8s-logs-template`，先导出并审查原内容，再合并 settings；
- 该命令只影响以后创建的、匹配该模板的新日志索引；已有索引需要单独绑定 policy 或通过索引设置处理。

为已有的某个日志索引绑定 policy（执行前先确认索引名称）：

```bash
curl -s -u 'elastic:<密码>' -X PUT \
  'http://<es-service>:9200/k8s-logs-2026.08.25/_settings' \
  -H 'Content-Type: application/json' \
  -d '{"index":{"lifecycle":{"name":"k8s-logs-30d"}}}'
```

查看 ILM policy：

```bash
curl -s -u 'elastic:<密码>' \
  'http://<es-service>:9200/_ilm/policy/k8s-logs-30d?pretty'
```

查看索引 ILM 状态：

```bash
curl -s -u 'elastic:<密码>' \
  'http://<es-service>:9200/k8s-logs-*/_ilm/explain?pretty'
```

### 8.3 备选：CronJob 定期删除旧索引

如果当前 ES 方案不使用 ILM，可以用 CronJob 每天删除 30 天前的日志索引。删除前先列出目标索引并确认日期格式：

```bash
curl -s -u 'elastic:<密码>' \
  'http://<es-service>:9200/_cat/indices/k8s-logs-*?h=index&s=index'
```

删除单个确认过期的索引：

```bash
curl -s -u 'elastic:<密码>' -X DELETE \
  'http://<es-service>:9200/k8s-logs-2026.07.01'
```

CronJob 的删除逻辑应使用 ES Service DNS、Secret 注入密码，并在删除前只匹配 `k8s-logs-*`；不要使用宽泛的 `*`，避免误删业务索引。现有备份方案中的 ES 清理 CronJob是 30 天示例，若采用它，应将 ES 密码从 YAML 明文改为 Secret 环境变量。

### 8.4 如何选择保留周期

| 环境 | 建议保留时间 | 说明 |
|---|---:|---|
| 开发/测试 | 7 天 | 节省 ES 磁盘空间 |
| 普通生产 | 30 天 | 兼顾排障和存储成本 |
| 审计要求较高 | 90 天或更久 | 建议归档到对象存储，不要只依赖 ES |

调整为 7 天或 90 天时，修改 ILM policy 中的：

```json
"min_age": "7d"
```

或：

```json
"min_age": "90d"
```

> 修改保留时间前，确认 ES 磁盘水位、索引大小、快照/归档策略和业务审计要求。日志删除是不可逆操作。

## 九、是否需要 Kafka 做缓冲

当前推荐链路是：

```text
Fluent Bit DaemonSet -> Elasticsearch -> Kibana
```

当前不强制增加 Kafka。对于中小规模 Kubernetes 日志、Elasticsearch 稳定、没有多个下游消费者和历史日志重放需求的场景，直接写 ES 结构更简单，运维成本更低。

只有在以下情况出现时，才建议评估 Kafka：

- 日志量很大，需要削峰填谷；
- Elasticsearch 经常长时间不可用，需要跨节点的持久化缓冲；
- 同一份日志需要同时发送给 ES、对象存储、SIEM 或告警系统；
- 需要保留原始日志并支持历史重放。

引入 Kafka 后链路会变成：

```text
Fluent Bit -> Kafka -> 消费者/Logstash -> Elasticsearch -> Kibana
```

这会额外引入 Broker、Topic、分区、副本、Consumer offset、磁盘保留、监控和故障恢复等运维对象。Kafka 不是为了部署 Fluent Bit 的必选组件。

在引入 Kafka 前，优先考虑 Fluent Bit filesystem buffer。当前 values 主要使用内存缓冲，ES 长时间不可用或 Pod 重启时，未发送日志可能丢失。若确实需要本地缓冲，可在经过磁盘容量评估后增加：

```yaml
config:
  service: |
    [SERVICE]
        storage.path /var/log/fluent-bit/storage
        storage.sync normal
        storage.checksum off
        storage.backlog.mem_limit 50M

  inputs: |
    [INPUT]
        Name tail
        Path /var/log/containers/*.log
        multiline.parser docker, cri
        Tag kube.*
        Mem_Buf_Limit 5MB
        storage.type filesystem

  outputs: |
    [OUTPUT]
        Name es
        Match *
        Host elasticsearch-es-http.ai.svc.cluster.local
        Port 9200
        HTTP_User elastic
        HTTP_Passwd ${ES_PASSWORD}
        Logstash_Format On
        Logstash_Prefix k8s-logs
        Retry_Limit False
        storage.total_limit_size 2G

extraVolumes:
  - name: fluent-bit-storage
    hostPath:
      path: /var/lib/fluent-bit
      type: DirectoryOrCreate

extraVolumeMounts:
  - name: fluent-bit-storage
    mountPath: /var/log/fluent-bit/storage
```

文件缓冲是节点本地缓冲，不等同于跨节点高可用存储；需要监控目录磁盘空间，节点损坏时本地未发送日志仍可能丢失。当前默认仍不启用 Kafka 或 filesystem buffer，先完成直写 ES 的链路验证。

## 十、资源与可靠性

- `Mem_Buf_Limit 5MB` 限制单个输入的内存缓冲，防止日志量异常增长耗尽内存。
- `Skip_Long_Lines On` 跳过超长日志行，避免单行异常拖垮 tail 输入。
- 当前方案主要使用内存缓冲。ES 长时间不可用时，缓冲耗尽后可能丢弃新日志；Pod 重启也可能丢失未发送日志。
- Fluent Bit DaemonSet 无状态，配置保存在 ConfigMap，密码保存在 Secret。
- 日志索引按天生成，应配合 Elasticsearch ILM 或定期清理任务控制磁盘使用量。

## 十、升级与回滚

```bash
helm lint . -f values-lzq.yaml
helm template fluent-bit . -n logging -f values-lzq.yaml > /tmp/fluent-bit-new.yaml
helm upgrade fluent-bit . -n logging -f values-lzq.yaml
```

回滚：

```bash
helm history fluent-bit -n logging
helm rollback fluent-bit <REVISION> -n logging
```

本适配版针对 Helm 3.0.3 只删除了两个模板中对空值执行 `ne ... nil` 的判断，未改变日志输入、过滤、输出、RBAC 或 DaemonSet 逻辑。
