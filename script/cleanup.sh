#!/bin/bash
set -euo pipefail

export KUBECONFIG="${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}"

NAMESPACE="kafka"
CLUSTER="my-cluster"
TOPIC="demo-topic"
NODE_POOL="dual-role"

echo "Cleaning up Kafka Demo..."

# Check Kubernetes connection
kubectl cluster-info >/dev/null

# Confirm before deleting
read -r -p "Delete Kafka Demo resources? (y/N): " confirm

if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

# Delete Kafka Topic
echo "Deleting Kafka Topic..."
kubectl delete kafkatopic "$TOPIC" \
    -n "$NAMESPACE" --ignore-not-found

# Delete Kafka Cluster
echo "Deleting Kafka Cluster..."
kubectl delete kafka "$CLUSTER" \
    -n "$NAMESPACE" --ignore-not-found

# Delete Kafka Node Pool
echo "Deleting Kafka Node Pool..."
kubectl delete kafkanodepool "$NODE_POOL" \
    -n "$NAMESPACE" --ignore-not-found

echo "Cleanup completed!"
echo "Strimzi Operator and K3s are preserved."