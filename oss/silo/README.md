# Silo 介绍与安装部署

## Silo 简介

**Silo** 是一个通过 Helm Chart 打包和分发的应用/服务组件，当前版本为 **7.0.3**。它以 OCI Chart 的形式存储在华为云 SWR 仓库中，支持使用 Helm 完成一键拉取与部署。

- **分发方式**：Helm Chart（OCI registry）
- **当前版本**：7.0.3
- **仓库地址**：`oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/silo`
- **适用环境**：Kubernetes 集群（通过 Helm 安装）

> 注：Silo 的具体功能特性、依赖组件及可配置参数，请参考该 Chart 的 `values.yaml` 与 `README`，可通过 `helm show values` / `helm show readme` 查看。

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
helm pull oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/silo \
  --version 7.0.3
```

拉取后当前目录会生成 `silo-7.0.3.tgz`。

---

## 3. 安装

### 方式一：从 OCI 仓库直接安装

```bash
helm install silo oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/silo \
  --version 7.0.3 \
  --namespace silo \
  --create-namespace
```

### 方式二：使用本地拉取的 tgz 安装

```bash
helm install silo ./silo-7.0.3.tgz \
  --namespace silo \
  --create-namespace
```

### 自定义配置（可选）

```bash
# 查看可配置项
helm show values oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/silo --version 7.0.3

# 使用自定义 values 安装
helm install silo oci://swr.cn-southwest-2.myhuaweicloud.com/zqli_c/silo \
  --version 7.0.3 \
  --namespace silo \
  --create-namespace \
  -f my-values.yaml
```

---

## 4. 验证安装

```bash
# 查看 release
helm list -n silo

# 查看 Pod 状态
kubectl get pods -n silo
```

---

## 5. 卸载（如需）

```bash
helm uninstall silo -n silo
```
