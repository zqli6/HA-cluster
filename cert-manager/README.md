# 相关网址
1. 官方网址：https://cert-manager.io/
2. GitHub：https://github.com/cert-manager/cert-manager

# cert-manager 说明

## 是什么

cert-manager 是 Kubernetes 集群中自动管理 TLS 证书的工具，它通过自定义资源（CRD）来申请、签发和续期证书，整个过程无需人工介入。

## 主要功能

- **自动申请证书**：支持 Let's Encrypt、Vault、Venafi 等多种证书颁发机构
- **自动续期**：检查证书到期时间，到期前自动更新
- **证书存储**：生成的证书保存为 Kubernetes Secret，可直接被应用引用

## 典型使用场景

| 场景 | 说明 |
|------|------|
| Ingress HTTPS | 为 Ingress 配置自动获取并更新 Let's Encrypt 证书 |
| Operator Webhook | 为各类 Operator 的准入控制 Webhook 提供 TLS 证书 |
| 服务网格 | 为 mTLS 通信提供证书自动轮换 |
| StatefulSet 服务 | 为 Elasticsearch、Kafka 等有状态服务提供节点间 TLS 通信证书 |

---

## cert-manager 工作原理

### 核心组件

| 组件 | 职责 |
|------|------|
| cert-manager controller | 监听 Certificate 资源，协调证书签发流程 |
| cert-manager webhook | 验证和转换 CRD 资源，确保配置正确 |
| cert-manager cainjector | 自动将 CA 证书注入到 Webhook、APIService 等资源的 caBundle 字段 |

### 核心 CRD 资源

| CRD | 作用 |
|-----|------|
| `Issuer` / `ClusterIssuer` | 定义证书签发者（CA、ACME、Vault 等） |
| `Certificate` | 声明需要的证书（域名、有效期、密钥算法等） |
| `CertificateRequest` | 控制器内部使用，跟踪每次签发请求 |
| `Order` / `Challenge` | ACME 协议专用，跟踪域名验证流程 |

### 证书签发流程

```mermaid
flowchart TD
    A["用户创建 Certificate 资源"] --> B["cert-manager controller 监听到事件"]
    B --> C["创建 CertificateRequest"]
    C --> D{"Issuer 类型"}
    D -->|CA| E["使用本地 CA 密钥直接签发"]
    D -->|ACME| F["创建 Order"]
    D -->|Vault| G["调用 Vault API 签发"]
    F --> H["创建 Challenge 进行域名验证"]
    H --> I["验证通过，获取证书"]
    E --> J["将证书写入 Kubernetes Secret"]
    I --> J
    G --> J
    J --> K["应用挂载 Secret 使用证书"]
    K --> L["cert-manager 持续监控证书有效期"]
    L --> M{"距离过期小于30天?"}
    M -->|是| B
    M -->|否| L
```

### 自动续期机制

```mermaid
sequenceDiagram
    participant CM as cert-manager
    participant K8s as Kubernetes API
    participant ISS as Issuer

    loop 每隔一段时间检查
        CM->>K8s: 读取 Certificate 状态
        CM->>CM: 检查证书有效期
        alt 证书即将过期
            CM->>K8s: 创建新的 CertificateRequest
            CM->>ISS: 请求签发新证书
            ISS-->>CM: 返回新证书
            CM->>K8s: 更新 Secret 中的证书
            CM->>K8s: 更新 Certificate 状态
        else 证书仍然有效
            CM->>CM: 继续等待下次检查
        end
    end
```

---

## 为什么 SkyWalking 需要 cert-manager

SkyWalking Operator（SWCK）通过 Kubernetes 准入控制器机制，在 Pod 创建时自动注入 Java 探针。这个机制要求 Operator 提供一个 Webhook 服务，且该服务的 API 必须被 API Server 信任，因此需要 TLS 证书。

cert-manager 负责为 SWCK 的 Webhook 自动生成并续期证书。如果没有 cert-manager，SWCK 的 Webhook 将无法正常工作，Agent 自动注入功能也会失效。

### SkyWalking Operator 使用 cert-manager 的流程

```mermaid
flowchart LR
    subgraph CM["cert-manager"]
        A["ClusterIssuer\nself-signed CA"] --> B["Certificate\nswck-webhook-cert"]
        B --> C["Secret\nswck-webhook-tls"]
    end

    subgraph SWCK["SWCK Operator"]
        D["Webhook Server"]
        E["cainjector"] --> F["MutatingWebhookConfiguration"]
    end

    subgraph BIZ["业务Pod创建流程"]
        G["kubectl apply Deployment"] --> H["API Server"]
        H -->|调用Webhook| D
        D -->|注入Agent| I["Pod启动并携带探针"]
    end

    C -->|挂载| D
    E -->|注入CA| F
```

**关键步骤说明：**

1. cert-manager 根据 Certificate 资源为 SWCK 签发 TLS 证书，存入 Secret
2. cainjector 自动将 CA 证书注入 MutatingWebhookConfiguration 的 `caBundle` 字段
3. API Server 信任该 CA，在 Pod 创建时调用 SWCK Webhook
4. Webhook 使用 TLS 证书完成握手，执行 Agent 注入逻辑

---

## 实际案例：Operator 如何使用 cert-manager

### 案例一：SkyWalking Operator（SWCK）

SWCK 在部署时会创建以下 cert-manager 资源：

```yaml
# ClusterIssuer - 自签名 CA
apiVersion: cert-manager.io/v1
kind: Issuer
metadata:
  name: skywalking-swck-selfsigned-issuer
  namespace: skywalking-system
spec:
  selfSigned: {}
---
# Certificate - Webhook 使用的证书
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: skywalking-swck-serving-cert
  namespace: skywalking-system
spec:
  dnsNames:
    - skywalking-swck-webhook-service.skywalking-system.svc
    - skywalking-swck-webhook-service.skywalking-system.svc.cluster.local
  issuerRef:
    kind: Issuer
    name: skywalking-swck-selfsigned-issuer
  secretName: skywalking-swck-webhook-server-cert
```

```mermaid
flowchart TD
    A["部署 SWCK Operator"] --> B["cert-manager 检测到 Certificate 资源"]
    B --> C["使用 selfSigned Issuer 签发证书"]
    C --> D["证书存入 Secret:\nskywalking-swck-webhook-server-cert"]
    D --> E["SWCK Webhook Pod 挂载该 Secret"]
    D --> F["cainjector 将 CA 注入\nMutatingWebhookConfiguration"]
    E --> G["Webhook 就绪，可接收 API Server 请求"]
    F --> G
    G --> H["新 Pod 创建时自动注入 SkyWalking Agent"]
```

### 案例二：EMQX Operator

EMQX Operator 同样使用准入控制 Webhook 来校验 EMQX 集群的自定义资源配置。

```yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: emqx-operator-webhook-cert
  namespace: emqx-operator-system
spec:
  dnsNames:
    - emqx-operator-webhook-service.emqx-operator-system.svc
    - emqx-operator-webhook-service.emqx-operator-system.svc.cluster.local
  issuerRef:
    kind: Issuer
    name: emqx-operator-selfsigned-issuer
  secretName: emqx-operator-webhook-server-cert
  duration: 8760h    # 1年
  renewBefore: 720h  # 提前30天续期
```

```mermaid
flowchart TD
    A["用户提交 EMQX CR"] --> B["API Server"]
    B --> C{"ValidatingWebhook"}
    C -->|TLS验证通过| D["EMQX Operator Webhook"]
    D -->|校验CR配置| E{"配置是否合法"}
    E -->|合法| F["CR 创建成功"]
    E -->|不合法| G["返回错误，拒绝创建"]
    H["cert-manager"] -->|签发并续期证书| C
```

### 案例三：Elasticsearch StatefulSet 节点间 TLS

ECK（Elastic Cloud on Kubernetes）Operator 使用 cert-manager 为 Elasticsearch 集群节点间通信提供 mTLS 证书。

```yaml
# 为 ES 集群创建 CA
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: es-ca-issuer
spec:
  ca:
    secretName: es-ca-secret
---
# 为 ES 节点签发传输层证书
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: es-transport-cert
  namespace: elastic-system
spec:
  secretName: es-transport-tls
  issuerRef:
    name: es-ca-issuer
    kind: ClusterIssuer
  dnsNames:
    - "*.elasticsearch-es-default.elastic-system.svc.cluster.local"
    - "elasticsearch-es-http.elastic-system.svc"
  usages:
    - server auth
    - client auth
  duration: 8760h
  renewBefore: 720h
```

```mermaid
flowchart LR
    subgraph CM["cert-manager"]
        CA["ClusterIssuer\nes-ca-issuer"] --> CERT["Certificate\nes-transport-cert"]
        CERT --> SEC["Secret\nes-transport-tls"]
    end

    subgraph ES["Elasticsearch StatefulSet"]
        N1["es-node-0"]
        N2["es-node-1"]
        N3["es-node-2"]
        N1 ---|mTLS通信| N2
        N2 ---|mTLS通信| N3
        N1 ---|mTLS通信| N3
    end

    SEC -->|挂载| N1
    SEC -->|挂载| N2
    SEC -->|挂载| N3
```

---

## 手动使用 cert-manager 创建证书

以下示例展示如何手动创建一个自签名 CA，并用它签发证书供应用使用。

### 步骤一：创建自签名 ClusterIssuer

```yaml
# self-signed-issuer.yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: selfsigned-issuer
spec:
  selfSigned: {}
```

### 步骤二：创建 CA 证书

```yaml
# ca-certificate.yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: my-ca-cert
  namespace: cert-manager
spec:
  isCA: true
  commonName: my-cluster-ca
  secretName: my-ca-secret
  duration: 87600h  # 10年
  issuerRef:
    name: selfsigned-issuer
    kind: ClusterIssuer
  privateKey:
    algorithm: ECDSA
    size: 256
```

### 步骤三：基于 CA 创建 Issuer

```yaml
# ca-issuer.yaml
apiVersion: cert-manager.io/v1
kind: Issuer
metadata:
  name: my-ca-issuer
  namespace: default
spec:
  ca:
    secretName: my-ca-secret
```

### 步骤四：签发应用证书

```yaml
# app-certificate.yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: my-app-cert
  namespace: default
spec:
  secretName: my-app-tls
  issuerRef:
    name: my-ca-issuer
    kind: Issuer
  dnsNames:
    - my-app.default.svc.cluster.local
    - my-app.example.com
  duration: 2160h    # 90天
  renewBefore: 360h  # 提前15天续期
  privateKey:
    algorithm: RSA
    size: 2048
```

### 步骤五：应用中使用证书

```yaml
# 在 Deployment 中挂载证书 Secret
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
  namespace: default
spec:
  template:
    spec:
      containers:
        - name: my-app
          volumeMounts:
            - name: tls-cert
              mountPath: /etc/tls
              readOnly: true
      volumes:
        - name: tls-cert
          secret:
            secretName: my-app-tls
```

### 完整流程图

```mermaid
flowchart TD
    A["创建 ClusterIssuer\nselfsigned-issuer"] --> B["创建 CA Certificate\nmy-ca-cert"]
    B --> C["cert-manager 生成 CA 密钥对\n存入 Secret my-ca-secret"]
    C --> D["创建 Issuer\nmy-ca-issuer 引用 CA Secret"]
    D --> E["创建 Certificate\nmy-app-cert"]
    E --> F["cert-manager 使用 CA 签发证书\n存入 Secret my-app-tls"]
    F --> G["Deployment 挂载 my-app-tls"]
    G --> H["应用启动，读取 /etc/tls 下的证书文件"]

    subgraph SECRET["Secret my-app-tls 内容"]
        I["tls.crt - 证书文件"]
        J["tls.key - 私钥文件"]
        K["ca.crt - CA 证书"]
    end

    F --> I
    F --> J
    F --> K
```

### 验证证书状态

```bash
# 查看证书状态
kubectl get certificate -A

# 查看证书详情
kubectl describe certificate my-app-cert -n default

# 查看证书内容
kubectl get secret my-app-tls -n default -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -text -noout
```

---

## 本仓库两种安装方式中 cert-manager 的角色

| 安装方式 | cert-manager 的作用 |
|----------|---------------------|
| Helm 安装 | Helm Chart 通过 `installCRDs=true` 部署 cert-manager，自动为 SWCK Webhook 签发证书 |
| 纯 YAML 安装 | 先执行 `cert-manager.yaml` 部署 cert-manager，再部署 `operator-bundle.yaml`，SWCK 使用 cert-manager 管理 Webhook 证书 |

两种方式本质上依赖相同的能力：cert-manager 提供证书管理，SWCK 的 Webhook 组件才能正常运行。

> 注意：安装 cert-manager 并确认其 Pod 全部就绪后，再安装 SWCK。否则可能出现 Webhook 证书未就绪导致的安装错误。

---

## 部署 cert-manager

```bash
# x86
kubectl apply -f https://gitee.com/zqli6/HA-cluster/raw/master/cert-manager/cert-manager-lzq-x86.yaml
```

```bash
# arm
kubectl apply -f https://gitee.com/zqli6/HA-cluster/raw/master/cert-manager/cert-manager-lzq-arm.yaml
```

确认部署成功：

```bash
kubectl get pod -n cert-manager
```

```bash
kubectl rollout status deployment/cert-manager -n cert-manager
kubectl rollout status deployment/cert-manager-webhook -n cert-manager
kubectl rollout status deployment/cert-manager-cainjector -n cert-manager
```

---

## SkyWalking 安装方式

| 方式 | 适用场景 | 是否需要 cert-manager |
|------|----------|----------------------|
| Kubernetes 安装 | 生产环境，需要自动注入 Agent | 是（SWCK Webhook 依赖） |
| Docker 安装 | 开发测试，快速体验 | 否 |
| 二进制安装 | 非容器环境，物理机/虚拟机部署 | 否 |
