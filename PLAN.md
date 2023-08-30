# План выполнения задачи: Развертывание кластера etcd + Patroni + PostgreSQL

## Общая структура проекта

```
Task-5/
├── ansible.cfg
├── inventories/
│   └── dev/
│       ├── hosts
│       └── group_vars/
│           ├── etcd.yml
│           ├── postgresql.yml
│           └── patroni.yml
├── playbooks/
│   ├── deploy-etcd.yml
│   ├── deploy-postgresql.yml
│   ├── deploy-patroni.yml
│   └── deploy-cluster.yml
└── roles/
    ├── etcd/
    │   ├── tasks/
    │   ├── templates/
    │   ├── files/
    │   ├── handlers/
    │   └── defaults/
    ├── postgresql/
    │   ├── tasks/
    │   ├── templates/
    │   ├── files/
    │   ├── handlers/
    │   └── defaults/
    └── patroni/
        ├── tasks/
        ├── templates/
        ├── files/
        ├── handlers/
        └── defaults/
```

---

## ЭТАП 1: Подготовка окружения и структуры проекта

### 1.1. Обновление inventory файла
- [x] Добавить группы хостов: [etcd], [postgresql], [patroni]
- [x] Определить минимум 3 хоста для etcd (etcd1, etcd2, etcd3)
- [x] Определить минимум 2 хоста для PostgreSQL/Patroni (node1, node2)
- [x] Указать IP-адреса и порты для каждого хоста
- [x] Добавить общие переменные (ansible_user, ssh ключи)

### 1.2. Создание структуры директорий для ролей
- [x] Создать директорию roles/etcd/ со стандартными поддиректориями
- [x] Создать директорию roles/postgresql/ со стандартными поддиректориями
- [x] Создать директорию roles/patroni/ со стандартными поддиректориями
- [x] Создать директорию playbooks/ для плейбуков развертывания

### 1.3. Создание group_vars файлов
- [x] Создать inventories/dev/group_vars/etcd.yml
- [x] Создать inventories/dev/group_vars/postgresql.yml
- [x] Создать inventories/dev/group_vars/patroni.yml

---

## ЭТАП 2: Роль etcd - Базовая структура

### 2.1. Создание defaults/main.yml для etcd
- [x] Определить переменную etcd_version (v3.5.15)
- [x] Определить переменную etcd_data_dir (/var/lib/etcd)
- [x] Определить переменную etcd_config_dir (/etc/etcd)
- [x] Определить переменные для портов (peer: 2380, client: 2379)
- [x] Определить переменные для TLS сертификатов
- [x] Определить переменную etcd_cluster_token
- [x] Определить переменные для initial-cluster

### 2.2. Создание tasks/main.yml для etcd - Установка
- [x] Задача: Создание системного пользователя etcd
- [x] Задача: Создание необходимых директорий
- [x] Задача: Скачивание архива etcd (использовать get_url)
- [x] Задача: Распаковка архива
- [x] Задача: Копирование бинарных файлов в /usr/bin/
- [x] Задача: Установка прав доступа на бинарные файлы

### 2.3. Создание tasks/main.yml для etcd - Генерация сертификатов
- [x] Задача: Создание директории для сертификатов
- [x] Задача: Генерация CA сертификата (использовать openssl или шаблон)
- [x] Задача: Генерация сертификатов для каждой ноды etcd
- [x] Задача: Установка прав доступа на сертификаты
- [x] Добавить тег: etcd_certs

### 2.4. Создание templates/etcd.conf.yml.j2
- [x] Шаблон конфигурации etcd с Jinja2 переменными
- [x] Переменные: name, data-dir, listen-peer-urls, listen-client-urls
- [x] Переменные: advertise-client-urls, initial-advertise-peer-urls
- [x] Переменные: initial-cluster, initial-cluster-token, initial-cluster-state
- [x] Переменные: client-transport-security, peer-transport-security
- [x] Использовать переменные из defaults и host_vars

### 2.5. Создание templates/etcd.service.j2
- [x] Шаблон systemd unit файла для etcd
- [x] Настройка User=etcd
- [x] Настройка ExecStart с путем к конфигу
- [x] Настройка Restart, RestartSec
- [x] Настройка зависимостей (After, Wants)

### 2.6. Создание tasks/main.yml для etcd - Конфигурация
- [x] Задача: Копирование шаблона конфигурации etcd.conf.yml
- [x] Задача: Копирование шаблона systemd unit файла
- [x] Задача: Выполнение systemctl daemon-reload
- [x] Задача: Включение сервиса etcd (enable)
- [x] Добавить тег: etcd_config

### 2.7. Создание handlers/main.yml для etcd
- [x] Handler: Перезагрузка systemd daemon
- [x] Handler: Перезапуск сервиса etcd
- [x] Handler: Проверка статуса кластера etcd

### 2.8. Создание tasks/main.yml для etcd - Запуск и проверка
- [x] Задача: Запуск сервиса etcd (только на первой ноде сначала)
- [x] Задача: Ожидание готовности etcd (использовать wait_for или uri)
- [x] Задача: Запуск сервиса на остальных нодах
- [x] Задача: Проверка членства в кластере (etcdctl member list)
- [x] Добавить тег: etcd_start

---

## ЭТАП 3: Роль PostgreSQL - Базовая структура ✅ ЗАВЕРШЕН

### 3.1. Создание defaults/main.yml для PostgreSQL
- [x] Определить переменную postgresql_version (16)
- [x] Определить переменную postgresql_data_dir (/data/16)
- [x] Определить переменную postgresql_config_dir (/data/16)
- [x] Определить переменную postgresql_log_dir (/data/log)
- [x] Определить переменную postgresql_port (5432)
- [x] Определить переменные для параметров postgresql.conf
- [x] Определить переменные для pg_hba.conf

### 3.2. Создание tasks/main.yml для PostgreSQL - Подготовка
- [x] Задача: Создание системного пользователя postgres (если не существует)
- [x] Задача: Настройка домашней директории postgres
- [x] Задача: Создание директорий для данных и логов
- [x] Задача: Установка прав доступа на директории
- [x] Задача: Создание директории для сокетов (/var/run/postgresql)

### 3.3. Создание tasks/main.yml для PostgreSQL - Установка
- [x] Задача: Добавление репозитория PostgreSQL (если нужно)
- [x] Задача: Установка пакетов PostgreSQL
- [x] Задача: Отключение стандартного сервиса postgresql (disable)
- [x] Задача: Остановка стандартного сервиса postgresql (stop)
- [x] Добавить тег: postgresql_install

### 3.4. Создание templates/postgresql.conf.j2
- [x] Шаблон основного конфигурационного файла PostgreSQL
- [x] Параметры: shared_buffers, wal_level, max_connections
- [x] Параметры: max_wal_senders, max_replication_slots
- [x] Параметры: hot_standby, synchronous_commit
- [x] Параметры: logging (log_directory, log_filename, etc.)
- [x] Использовать переменные из defaults

### 3.5. Создание templates/pg_hba.conf.j2
- [x] Шаблон файла pg_hba.conf
- [x] Правила для локальных подключений
- [x] Правила для репликации
- [x] Правила для сетевых подключений
- [x] Использовать переменные из defaults

### 3.6. Создание tasks/main.yml для PostgreSQL - Конфигурация
- [x] Задача: Копирование шаблона postgresql.conf
- [x] Задача: Копирование шаблона pg_hba.conf
- [x] Задача: Инициализация базы данных (initdb) - только если нужно
- [x] Задача: Создание пользователя для репликации (replicator)
- [x] Добавить тег: postgresql_config

### 3.7. Создание handlers/main.yml для PostgreSQL
- [x] Handler: Перезапуск PostgreSQL (но не используется напрямую, управляется Patroni)

---

## ЭТАП 4: Роль Patroni - Базовая структура ✅ ЗАВЕРШЕН

### 4.1. Создание defaults/main.yml для Patroni
- [x] Определить переменную patroni_version
- [x] Определить переменную patroni_install_dir (/opt/patroni)
- [x] Определить переменную patroni_config_file (/etc/patroni/config.yml)
- [x] Определить переменную patroni_scope (имя кластера)
- [x] Определить переменные для подключения к etcd (hosts, порты)
- [x] Определить переменные для REST API (listen, connect_address)
- [x] Определить переменные для TLS сертификатов
- [x] Определить переменные для bootstrap конфигурации

### 4.2. Создание tasks/main.yml для Patroni - Установка Python
- [x] Задача: Проверка наличия Python 3.12+
- [x] Задача: Установка зависимостей для компиляции Python (если нужно)
- [x] Задача: Скачивание и установка Python 3.12 (если нужно)
- [x] Задача: Создание символических ссылок python3 и pip3
- [x] Добавить тег: patroni_python

### 4.3. Создание tasks/main.yml для Patroni - Создание виртуального окружения
- [x] Задача: Создание виртуального окружения Python
- [x] Задача: Установка прав доступа на директорию виртуального окружения
- [x] Задача: Создание директории для пакетов Python

### 4.4. Создание tasks/main.yml для Patroni - Установка зависимостей
- [x] Задача: Скачивание wheel файлов и архивов зависимостей
- [x] Задача: Установка Patroni из локальных пакетов (pip install --no-index)
- [x] Задача: Установка psycopg2-binary
- [x] Задача: Установка прав доступа на директорию patroni
- [x] Добавить тег: patroni_install

### 4.5. Создание tasks/main.yml для Patroni - Подготовка сертификатов
- [x] Задача: Создание директории для TLS сертификатов
- [x] Задача: Копирование CA сертификата из etcd роли
- [x] Задача: Копирование сертификатов для ноды Patroni
- [x] Задача: Установка прав доступа на сертификаты
- [x] Добавить тег: patroni_certs

### 4.6. Создание templates/patroni-config.yml.j2
- [x] Шаблон конфигурационного файла Patroni
- [x] Секция scope и namespace
- [x] Секция name (имя ноды)
- [x] Секция log (настройки логирования)
- [x] Секция restapi (REST API настройки)
- [x] Секция ctl (настройки для patronictl)
- [x] Секция etcd3 (подключение к etcd кластеру)
- [x] Секция bootstrap (начальная конфигурация кластера)
- [x] Секция postgresql (настройки PostgreSQL)
- [x] Секция tags (теги для ноды)
- [x] Использовать переменные из defaults и host_vars

### 4.7. Создание templates/patroni.service.j2
- [x] Шаблон systemd unit файла для Patroni
- [x] Настройка User=postgres
- [x] Настройка ExecStart с путем к конфигу и виртуальным окружением
- [x] Настройка переменных окружения (PG_CONFIG, PATRONI_CONFIG_FILE)
- [x] Настройка Restart, RestartSec
- [x] Настройка зависимостей

### 4.8. Создание tasks/main.yml для Patroni - Конфигурация
- [x] Задача: Создание директории для логов Patroni
- [x] Задача: Копирование шаблона конфигурации Patroni
- [x] Задача: Валидация конфигурации Patroni (patroni --validate-config)
- [x] Задача: Копирование шаблона systemd unit файла
- [x] Задача: Выполнение systemctl daemon-reload
- [x] Задача: Включение сервиса Patroni (enable)
- [x] Добавить тег: patroni_config

### 4.9. Создание handlers/main.yml для Patroni
- [x] Handler: Перезагрузка systemd daemon
- [x] Handler: Перезапуск сервиса Patroni
- [x] Handler: Проверка статуса кластера Patroni

### 4.10. Создание tasks/main.yml для Patroni - Запуск и проверка
- [x] Задача: Запуск сервиса Patroni
- [x] Задача: Ожидание регистрации в etcd
- [x] Задача: Проверка статуса кластера (patronictl list)
- [x] Добавить тег: patroni_start

---

## ЭТАП 5: Создание плейбуков развертывания

### 5.1. Создание playbooks/deploy-etcd.yml
- [x] Определить хосты: группа [etcd]
- [x] Применить роль etcd
- [x] Добавить теги: etcd_setup, etcd_verify
- [x] Добавить обработку ошибок
- [x] Добавить проверки после развертывания

### 5.2. Создание playbooks/deploy-postgresql.yml
- [x] Определить хосты: группа [postgresql]
- [x] Применить роль postgresql
- [x] Добавить теги: db_setup, postgresql_verify
- [x] Добавить проверки после установки

### 5.3. Создание playbooks/deploy-patroni.yml
- [x] Определить хосты: группа [postgresql]
- [x] Применить роль patroni
- [x] Добавить теги: patroni_setup, patroni_verify
- [x] Добавить проверки после развертывания

### 5.4. Создание playbooks/deploy-cluster.yml
- [x] Главный плейбук, который вызывает все остальные
- [x] Этап 0: Настройка DNS и /etc/hosts
- [x] Этап 1: Развертывание etcd (с тегом etcd_setup)
- [x] Этап 2: Развертывание PostgreSQL (с тегом db_setup)
- [x] Этап 3: Развертывание Patroni (с тегом patroni_setup)
- [x] Этап 4: Базовая проверка работоспособности кластера
- [x] Добавить обработку ошибок на каждом этапе
- [x] Добавить проверки работоспособности кластера

---

## ЭТАП 6: Определение переменных в group_vars

### 6.1. Создание inventories/dev/group_vars/etcd.yml
- [x] Список всех нод etcd с их именами и IP
- [x] Настройки портов (peer, client)
- [x] Настройки TLS
- [x] Настройки кластера (token, state)
- [x] Пути к директориям и файлам

### 6.2. Создание inventories/dev/group_vars/postgresql.yml
- [x] Версия PostgreSQL
- [x] Пути к директориям данных и логов
- [x] Параметры конфигурации PostgreSQL
- [x] Настройки репликации
- [x] Пароли для пользователей (в переменных, TODO: использовать vault)

### 6.3. Создание inventories/dev/group_vars/patroni.yml
- [x] Имя кластера (scope)
- [x] Список хостов etcd для подключения
- [x] Настройки REST API
- [x] Настройки bootstrap
- [x] Параметры PostgreSQL для Patroni
- [x] Настройки синхронной репликации

### 6.4. Создание host_vars файлов (опционально)
- [x] Создать host_vars/etcd1.yml с уникальными параметрами
- [x] Создать host_vars/etcd2.yml
- [x] Создать host_vars/etcd3.yml
- [x] Создать host_vars/node1.yml (с priority: 100)
- [x] Создать host_vars/node2.yml (с priority: 90)

---

## ЭТАП 7: Дополнительные задачи и улучшения

### 7.1. Создание задач проверки работоспособности
- [x] Задача проверки etcd кластера (etcdctl endpoint health)
- [x] Задача проверки статуса Patroni кластера (patronictl list)
- [x] Задача проверки репликации PostgreSQL
- [x] Добавить эти задачи в отдельный плейбук verify-cluster.yml

### 7.2. Создание задач для тестирования failover
- [x] Задача для остановки лидера PostgreSQL
- [x] Задача для проверки автоматического переключения
- [x] Задача для проверки восстановления после перезапуска
- [x] Создан отдельный плейбук test-failover.yml

### 7.3. Добавление тегов во все задачи
- [x] Проверено наличие тегов во всех ролях
- [x] Добавлены теги для выборочного запуска:
  - etcd_setup, etcd_certs, etcd_config, etcd_start, etcd_verify
  - db_setup, postgresql_install, postgresql_config, postgresql_verify
  - patroni_setup, patroni_python, patroni_install, patroni_config, patroni_start, patroni_verify

### 7.4. Оптимизация и проверка линтером
- [x] Запущен ansible-lint на все плейбуки и роли
- [x] Исправлены предупреждения линтера
- [x] Убраны излишние shell задачи, заменены на модули Ansible где возможно
- [x] Проверена правильность имен переменных
- [x] Создан файл .ansible-lint с конфигурацией

### 7.5. Создание README с инструкциями
- [x] Описание структуры проекта
- [x] Инструкции по запуску плейбуков
- [x] Описание переменных
- [x] Примеры использования тегов
- [x] Инструкции по проверке работоспособности
- [x] Создан файл TROUBLESHOOTING.md

---

## ЭТАП 8: Тестирование и отладка

### 8.1. Тестирование роли etcd
- [x] Запущен плейбук deploy-cluster.yml на тестовых хостах
- [x] Проверена установка и конфигурация
- [x] Проверен запуск кластера etcd
- [x] Проверена взаимная видимость нод
- [x] Исправлены найденные ошибки (DNS, таймауты, проверка здоровья)

### 8.2. Тестирование роли PostgreSQL
- [x] Запущен плейбук deploy-cluster.yml
- [x] Проверена установка PostgreSQL
- [x] Проверены конфигурационные файлы
- [x] Исправлены найденные ошибки (apt lock)

### 8.3. Тестирование роли Patroni
- [x] Запущен плейбук deploy-cluster.yml
- [x] Проверена установка Patroni
- [x] Проверено подключение к etcd
- [x] Проверен запуск Patroni
- [x] Исправлены найденные ошибки (Python установка, apt lock)

### 8.4. Интеграционное тестирование
- [x] Запущен полный плейбук deploy-cluster.yml
- [x] Проверена работа всего кластера
- [x] Проверена репликация данных
- [x] Протестирован failover (test-failover.yml)
- [x] Исправлены найденные ошибки

---

## ЭТАП 9: Финальная проверка и документация

### 9.1. Финальная проверка всех требований
- [x] Проверено выполнение всех пунктов задания
- [x] Убеждены в наличии всех ролей и плейбуков
- [x] Проверено наличие тегов
- [x] Проверено использование шаблонов Jinja2
- [x] Проверено использование переменных в group_vars/host_vars

### 9.2. Подготовка к коммиту в Git
- [x] Проверен .gitignore (если есть)
- [x] Убеждены, что секреты не попадут в репозиторий (пароли в переменных, TODO: vault)
- [x] Создан отчет PLAN_STATUS.md с детальным статусом выполнения

---

## Порядок выполнения этапов

1. **Сначала**: Этап 1 (Подготовка структуры)
2. **Затем**: Этапы 2, 3, 4 (Создание ролей по очереди)
3. **Потом**: Этап 5 (Создание плейбуков)
4. **Далее**: Этап 6 (Определение переменных)
5. **Затем**: Этап 7 (Улучшения)
6. **После**: Этап 8 (Тестирование)
7. **В конце**: Этап 9 (Финальная проверка)

---

## Важные замечания

- Все пароли должны храниться в Ansible Vault или в переменных окружения
- Сертификаты можно генерировать автоматически или копировать из подготовленных файлов
- Порядок запуска etcd нод важен - первая нода должна запуститься в течение 30 секунд
- После первого запуска etcd кластера нужно изменить initial-cluster-state на "existing"
- Patroni управляет PostgreSQL, поэтому стандартный сервис PostgreSQL должен быть отключен
- Все задачи должны быть идемпотентными (можно запускать многократно без побочных эффектов)
