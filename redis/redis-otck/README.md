# Redis (OT-Container-Kit Operator)
此operator存在不能aof持久化的bug  
## 文档导航

| 文档 | 内容 |
|:---|:---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | 架构设计、四种模式原理、Sentinel/Cluster 工作机制、监控 |
| [DEPLOYMENT.md](DEPLOYMENT.md) | 部署步骤、参数调优、阶梯规模推荐、运维命令、问题排查 |

## 快速开始

```bash
# 1. 安装 CRD + Operator
kubectl apply -f crd-standalone.yaml -f crd-replication.yaml -f crd-sentinel.yaml
kubectl apply -f crd-cluster.yaml --server-side
kubectl create namespace redis-operator
kubectl apply -f operator.yaml

# 2. 创建密码
kubectl create secret generic redis-password -n ai --from-literal=password='5pX!8b.N7f3j'

# 3. 部署（选一种模式）
kubectl apply -f cr-sentinel.yaml -n ai    # 推荐生产

# 4. 验证
kubectl get pod -n ai | grep redis
```

## 版本

| 组件 | 版本 | 镜像 |
|:---|:---|:---|
| Operator | v0.25.0 | `swr.cn-southwest-2.myhuaweicloud.com/zqli/redis-operator:v0.25.0` |
| Redis | 7.2.14 | `swr.cn-southwest-2.myhuaweicloud.com/zqli/redis:7.2.14` |
| Sentinel（专用） | 7.2.13 | `swr.cn-southwest-2.myhuaweicloud.com/zqli/redis-sentinel:v7.2.13` |
| Exporter | v1.44.0 | `swr.cn-southwest-2.myhuaweicloud.com/zqli/redis-exporter:v1.44.0` |

## 支持的模式

| 模式 | CR 文件 | 节点 | 自动 Failover |
|:---|:---|:---|:---|
| Standalone | `cr-standalone.yaml` | 1 | ❌ |
| Replication | `cr-replication.yaml` | 1+2 | ❌ |
| **Sentinel** | `cr-sentinel.yaml` | 3+3 | ✅（推荐） |
| Cluster | `cr-cluster.yaml` | 3+3 | ✅ |

## 应用连接

```
# Sentinel 模式
host: redis-replication
port: 6379
password: 5pX!8b.N7f3j
```
