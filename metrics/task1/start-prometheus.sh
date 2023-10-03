#!/bin/bash
cd /home/jakins/project/devops/metrics/task1/prometheus-3.9.1.linux-amd64
./prometheus --config.file=prometheus.yml --storage.tsdb.path=./data --web.enable-lifecycle
