# Kafka on K3s with Strimzi

A lightweight Apache Kafka demo that runs on a local K3s cluster using the
Strimzi operator. The Kafka broker uses KRaft mode, so ZooKeeper is not
required.

## Components

- **WSL2** - optional Linux environment on Windows
- **K3s** - lightweight Kubernetes distribution
- **Kubectl** - Kubernetes command-line tool
- **Helm** - Helm package manager
- **Strimzi** - Kafka operator for Kubernetes
- **Apache Kafka** - event streaming platform running with KRaft

## Architecture

```text
K3s cluster
└── kafka namespace
    ├── Strimzi Cluster Operator
    ├── KafkaNodePool (dual-role)
    ├── Kafka cluster (my-cluster)
    │   ├── Internal listener: my-cluster-kafka-bootstrap:9092
    │   └── KafkaTopic: demo-topic
    │       ├── Producer
    │       └── Consumer
    └── Kafka UI
```

The included [Kafka configuration](config/kafka-cluster.yaml) creates one
broker/controller pod with ephemeral storage. This setup is intended for local
development and demos, not production use.

## Prerequisites

- A running K3s cluster
- `kubectl`
- `helm`
- A shell with access to the cluster

On a typical K3s installation, the cluster credentials are available at
`/etc/rancher/k3s/k3s.yaml`.

## Quick Start

From the repository root:

```bash
chmod +x script/*.sh
./script/install.sh
```

The install script:

1. Creates the `kafka` namespace.
2. Installs Strimzi `1.4.0` with Helm.
3. Deploys the `dual-role` Kafka node pool and `my-cluster` Kafka resource.
4. Creates the `demo-topic` topic.
5. Deploys Kafka UI and waits for it to become available.

The scripts default `KUBECONFIG` to `/etc/rancher/k3s/k3s.yaml` unless it is
already set.

## Manual Deployment

If you prefer to deploy each resource yourself:

```bash
kubectl create namespace kafka --dry-run=client -o yaml | kubectl apply -f -

helm install strimzi \
  oci://quay.io/strimzi-helm/strimzi-kafka-operator \
  --version 1.4.0 \
  -n kafka

kubectl apply -f config/kafka-cluster.yaml
kubectl apply -f config/kafka-topic.yaml
kubectl apply -f config/kafka-ui.yaml
```

## Verify the Deployment

```bash
kubectl get nodes
kubectl get pods -n kafka
kubectl get kafka -n kafka
kubectl get kafkanodepool -n kafka
kubectl get kafkatopic -n kafka
kubectl get deployment kafka-ui -n kafka
```

The Kafka resource and topic should eventually show as ready. Wait for the
installation with:

```bash
kubectl wait kafka/my-cluster -n kafka \
  --for=condition=Ready --timeout=600s

kubectl wait kafkatopic/demo-topic -n kafka \
  --for=condition=Ready --timeout=300s

kubectl rollout status deployment/kafka-ui -n kafka --timeout=300s
```

## Kafka UI

Forward the UI service to your local machine:

```bash
kubectl port-forward service/kafka-ui -n kafka 8080:8080
```

Open [http://localhost:8080](http://localhost:8080). Keep the port-forward
command running while using the UI; press `Ctrl+C` to stop it.

## Produce and Consume Messages

Open two terminals in the repository root and ensure both use the same K3s
cluster.

### Start the Consumer

In Terminal 1:

```bash
./script/consumer.sh
```

The consumer starts in `--from-beginning` mode and waits for messages.

### Start the Producer

In Terminal 2:

```bash
./script/producer.sh
```

Enter a message and press Enter:

```text
Hello Kafka!
```

The consumer should print the message:

```text
Hello Kafka!
```

Press `Ctrl+C` in both terminals to stop the console clients.

## Access Details

The demo uses a plain-text internal listener only:

| Setting | Value |
| --- | --- |
| Bootstrap service | `my-cluster-kafka-bootstrap` |
| Port | `9092` |
| Topic | `demo-topic` |
| Namespace | `kafka` |

The listener is available from pods inside the Kubernetes cluster. It is not
configured as an external NodePort or LoadBalancer service.

## Selecting the K3s Context

If Docker Desktop or another Kubernetes distribution is installed, `kubectl`
may use the wrong cluster.

Check the current context and node list:

```bash
kubectl config current-context
kubectl get nodes
```

Set `KUBECONFIG` to the K3s configuration for the current shell:

```bash
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
kubectl get nodes
```

The K3s node should have a `Ready` status. To make the setting persistent:

```bash
echo 'export KUBECONFIG=/etc/rancher/k3s/k3s.yaml' >> ~/.bashrc
source ~/.bashrc
```

If `kubectl` has multiple contexts, you can also verify available contexts with:

```bash
kubectl config get-contexts
kubectl config use-context <k3s-context-name>
```

## Cleanup

Remove the Kafka demo resources while preserving the Strimzi operator and K3s:

```bash
./script/cleanup.sh
```

The cleanup script asks for confirmation before deleting:

- `demo-topic`
- `my-cluster`
- `dual-role`

To uninstall Strimzi from the `kafka` namespace:

```bash
helm uninstall strimzi -n kafka
kubectl delete namespace kafka
```

## Troubleshooting

### Strimzi pod is not ready

Inspect the operator status and logs:

```bash
kubectl get pods -n kafka
kubectl describe deployment strimzi-cluster-operator -n kafka
kubectl logs deployment/strimzi-cluster-operator -n kafka
```

### Kafka or topic resource reports an error

```bash
kubectl describe kafka my-cluster -n kafka
kubectl describe kafkatopic demo-topic -n kafka
kubectl get events -n kafka --sort-by=.metadata.creationTimestamp
```

### Kafka pod is not starting

```bash
kubectl get pods -n kafka
kubectl describe pod my-cluster-dual-role-0 -n kafka
kubectl logs my-cluster-dual-role-0 -n kafka
```
