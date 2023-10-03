#!/bin/bash
# Проверка задания 5: Alertmanager, алерт CPU >80%, уведомления.

set -e
echo "=== 0. Node Exporter (для метрик CPU) ==="
curl -s -o /dev/null -w "node_exporter :9100 → HTTP %{http_code}\n" http://127.0.0.1:9100/metrics 2>/dev/null || { echo "node_exporter недоступен. Запустите: sudo systemctl start node_exporter"; exit 1; }

echo ""
echo "=== 1. Alertmanager установлен и запущен ==="
curl -s -o /dev/null -w "HTTP %{http_code}: %{url_effective}\n" http://127.0.0.1:9093/-/healthy || { echo "Alertmanager не доступен на :9093"; exit 1; }

echo ""
echo "=== 2. Prometheus знает об Alertmanager ==="
grep -A2 'alertmanagers:' /home/jakins/project/devops/metrics/task1/prometheus-3.9.1.linux-amd64/prometheus.yml | grep -q 9093 && echo "OK: targets включают :9093" || { echo "FAIL: 9093 не найден"; exit 1; }

echo ""
echo "=== 3. Правило алерта CPU >80% ==="
grep -A1 'alert: HighCpuUsage' /home/jakins/project/devops/metrics/task1/prometheus-rules/cpu_alert.yaml || true

echo ""
echo "=== 4. Уведомления (webhook) ==="
LOG=/home/jakins/project/devops/metrics/task1/alertmanager-notifications.log
if [ -f "$LOG" ] && [ -s "$LOG" ]; then
  echo "Получены уведомления (последняя запись):"
  tail -1 "$LOG" | python3 -c "import sys,json; d=json.loads(sys.stdin.read()); print('  ts:', d.get('ts')); [print('  alert:', a.get('labels',{}).get('alertname'), a.get('status')) for g in d.get('payload',{}).get('alerts',[])]" 2>/dev/null || tail -1 "$LOG"
else
  echo "Файл уведомлений пуст или отсутствует. Запустите нагрузку: ./task1/scripts/cpu-load.sh 120"
fi
