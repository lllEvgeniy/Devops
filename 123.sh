#!/bin/bash

PASSWORD="rank47431"
USER="root"  # ← теперь подключаемся напрямую как root
PUBKEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGMYKcLzIu75K9+s7NCmvH8laW2eQuFjH0bAzC1f5JzM jakins@Plus"

SERVERS=(
    185.246.222.205
    185.246.222.203
    185.246.222.200
)
ssh-keygen -f '/home/jakins/.ssh/known_hosts' -R '185.246.222.203'
ssh-keygen -f '/home/jakins/.ssh/known_hosts' -R '185.246.222.200'
ssh-keygen -f '/home/jakins/.ssh/known_hosts' -R '185.246.222.205'

for IP in "${SERVERS[@]}"; do
    echo "=== Обработка сервера: $IP ==="

    sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USER@$IP" "
        mkdir -p /root/.ssh &&
        echo '$PUBKEY' >> /root/.ssh/authorized_keys &&
        chmod 700 /root/.ssh &&
        chmod 600 /root/.ssh/authorized_keys &&
        chown -R root:root /root/.ssh &&
        echo '✅ Ключ успешно добавлен для root на $IP'
    " || {
        echo "❌ Ошибка при подключении или выполнении команды на $IP"
    }

    echo ""
done