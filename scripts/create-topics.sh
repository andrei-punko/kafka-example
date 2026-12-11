#!/usr/bin/env bash
set -euo pipefail

: "${KAFKA_BOOTSTRAP:?KAFKA_BOOTSTRAP is required}"
PARTITIONS="${KAFKA_PARTITIONS:-1}"
REPLICATION="${KAFKA_REPLICATION_FACTOR:-1}"
TOPICS="${KAFKA_TOPICS:-users orders notifications}"

ready=false
for attempt in $(seq 1 60); do
    if kafka-topics --bootstrap-server "$KAFKA_BOOTSTRAP" --list >/dev/null 2>&1; then
        ready=true
        break
    fi
    echo "Waiting for Kafka at $KAFKA_BOOTSTRAP (attempt $attempt/60)..."
    sleep 2
done

if [ "$ready" != "true" ]; then
    echo "Kafka at $KAFKA_BOOTSTRAP is not reachable" >&2
    exit 1
fi

for topic in $TOPICS; do
    kafka-topics --bootstrap-server "$KAFKA_BOOTSTRAP" \
        --create --if-not-exists \
        --topic "$topic" \
        --partitions "$PARTITIONS" \
        --replication-factor "$REPLICATION"
done

echo "Default topics created: $TOPICS"
