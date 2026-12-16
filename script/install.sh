#!/bin/bash
set -euo pipefail

export KUBECONFIG="${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}"

echo "Creating Kafka namespace..."
kubectl create namespace kafka --dry-run=client -o yaml | kubectl apply -f -

echo "Installing Strimzi Operator..."
if ! helm status strimzi -n kafka >/dev/null 2>&1; then
    helm install strimzi \
        oci://quay.io/strimzi-helm/strimzi-kafka-operator \
        --version 1.4.0 \
        -n kafka
fi

echo "Waiting for Strimzi Operator..."
kubectl rollout status deployment/strimzi-cluster-operator \
    -n kafka --timeout=300s

echo "Deploying Kafka Cluster..."
kubectl apply -f config/kafka-cluster.yaml

echo "Waiting for Kafka Cluster..."
kubectl wait kafka/my-cluster \
    -n kafka --for=condition=Ready --timeout=600s

echo "Creating Kafka Topic..."
kubectl apply -f config/kafka-topic.yaml

echo "Waiting for Kafka Topic..."
kubectl wait kafkatopic/demo-topic \
    -n kafka --for=condition=Ready --timeout=300s

echo "Kafka Demo is ready!"
