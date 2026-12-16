#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

require_commands kubectl helm
check_kubernetes_connection

echo "Creating Kafka namespace..."
kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml \
    | kubectl apply -f -

echo "Installing Strimzi Operator..."
if ! helm status strimzi -n "${NAMESPACE}" >/dev/null 2>&1; then
    helm install strimzi \
        oci://quay.io/strimzi-helm/strimzi-kafka-operator \
        --version 1.4.0 \
        -n "${NAMESPACE}"
fi

echo "Waiting for Strimzi Operator..."
kubectl rollout status deployment/strimzi-cluster-operator \
    -n "${NAMESPACE}" --timeout=300s

echo "Deploying Kafka Cluster..."
kubectl apply -f "${PROJECT_DIR}/config/kafka-cluster.yaml"

echo "Waiting for Kafka Cluster..."
kubectl wait "kafka/${CLUSTER}" \
    -n "${NAMESPACE}" --for=condition=Ready --timeout=600s

echo "Creating Kafka Topic..."
kubectl apply -f "${PROJECT_DIR}/config/kafka-topic.yaml"

echo "Waiting for Kafka Topic..."
kubectl wait "kafkatopic/${TOPIC}" \
    -n "${NAMESPACE}" --for=condition=Ready --timeout=300s

echo "Deploying Kafka UI..."
kubectl apply -f "${PROJECT_DIR}/config/kafka-ui.yaml"

echo "Waiting for Kafka UI..."
kubectl rollout status deployment/kafka-ui \
    -n "${NAMESPACE}" --timeout=300s

echo "Kafka Demo is ready!"
