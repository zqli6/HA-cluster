# Nacos Helm Chart

本目录按 Nacos 官方 `nacos-group/nacos-k8s` Helm Chart 主线结构整理，当前版本：

- Chart：1.0.0
- Nacos：3.2.3
- 集群发现：官方 peer-finder 插件 + Headless Service
- 数据库：PXC ProxySQL / MySQL

## 离线部署前准备

默认使用已有 Secret，部署前创建：

```bash
kubectl -n ai create secret generic nacos-mysql-secret \
  --from-literal=password='数据库密码'

kubectl -n ai create secret generic nacos-auth-secret \
  --from-literal=token='Base64编码且至少32字节的Token'
```

如果不使用已有 Secret，可将 `existingSecret` 置空，并在 Values 中提供密码/token；生产环境推荐使用已有 Secret。

## 外部访问端口

- 8848：HTTP/控制台
- 9848：Nacos 2.x/3.x 客户端 gRPC
- 9849：Nacos 客户端 gRPC 偏移端口
- 7848：兼容旧版 Raft 端口

当前 NodePort：

```text
8848 -> 31002
9848 -> 31003
9849 -> 31004
```

## 校验

```bash
helm lint .
helm template nacos . -n ai
```
