# Bitnami Redis Chart (zqli_c) 介绍与安装部署

> 说明：本chart是本仓库中redis-sential-Bitnami-lzq的相同版本  
>       可安装下方步骤快速部署
## Chart 简介

**bitnami-redis-lzq** 是基于 Bitnami 官方 Redis Helm Chart 封装的自定义 Chart，版本为 **20.3.0**，以 OCI Chart 形式存放在华为云 SWR 仓库中，支持使用 Helm 完成拉取与部署。

- **Chart 地址**：`oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/bitnami-redis-lzq`
- **版本**：20.3.0
- **基础**：Bitnami Redis Chart 20.3.0
- **适用场景**：缓存、会话存储、消息队列、数据持久化等
- **部署方式**：Helm（Kubernetes 集群）

> 注：具体可配置参数（密码、持久化、主从/哨兵架构、资源限制等）请参考该 Chart 的 `values.yaml` 或 Bitnami Redis 官方文档。

---

## 前置条件

- 已安装 Helm 3.8+（支持 OCI registry）
- 已安装 kubectl 并配置好目标 Kubernetes 集群
- 拥有华为云 SWR 仓库 `swr.cn-southwest-2.myhuaweicloud.com` 的访问权限

检查 Helm 版本：

```bash
helm version
```

---

## 1. 登录 Helm Registry

```bash
helm registry login swr.cn-southwest-2.myhuaweicloud.com \
  -u 'cn-southwest-2@HST3W9FUH6ZLDOHSK024' \
  -p '62d19715523dda75a55903bc5d1f5b251adc821f7e29a3a9bcd6038f54d4dcac'
```

> 建议使用 `--password-stdin` 避免密码留在 shell 历史中：
>
> ```bash
> echo "$SWR_PASSWORD" | helm registry login swr.cn-southwest-2.myhuaweicloud.com \
>   -u "$SWR_USERNAME" --password-stdin
> ```

---

## 2. 拉取 Chart

```bash
helm pull oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/bitnami-redis-lzq \
  --version 20.3.0
```

拉取后当前目录会生成 `bitnami-redis-lzq-20.3.0.tgz`。

---

## 3. 安装

### 方式一：从 OCI 仓库直接安装

```bash
helm install redis oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/bitnami-redis-lzq \
  --version 20.3.0 \
  --namespace redis \
  --create-namespace
```

### 方式二：使用本地拉取的 tgz 安装

```bash
helm install redis ./bitnami-redis-lzq-20.3.0.tgz \
  --namespace redis \
  --create-namespace
```

### 自定义配置（可选）

```bash
# 查看可配置项
helm show values oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/bitnami-redis-lzq --version 20.3.0

# 使用自定义 values 安装（如设置密码、持久化等）
helm install redis oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/bitnami-redis-lzq \
  --version 20.3.0 \
  --namespace redis \
  --create-namespace \
  -f my-values.yaml
```

常用 values 示例（`my-values.yaml`）：

```yaml
auth:
  password: "yourpassword"
master:
  persistence:
    enabled: true
    size: 8Gi
```

---

## 4. 验证安装

```bash
# 查看 release
helm list -n redis

# 查看 Pod 状态
kubectl get pods -n redis

# 查看 Service
kubectl get svc -n redis
```

---

## 5. 卸载（如需）

```bash
helm uninstall redis -n redis
```

---

## 完整流程速查

```bash
# 1. 登录
helm registry login swr.cn-southwest-2.myhuaweicloud.com -u '<USER>' -p '<PASSWORD>'

# 2. 拉取
helm pull oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/bitnami-redis-lzq --version 20.3.0

# 3. 安装
helm install redis oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/bitnami-redis-lzq \
  --version 20.3.0 --namespace redis --create-namespace

# 4. 验证
helm list -n redis && kubectl get pods -n redis

# 5. 卸载
helm uninstall redis -n redis
```
