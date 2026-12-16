#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

require_commands kubectl
check_kubernetes_connection

echo "Cleaning up Kafka Demo..."

if ! read -r -p "Delete Kafka Demo resources? (y/N): " confirm; then
    confirm="n"
fi

if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo "Deleting Kafka Topic..."
kubectl delete kafkatopic "${TOPIC}" \
    -n "${NAMESPACE}" --ignore-not-found

echo "Deleting Kafka Cluster..."
kubectl delete kafka "${CLUSTER}" \
    -n "${NAMESPACE}" --ignore-not-found

echo "Deleting Kafka Node Pool..."
kubectl delete kafkanodepool "${NODE_POOL}" \
    -n "${NAMESPACE}" --ignore-not-found

echo "Cleanup completed!"
echo "Strimzi Operator and K3s are preserved."
