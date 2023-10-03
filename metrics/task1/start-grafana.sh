#!/bin/bash
cd /home/jakins/project/devops/metrics/task1
./grafana-v11.0.0/bin/grafana server \
  --homepath=/home/jakins/project/devops/metrics/task1/grafana-v11.0.0 \
  --config=/home/jakins/project/devops/metrics/task1/grafana/grafana.ini
