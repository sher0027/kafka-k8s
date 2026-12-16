#!/bin/bash
set -euo pipefail

export KUBECONFIG="${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}"

echo "Starting Kafka Consumer..."

kubectl exec -it my-cluster-dual-role-0 -n kafka -- \
    bin/kafka-console-consumer.sh \
    --bootstrap-server my-cluster-kafka-bootstrap:9092 \
    --topic demo-topic \
    --from-beginning
