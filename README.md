# Kafka in Docker: KRaft (no ZooKeeper)

[![Test Kafka Configurations](https://github.com/andrei-punko/kafka-example/actions/workflows/test.yml/badge.svg?branch=master)](https://github.com/andrei-punko/kafka-example/actions/workflows/test.yml)

Kafka 4.x in **KRaft** mode: a single-node setup and a three-broker cluster, both with the embedded
Kafka UI and an optional monitoring stack (Prometheus + Grafana).

Based on [Kafka Docker setup](https://www.baeldung.com/ops/kafka-docker-setup).

> ZooKeeper was deprecated in Kafka 3.5 and removed in 4.0, so KRaft is the only supported metadata
> mode here. There is no ZooKeeper container in this repository.

## Prerequisites

- Docker with Compose v2.20+ (the `include` directive is used to share the monitoring stack)
- Optional: [Kafka Tool](https://kafkatool.com/download.html) or any Kafka client

## How to start Kafka in single-node configuration

```bash
cd single-node
docker compose up
```

## How to start Kafka in cluster configuration (3 brokers)

```bash
cd cluster
docker compose up
```

All published ports are bound to `127.0.0.1`, so nothing is exposed to the network.
Both topologies use overlapping host ports (`29092`, `8080`, monitoring), so run them one at a time.

## Default topics

Created automatically by the `kafka-init` one-shot container once the broker is healthy:

| Topology    | Topics                                  | Partitions | Replication factor |
| ----------- | --------------------------------------- | ---------- | ------------------ |
| single-node | `users`, `orders`, `notifications`      | 1          | 1                  |
| cluster     | `users`, `orders`, `notifications`      | 3          | 3                  |

## Ports

| Service                   | single-node | cluster               |
| ------------------------- | ----------- | --------------------- |
| Kafka (host listener)     | `29092`     | `29092`, `39092`, `49092` |
| Kafka UI                  | `8080`      | `8080`                |
| Prometheus (monitoring)   | `9090`      | `9090`                |
| Grafana (monitoring)      | `3000`      | `3000`                |
| kafka-exporter (monitoring) | `9308`    | `9308`                |

## Kafka UI

Available at [http://localhost:8080](http://localhost:8080) after the containers start.

## Monitoring (optional)

Monitoring services are in the `monitoring` profile and are not started by default:

```bash
docker compose -f single-node/compose.yaml --profile monitoring up -d
```

- Prometheus: [http://localhost:9090](http://localhost:9090) — scrapes `kafka-exporter`
- Grafana: [http://localhost:3000](http://localhost:3000) — `admin` / `admin`;
  import dashboard **Kafka Exporter Overview** (ID `7589`)

Some panels stay empty until a producer/consumer generates traffic.

## How to connect

- Single-node bootstrap servers: `localhost:29092`
- Cluster bootstrap servers: `localhost:29092,localhost:39092,localhost:49092`

Inspect topics from inside a container:

```bash
docker compose -f single-node/compose.yaml exec kafka \
  kafka-topics --bootstrap-server localhost:9092 --describe
```

## Data persistence

Broker data is kept in named Docker volumes, so it survives `docker compose down`.
Run `docker compose down -v` to delete all data.

## How to clean up created Docker containers

Run from the folder where `docker compose up` was used:

```bash
docker compose down
```

## Project structure

```
single-node/
  compose.yaml              # one broker acting as broker + controller
cluster/
  compose.yaml              # three combined broker/controller nodes
monitoring/
  compose.yaml              # kafka-exporter, Prometheus, Grafana (profile: monitoring)
  prometheus.yml            # scrape config
  grafana/provisioning/     # Prometheus datasource
scripts/
  create-topics.sh          # env-driven topic initialization
.github/workflows/test.yml  # CI for both topologies
```

## GitHub Actions

The workflow validates both configurations on every push and pull request to `master`,
and can also be triggered manually:

- validates the compose file (`docker compose config`);
- starts the stack and waits for the broker healthcheck (no fixed sleeps);
- waits for `kafka-init` to finish with exit code 0;
- asserts that `users`, `orders`, `notifications` exist with the expected
  partition count and replication factor;
- collects logs on failure and always runs `docker compose down -v`.

To run it manually: **Actions** → **Test Kafka Configurations** → **Run workflow**.
