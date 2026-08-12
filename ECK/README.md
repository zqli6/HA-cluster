# ECK - Elasticsearch on Kubernetes

## 版本
- ECK Operator: 2.16.1
- Elasticsearch: 8.19.18

## 安装
kubectl create -f crds.yaml
kubectl apply -f operator.yaml

## 部署 ES 集群
kubectl apply -f cr.yaml

## 镜像
- docker.elastic.co/eck/eck-operator:2.16.1
- swr.cn-southwest-2.myhuaweicloud.com/zqli/docker.elastic.co/eck/eck-operator:2.16.1

- docker.elastic.co/elasticsearch/elasticsearch:8.19.18
- swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch-ik:8.19.18
- swr.cn-southwest-2.myhuaweicloud.com/zqli/elasticsearch-ik:7.17.9

## 验证
kubectl get elasticsearch
kubectl get pods -n elastic-system

## 注意
- 单节点 ES 至少需要 2GB 内存
- CR 中已设置 node.store.allow_mmap: false 适配低资源环境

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

