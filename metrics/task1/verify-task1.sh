#!/bin/bash
# Задание 1 — проверка: node-exporter, Prometheus, prometheus.yml, Targets, метрики

set -e
echo "=== 1. Node-exporter установлен и запущен ==="
systemctl is-active node_exporter
curl -s -o /dev/null -w "HTTP %{http_code}: %{url_effective}\n" http://127.0.0.1:9100/metrics

echo ""
echo "=== 2. Prometheus запущен ==="
curl -s http://127.0.0.1:9090/-/healthy
echo ""

echo ""
echo "=== 3. prometheus.yml содержит job node_exporter ==="
grep -A5 'job_name: "node_exporter"' /home/jakins/project/devops/metrics/task1/prometheus-3.9.1.linux-amd64/prometheus.yml || true

echo ""
echo "=== 4. Node-exporter в Status → Targets (UP) ==="
curl -s 'http://127.0.0.1:9090/api/v1/targets' | python3 -c "
import sys, json
d = json.load(sys.stdin)
for t in d.get('data', {}).get('activeTargets', []):
    if t['labels']['job'] == 'node_exporter':
        print('job:', t['labels']['job'], '| health:', t['health'], '| URL:', t['scrapeUrl'])
        break
else:
    print('node_exporter target not found')
    sys.exit(1)
"

echo ""
echo "=== 5. Запрос всех метрик node-exporter: {job=\"node_exporter\"} ==="
N=$(curl -sG 'http://127.0.0.1:9090/api/v1/query' --data-urlencode 'query={job="node_exporter"}' | python3 -c "
import sys, json
d = json.load(sys.stdin)
r = d.get('data', {}).get('result', [])
print(len(r))
")
echo "Количество метрик (time series): $N"
