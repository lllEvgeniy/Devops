#!/bin/bash
cd /home/jakins/project/devops/metrics/task1
if [ -f env.telegram ]; then set -a; source env.telegram; set +a; fi
exec python3 scripts/alert-webhook-receiver.py
