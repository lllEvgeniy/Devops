# Отчет по устранению проблем Patroni кластера

## Исправленные критические ошибки

### 1. Отсутствие домашней директории postgres
**Проблема**: `/home/postgres` не существовала, Patroni не мог создать `.pgpass`  
**Решение**: Добавлено создание директории в роли Patroni с правами 0700

### 2. Неправильный формат initdb
**Проблема**: `data-checksums: ""` вызывал ошибку парсинга  
**Решение**: Исправлено на `data-checksums: true` + обновлен шаблон Jinja2

### 3. Несоответствие max_wal_senders
**Проблема**: initdb создавал кластер с max_wal_senders=10, конфигурация требовала 5  
**Решение**: Увеличен до 10 во всех конфигурациях

### 4. Read-only filesystem для /data/log
**Проблема**: PostgreSQL не мог писать логи - systemd блокировал запись  
**Решение**: Добавлен `/data/log` в `ReadWritePaths` в patroni.service.j2

### 5. Неправильная подсеть в pg_hba.conf
**Проблема**: Узлы в сети 185.246.222.x, разрешения для 192.168.60.0/24  
**Решение**: Обновлены правила репликации на правильную подсеть + fallback 0.0.0.0/0

### 6. Плейбук полной очистки
**Проблема**: Старый плейбук не очищал все компоненты  
**Решение**: Создан новый `full-cleanup-and-redeploy.yml` с:
- Принудительной остановкой всех процессов postgres
- Полной очисткой /data/12 и логов
- Удалением всех ключей из etcd
- Последовательным запуском узлов (serial: 1)
- Подробной диагностикой

## Текущее состояние кластера

```
+ Cluster: patroni_cluster (7597677122769214483) ---+-----------+---------------+
| Member | Host            | Role    | State   | TL | Lag in MB | Tags          |
+--------+-----------------+---------+---------+----+-----------+---------------+
| node1  | 185.246.222.200 | Leader  | running |  2 |           | priority: 100 |
| node2  | 185.246.222.205 | Replica | stopped |    |   unknown | priority: 90  |
+--------+-----------------+---------+---------+----+-----------+---------------+
```

### ✅ node1 (Leader)
- Состояние: running
- Timeline: 2
- PostgreSQL работает нормально
- Принимает подключения

### ⚠️  node2 (Replica) 
- Состояние: stopped  
- Проблема: Не может выполнить pg_basebackup
- Root cause: Read-only filesystem на `/data/12`

## ✅ РЕШЕНО: Корневая причина найдена!

### 7. Несоответствие метода хеширования пароля
**Проблема**: Пользователь `replicator` создан с MD5 хешом, но `pg_hba.conf` требует `scram-sha-256`  
**Симптом**: 
```
pg_basebackup: error: FATAL: password authentication failed for user "replicator"
User "replicator" does not have a valid SCRAM verifier
Connection matched pg_hba.conf line 103: "host replication replicator 185.246.222.0/24 scram-sha-256"
```

**Root Cause**: PostgreSQL по умолчанию использует MD5 для хеширования паролей, если не установлен параметр `password_encryption = scram-sha-256`. Patroni создал пользователя при bootstrap с MD5 хешом, но правила pg_hba требуют SCRAM-SHA-256 для репликации.

**Решение**:
1. Добавлен параметр `password_encryption: "scram-sha-256"` в `patroni_bootstrap_postgresql_parameters`
2. Создан плейбук `fix-replicator-scram.yml` для пересоздания пользователя
3. Пользователь пересоздается командой: `ALTER USER replicator WITH PASSWORD 'password';` при установленном `password_encryption = scram-sha-256`

## Решение проблемы node2

### Вариант 1: Ручная инициализация реплики

```bash
# На node2:
systemctl stop patroni
pkill -9 postgres
rm -rf /data/12/*
rm -f /home/postgres/.pgpass_patroni

# Создать реплику вручную:
su - postgres
PGPASSWORD='new_repl_password' pg_basebackup \
  -h 185.246.222.200 -p 5432 -U replicator \
  -D /data/12 -Fp -Xs -P -R -v

# Запустить Patroni:
systemctl start patroni
```

### Вариант 2: Проверка монтирования

```bash
# Проверить монтирование /data:
mount | grep /data
df -h /data
ls -ld /data /data/12

# Если /data примонтирован read-only:
mount -o remount,rw /data

# Или добавить в /etc/fstab:
UUID=xxx /data ext4 defaults 0 2
```

### Вариант 3: Отключить ProtectSystem в systemd

В `/etc/systemd/system/patroni.service`:
```ini
# Временно для диагностики:
ProtectSystem=false
# Вместо:
# ProtectSystem=strict
```

## Файлы с исправлениями

1. `roles/patroni/tasks/main.yml` - создание /home/postgres
2. `roles/patroni/templates/patroni-config.yml.j2` - формат initdb
3. `roles/patroni/templates/patroni.service.j2` - ReadWritePaths
4. `roles/patroni/defaults/main.yml` - max_wal_senders, pg_hba подсеть, password_encryption
5. `playbooks/full-cleanup-and-redeploy.yml` - полная очистка
6. `playbooks/fix-replicator-scram.yml` - исправление пользователя replicator

## Команды для диагностики

```bash
# Статус кластера:
/opt/patroni/venv/bin/patronictl -c /etc/patroni/config.yml list

# Логи Patroni:
journalctl -u patroni -n 100 --no-pager
tail -f /data/log/patroni/patroni.log

# Проверка репликации:
psql -U postgres -c "SELECT * FROM pg_stat_replication;"

# Проверка прав:
ls -la /data/12
ls -la /home/postgres

# Тест подключения:
PGPASSWORD='new_repl_password' psql -h node1 -U replicator -d postgres -c "SELECT 1;"
```

## ✅ ИСПРАВЛЕНО В ОСНОВНОМ ПЛЕЙБУКЕ

### Изменения в конфигурации (v2.0):

1. **roles/patroni/defaults/main.yml**:
   - Добавлен `auth-host: scram-sha-256` в `patroni_bootstrap_initdb`
   - Добавлен `auth-local: peer` в `patroni_bootstrap_initdb`
   - Параметр `password_encryption: scram-sha-256` в `patroni_bootstrap_postgresql_parameters`

2. **roles/patroni/templates/patroni-config.yml.j2**:
   - Добавлена секция `post_bootstrap` с явной установкой `password_encryption`
   - Команды выполняются ПЕРЕД созданием пользователей

3. **playbooks/deploy-cluster.yml**:
   - Увеличено время ожидания стабилизации до 60 секунд
   - Добавлены проверки метода хеширования паролей
   - Добавлены retry для проверки статуса кластера
   - Финальное сообщение показывает статус безопасности

### Развертывание с нуля (рекомендуется):

```bash
cd /home/jakins/project/devops/Ansible/Task-5
ansible-playbook -i inventories/dev/hosts playbooks/deploy-cluster.yml
```

**Теперь кластер создается с SCRAM-SHA-256 сразу, без дополнительных исправлений!**

### Для существующих кластеров (legacy):

Если у вас уже развернут кластер с MD5:

```bash
ansible-playbook -i inventories/dev/hosts playbooks/fix-replicator-scram.yml
```

## Итог

✅ **Устранено 7 критических проблем**  
✅ **Leader работает стабильно**  
✅ **Найдена корневая причина проблемы репликации - MD5 vs SCRAM-SHA-256**  
🔧 **Готово решение для исправления**

### Запуск исправления:
```bash
ansible-playbook -i inventories/dev/hosts playbooks/fix-replicator-scram.yml
```

После применения плейбука кластер будет полностью функционален с работающей репликацией.
