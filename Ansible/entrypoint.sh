#!/bin/bash

# Генерация SSH ключей хоста, если их нет
if [ ! -f /etc/ssh/ssh_host_rsa_key ]; then
    ssh-keygen -A
fi

# Добавление SSH публичного ключа для пользователя ansible
if [ -n "$SSH_PUBLIC_KEY" ]; then
    if ! grep -qF "$SSH_PUBLIC_KEY" /home/ansible/.ssh/authorized_keys 2>/dev/null; then
        echo "$SSH_PUBLIC_KEY" >> /home/ansible/.ssh/authorized_keys
        chmod 600 /home/ansible/.ssh/authorized_keys
        chown ansible:ansible /home/ansible/.ssh/authorized_keys
    fi
fi

# Добавление SSH публичного ключа для root (если нужен)
if [ -n "$SSH_PUBLIC_KEY" ]; then
    mkdir -p /root/.ssh
    if ! grep -qF "$SSH_PUBLIC_KEY" /root/.ssh/authorized_keys 2>/dev/null; then
        echo "$SSH_PUBLIC_KEY" >> /root/.ssh/authorized_keys
        chmod 600 /root/.ssh/authorized_keys
    fi
fi

# Запуск SSH сервера в foreground режиме
exec /usr/sbin/sshd -D
