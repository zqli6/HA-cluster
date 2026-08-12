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
- docker.elastic.co/elasticsearch/elasticsearch:8.19.18

## 验证
kubectl get elasticsearch
kubectl get pods -n elastic-system

## 注意
- 单节点 ES 至少需要 2GB 内存
- CR 中已设置 node.store.allow_mmap: false 适配低资源环境
