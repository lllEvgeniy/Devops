#!/bin/bash
# Симуляция нагрузки на CPU для проверки алерта HighCpuUsage (>80%).
# Запускает нагрузку на DURATION секунд, затем останавливает.

DURATION="${1:-120}"
N=$(nproc 2>/dev/null || echo 4)

cleanup() {
  echo "Останавливаю нагрузку..."
  kill $(jobs -p) 2>/dev/null
  exit 0
}
trap cleanup SIGINT SIGTERM

echo "Симуляция нагрузки на CPU: $N поток(ов), ${DURATION} сек."
if command -v stress-ng &>/dev/null; then
  stress-ng --cpu "$N" -l 90 --timeout "$DURATION"
elif command -v stress &>/dev/null; then
  stress --cpu "$N" --timeout "${DURATION}s"
else
  for _ in $(seq 1 "$N"); do
    while true; do :; done &
  done
  sleep "$DURATION"
  kill $(jobs -p) 2>/dev/null
fi
