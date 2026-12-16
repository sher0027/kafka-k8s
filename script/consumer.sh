#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

require_commands kubectl
check_kubernetes_connection

echo "Starting Kafka Consumer..."

kubectl wait "pod/${CLUSTER}-${NODE_POOL}-0" \
    -n "${NAMESPACE}" --for=condition=Ready --timeout=300s

kubectl exec -it "${CLUSTER}-${NODE_POOL}-0" -n "${NAMESPACE}" -- \
    bin/kafka-console-consumer.sh \
    --bootstrap-server "${CLUSTER}-kafka-bootstrap:9092" \
    --topic "${TOPIC}" \
    --from-beginning

