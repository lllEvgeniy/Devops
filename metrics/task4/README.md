# Задание 1: Loki + Promtail + Grafana

Настройка Loki (локальное хранилище), Promtail (сбор логов с хоста) и Grafana с подключённым Loki как источником данных.

## Требования

- Docker и Docker Compose
- Доступ на чтение к `/var/log` хоста (для Promtail)

## Запуск

Из корня репозитория:

```bash
docker compose -f task4/docker-compose.yaml up -d
```

Или из каталога `task4`:

```bash
cd task4 && docker compose up -d
```

## Проверка

1. **Loki** — доступен по адресу http://localhost:3100  
   - Готовность: http://localhost:3100/ready  
   - Метрики: http://localhost:3100/metrics  

2. **Grafana** — http://localhost:3000  
   - Логин: `admin`  
   - Пароль: `admin`  

3. **Подключение Loki в Grafana**  
   - Источник данных Loki подключается автоматически (provisioning).  
   - Меню: **Connections** → **Data sources** — должен быть источник **Loki**.  

4. **Просмотр логов по меткам**  
   - Меню: **Explore** (иконка компаса) → выбрать источник **Loki**.  
   - В поле запроса ввести: `{host="local"}` или `{service="syslog"}`.  
   - Нажать **Run query** — должны отображаться строки из syslog/messages.  

5. **Остановка**

```bash
docker compose -f task4/docker-compose.yaml down
```

С томами (очистка данных):

```bash
docker compose -f task4/docker-compose.yaml down -v
```

## Задание 2: LogQL

Примеры запросов LogQL (фильтрация, regex, rate, сложные запросы) — в файле **`task4/logql-queries.txt`**. Выполнять в Grafana → Explore → Loki.

## Задание 3: Несколько источников (nginx)

Promtail настроен на сбор **nginx**: `/var/log/nginx/access.log` (метка `type="access"`) и `/var/log/nginx/error.log` (метка `type="error"`). Если nginx не установлен, создайте каталог и пустые файлы на хосте (или установите nginx):

```bash
sudo mkdir -p /var/log/nginx
sudo touch /var/log/nginx/access.log /var/log/nginx/error.log
sudo chmod 644 /var/log/nginx/*.log
```

После перезапуска Promtail (`docker compose -f task4/docker-compose.yaml up -d --force-recreate promtail`) запросы по меткам `type="access"` и `type="error"` — в **`logql-queries.txt`** (раздел «Задание 3»): количество HTTP 200 в access.log, временной ряд процента 5xx в error.log.

### Как подтвердить выполнение Задания 3 (для отчёта/проверки)

**1. Подключение новых источников и метки**

- **Конфиг:** показать в `task4/promtail/config/promtail-config.yaml` два job: `nginx-access` (файл `access.log`, метка `type: access`) и `nginx-error` (файл `error.log`, метка `type: error`).
- **Grafana Explore:** выполнить по очереди и сделать скриншоты:
  - `{type="access"}` — видны строки из access.log (формат nginx combined).
  - `{type="error"}` — видны строки из error.log (с 500, 502 и т.п.).
  Так доказывается, что логи из двух файлов собираются и различаются по метке.

**2. Анализ данных**

- **Количество запросов с HTTP 200 в access.log:**  
  В Explore: запрос `count_over_time({type="access"} |= "200" [1h])`, тип **Range**, диапазон **Last 1 hour**.  
  Скриншот результата (в таблице — число, например 2 при двух строках с 200 в логе).

- **Временной ряд — процент ошибок 5xx в error.log:**  
  В Explore: запрос  
  `(sum(rate({type="error"} |~ "5[0-9]{2}" [5m])) / sum(rate({type="error"} [5m]))) * 100`  
  Визуализация **Time series**, диапазон **Last 1 hour**.  
  Скриншот графика (при двух строках с 5xx из двух записей в error.log — 100%).

**Итого для сдачи:** скриншоты/фрагменты конфига Promtail (nginx job + метки type), скриншот логов по `type="access"` и `type="error"`, скриншот запроса на количество 200 и скриншот графика процента 5xx.

## Задание 4: Оптимизация меток и хранение данных

**1. Управление метками**

В конфиге Promtail (`task4/promtail/config/promtail-config.yaml`) для каждого job добавлен этап **labeldrop** с меткой **`__path__`**: путь к файлу не отправляется в Loki как индексируемая метка. Это снижает кардинальность (меньше уникальных комбинаций меток) и ускоряет запросы. Для фильтрации по источнику по-прежнему используются метки **job**, **host**, **service**, **type**.

**2. Тестирование запросов**

- **До оптимизации:** закомментировать в конфиге Promtail блоки `- labeldrop: - __path__` во всех job, перезапустить Promtail (`docker compose -f task4/docker-compose.yaml up -d --force-recreate promtail`), подождать 1–2 мин.
- В Grafana → Explore выполнить запрос (например `{host="local"}` или `count_over_time({type="access"} |= "200" [1h])`), тип **Range**, диапазон **Last 1 hour**. Записать **Query time** (отображается под результатом).
- **После оптимизации:** вернуть этапы labeldrop, перезапустить Promtail, выполнить те же запросы и сравнить время. Ожидается уменьшение времени выполнения за счёт меньшего числа потоков в индексе Loki.

Примеры запросов для замера — в **`logql-queries.txt`**, раздел «Задание 4».

## Задание 5: Анализ производительности приложения по логам

**1. Сбор логов производительности**

- Promtail собирает **`/app-logs/performance.log`** в контейнере (монтируется из **`task4/logs/`** на хосте).
- Формат строки: `ts=2025-01-28T14:00:00Z code=200 duration_ms=150 size_bytes=1024` (время запроса, код ответа, время обработки в мс, размер ответа в байтах).
- Метка в Loki: **`job="perf"`**. Примеры LogQL — в **`logql-queries.txt`**, раздел «Задание 5».

**2. Тестовые данные**

- В репозитории уже есть **`task4/logs/performance.log`** с примером строк.
- Добавить ещё строки: `cd task4 && bash scripts/gen-performance-log.sh` (или вручную дописывать в тот же формат).
- Перезапуск Promtail после изменений: `docker compose -f task4/docker-compose.yaml up -d --force-recreate promtail`.

**3. Дашборд Grafana**

- После запуска стека откройте **Dashboards** → папка **Task4** → **Задание 5 — Производительность приложения**.
- Панели: среднее время обработки (мс), количество ошибок 4xx/5xx, гистограмма распределения времени (0–100, 100–500, 500–1000, 1000+ мс).
- **Если дашбордов нет:** перезапустите Grafana (`docker compose -f task4/docker-compose.yaml restart grafana`), подождите 10–15 сек, обновите страницу. Дашборд должен появиться в папке **Task4**. Проверка файлов в контейнере: `docker exec task4-grafana ls -la /etc/grafana/provisioning/dashboards/`.

**4. Алерт и уведомления (Telegram или email)**

- **Contact point:** в **Alerting** → **Contact points** должен быть **telegram-task5** (provisioning). Откройте его и замените **YOUR_BOT_TOKEN** и **YOUR_CHAT_ID** на токен бота и ID чата (или настройте Email contact point вручную).
- **Создание алерта в UI:** Alerting → Alert rules → New alert rule → **Set a query and alert condition**:
  - Section **Query**: Data source **Loki**, запрос:  
    `avg_over_time({job="perf"} | regexp "duration_ms=(?P<duration_ms>\\d+)" | unwrap duration_ms [5m])`
  - Section **Condition**: Reduce last, IS ABOVE **1000**, для **5m**.
  - Section **Add details**: имя правила, например «Avg request time > 1000ms».
  - Section **Contact point**: выберите **telegram-task5** (или свой email).
- Сохраните правило. При среднем времени обработки > 1000 мс за последние 5 минут придёт уведомление в Telegram (или по email, если настроили другой контакт).

### Последовательность действий для демонстрации Задания 5

Выполняйте по шагам, чтобы показать, что задача выполнена.

**1. Сбор логов производительности**

1.1. Запустите стек:  
`docker compose -f task4/docker-compose.yaml up -d`  
(из корня репозитория или из каталога `task4`).

1.2. Покажите конфиг Promtail: файл **`task4/promtail/config/promtail-config.yaml`** — job **`perf`**, путь **`/app-logs/performance.log`** (в контейнере; на хосте — **`task4/logs/performance.log`**).

1.3. Покажите формат лога: откройте **`task4/logs/performance.log`** — строки вида  
`ts=2025-01-28T14:00:00Z code=200 duration_ms=150 size_bytes=1024`  
(время запроса, код ответа, время обработки в мс, размер ответа в байтах).

1.4. При необходимости добавьте тестовые строки:  
`cd task4 && bash scripts/gen-performance-log.sh`  
Затем: `docker compose -f task4/docker-compose.yaml up -d --force-recreate promtail`. Подождите 1–2 минуты.

**2. Запросы LogQL**

2.1. В Grafana откройте **Explore** (иконка компаса), выберите источник **Loki**, диапазон **Last 15 minutes** (или **Last 1 hour**).

2.2. **Среднее время обработки за последние 10 минут:** выполните запрос  
`avg_over_time({job="perf"} | regexp "duration_ms=(?P<duration_ms>\\d+)" | unwrap duration_ms [10m])`  
Тип: **Range**. Покажите результат (число в мс).

2.3. **Количество запросов с временем > 500 мс за последние 5 минут:** выполните запрос  
`count_over_time({job="perf"} |~ \`duration_ms=(5[0-9]{2}|[6-9][0-9]{2}|[1-9][0-9]{3,})\b\` [5m])`  
Покажите результат (число запросов).

**3. Визуализация в Grafana**

3.1. В меню выберите **Dashboards** → откройте **«Задание 5 — Производительность приложения»**.

3.2. Покажите три панели:  
- **Среднее время обработки запросов (5 мин)** — график в мс;  
- **Количество ошибок (4xx и 5xx)** — график;  
- **Распределение времени обработки (гистограмма)** — столбцы по бакетам 0–100, 100–500, 500–1000, 1000+ мс.

**4. Уведомления (алерт в Telegram)**

4.1. **Contact point:** **Alerting** → **Contact points** → откройте **telegram-task5** → в поле **Bot Token** вставьте свой `TELEGRAM_BOT_TOKEN`, в поле **Chat ID** — `TELEGRAM_CHAT_ID` → **Save**.  
(Секреты не храните в репозитории; используйте только в UI или в локальном `env.telegram`.)

4.2. **Правило алерта:** **Alerting** → **Alert rules** → **New alert rule**.  
- **Set a query and alert condition:**  
  - Section **Query** → Data source **Loki** → вставьте запрос:  
    `avg_over_time({job="perf"} | regexp "duration_ms=(?P<duration_ms>\\d+)" | unwrap duration_ms [5m])`  
  - Section **Condition** → Reduce: **last**, IS **above** **1000**, **for** 5m.  
- **Add details:** имя правила, например «Avg request time > 1000ms».  
- **Contact point:** выберите **telegram-task5**.  
- **Save rule and exit**.

4.3. **Проверка уведомления:** добавьте в **`task4/logs/performance.log`** несколько строк с большим `duration_ms` (например 1200, 1500), перезапустите Promtail, подождите 5–10 минут. Когда среднее за 5 мин превысит 1000 мс, алерт сработает и в Telegram придёт сообщение.

**Итого для сдачи:** скриншоты или показ: (1) конфиг Promtail job `perf` и формат лога; (2) два запроса LogQL в Explore и их результаты; (3) дашборд с тремя панелями; (4) контакт-поинт Telegram и правило алерта (условие > 1000 мс за 5 мин); при желании — срабатывание алерта и сообщение в Telegram.

## Структура

- `loki/config/loki-config.yaml` — конфигурация Loki (filesystem, порт 3100)
- `promtail/config/promtail-config.yaml` — конфигурация Promtail (syslog, auth, nginx, perf, labeldrop)
- `grafana/provisioning/datasources/` — Loki
- `grafana/provisioning/dashboards/` — дашборд «Задание 5 — Производительность приложения»
- `grafana/provisioning/alerting/contactpoints.yaml` — контакт-поинт Telegram (подставить token и chat_id)
- `logs/performance.log` — тестовые логи производительности; `scripts/gen-performance-log.sh` — генератор строк
- `logql-queries.txt` — примеры LogQL (Задания 2–5)

## Примечания

- На RHEL/CentOS используется `/var/log/messages`; на Debian/Ubuntu — `/var/log/syslog`. В конфиге указаны оба пути.
- Метка `host: local` задаётся статически; для реального имени хоста можно изменить конфиг Promtail или передать переменную при запуске.
