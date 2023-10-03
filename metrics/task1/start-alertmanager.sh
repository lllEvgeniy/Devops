#!/bin/bash
cd /home/jakins/project/devops/metrics/task1/alertmanager-0.30.1.linux-amd64
./alertmanager \
  --config.file=/home/jakins/project/devops/metrics/task1/monitoring/alertmanager/alertmanager.yml \
  --storage.path=./data
