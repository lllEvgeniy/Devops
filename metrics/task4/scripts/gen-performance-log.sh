#!/usr/bin/env bash
# Генерация тестовых строк в task4/logs/performance.log для Задания 5
# Формат: ts=ISO8601 code=200 duration_ms=150 size_bytes=1024
# Запуск: ./scripts/gen-performance-log.sh   или   bash task4/scripts/gen-performance-log.sh

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="${SCRIPT_DIR}/../logs/performance.log"
mkdir -p "$(dirname "$LOG_FILE")"

# Несколько строк с разными code, duration_ms, size_bytes (в т.ч. >500ms и >1000ms для алерта)
for i in 1 2 3 4 5 6 7 8 9 10; do
  ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  case $((i % 5)) in
    0) code=200; dur=120;  sz=1024 ;;
    1) code=200; dur=800;  sz=2048 ;;
    2) code=404; dur=50;   sz=256  ;;
    3) code=500; dur=1500; sz=0    ;;
    *) code=200; dur=300; sz=512  ;;
  esac
  echo "ts=${ts} code=${code} duration_ms=${dur} size_bytes=${sz}" >> "$LOG_FILE"
  sleep 0.5
done
echo "Appended 10 lines to $LOG_FILE"
