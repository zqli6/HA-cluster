#!/bin/bash
NS=ai
DNS_IP=$(kubectl -n kube-system get svc kube-dns \
  -o jsonpath='{.spec.clusterIP}')

helm upgrade --install postgres ./ --set haproxy.dnsResolver.nameserver="${DNS_IP}" -n $NS
