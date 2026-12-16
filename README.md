# Trino: отчёт по выполнению плана заказов

Учебный проект по федеративной аналитике. История заказов хранится в **PostgreSQL**, а месячные планы — в **MySQL**. **Trino** объединяет данные одним SQL-запросом и рассчитывает процент выполнения плана. Предварительно переносить данные в отдельное хранилище не нужно.

Проект показывает, как обращаться к двум источникам из одного запроса.

## Быстрый старт

Требуется Docker с Compose v2. В Docker Desktop используйте режим Linux-контейнеров. Все команды выполняются из папки с [compose.yaml](compose.yaml).

```sh
docker compose up -d --wait --wait-timeout 180
docker compose ps
docker compose exec -T trino trino --output-format ALIGNED --file /sql/plan_vs_actual.sql
```

При первом запуске Docker скачает образы, а PostgreSQL и MySQL загрузят исходные данные из `data/`. Отдельно устанавливать Trino CLI не нужно: он уже есть в контейнере. Учётные данные в конфигурации предназначены для локального учебного стенда; порты сервисов не проброшены на хост.

Чтобы посмотреть каталоги и выполнить запросы вручную, запустите `docker compose exec trino trino` и введите в консоли Trino:

```sql
SHOW CATALOGS;
SELECT order_id, order_status FROM pg.public.orders LIMIT 3;
SELECT * FROM mysql.planning.monthly_order_plan ORDER BY month_start;
```

Для выхода введите `quit`.

## Данные и структура проекта

- [`data/orders.csv`](data/orders.csv) — 99 441 заказ из набора [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) ([CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)). Файл подготовлен для импорта в PostgreSQL: несмотря на расширение `.csv`, поля разделены табуляцией.
- [`data/monthly_order_plan.sql`](data/monthly_order_plan.sql) — три вымышленных месячных плана для MySQL.
- [`catalog/`](catalog/) — настройки подключений Trino: `pg` для PostgreSQL и `mysql` для MySQL.
- [`init/`](init/) — создание таблиц и загрузка заказов при первом запуске.
- [`sql/plan_vs_actual.sql`](sql/plan_vs_actual.sql) — запрос отчёта.

## Результат на исходных данных

```text
month_start   planned_orders   actual_orders   fulfillment_pct   status
2018-06-01              6000            6099            101.65   met
2018-07-01              6500            6159             94.75   not_met
2018-09-01              1000               0              0.00   not_met
```

Факт — число заказов со статусом `delivered` по **месяцу оформления**, а не доставки. Процент равен `100 × факт / план`, с округлением до двух знаков. Статус `met` означает, что факт не меньше плана. `LEFT JOIN` сохраняет сентябрь в отчёте: на этот месяц план есть, но ни один заказ со статусом `delivered` не был оформлен в сентябре.

## Остановка

```sh
docker compose down
```

Данные сохранятся в именованных Docker-томах и будут доступны при следующем запуске.
