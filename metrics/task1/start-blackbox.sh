#!/bin/bash
cd "$(dirname "$0")/blackbox_exporter-0.26.0.linux-amd64"
exec ./blackbox_exporter --config.file=blackbox.yml --web.listen-address=:9115
