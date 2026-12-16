#!/usr/bin/env bash

export KUBECONFIG="${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}"

NAMESPACE="kafka"
CLUSTER="my-cluster"
NODE_POOL="dual-role"
TOPIC="demo-topic"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"

require_commands() {
    local command_name

    for command_name in "$@"; do
        if ! command -v "$command_name" >/dev/null 2>&1; then
            echo "Error: required command '$command_name' was not found." >&2
            exit 1
        fi
    done
}

check_kubernetes_connection() {
    if ! kubectl cluster-info >/dev/null 2>&1; then
        echo "Error: cannot connect to Kubernetes." >&2
        echo "Check KUBECONFIG (currently: ${KUBECONFIG})." >&2
        exit 1
    fi
}
