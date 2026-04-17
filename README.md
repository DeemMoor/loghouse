# LOGHOUSE

<p align="center">
  <img src="docs/assets/logo.png" alt="LOGHOUSE" width="420">
</p>

<p align="center">
  Модуль логирования для 1C-Битрикс с записью в файлы, БД, Telegram.
</p>

<p align="center">
  <a href="https://github.com/DeemMoor/loghouse/blob/master/LICENSE"><img src="https://img.shields.io/github/license/DeemMoor/loghouse" alt="License"></a>
  <a href="https://github.com/DeemMoor/loghouse"><img src="https://img.shields.io/github/repo-size/DeemMoor/loghouse" alt="Repository size"></a>
  <a href="https://github.com/DeemMoor/loghouse/commits/master"><img src="https://img.shields.io/github/last-commit/DeemMoor/loghouse/master" alt="Last commit"></a>
</p>

## Быстрый старт

1. Из корня проекта Bitrix выполните:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/DeemMoor/loghouse/master/scripts/install.sh) --repo-url https://github.com/DeemMoor/loghouse.git
```

2. В админке Bitrix откройте:

```text
Настройки → Системные настройки → Модули → Loghouse Logger → Установить
```

3. Подключите модуль в коде:

```php
\Bitrix\Main\Loader::includeModule('loghouse.logger');
```

## Что умеет модуль

- логирование в файл, базу данных и Telegram;
- каналы логирования с независимой конфигурацией;
- форматы `text`, `html`, `json`;
- настройка порогов логирования для каждого таргета;
- ротация файлов логов;
- ORM-доступ к журналу логов;
- установка в `local/modules/loghouse.logger`;
- автоматическая регистрация `Loghouse\\Logger\\` в `composer.json`.

## Зависимости

Для работы модуля обязательны Composer-пакеты:

- `monolog/monolog`
- `symfony/console`

При автоматической установке скрипт сам:

- добавляет их в `composer.json`;
- прописывает `Loghouse\\Logger\\` в `autoload.psr-4`;
- запускает установку зависимостей и `composer dump-autoload`.

## Установка

Подробная инструкция вынесена в [docs/INSTALL.md](/home/dmitriy/projects/loghouse/docs/INSTALL.md).

### Автоматическая установка

Из корня проекта Bitrix:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/DeemMoor/loghouse/master/scripts/install.sh) --repo-url https://github.com/DeemMoor/loghouse.git
```

Скрипт:

- клонирует репозиторий во временную папку;
- копирует `module/loghouse.logger` в `local/modules/loghouse.logger`;
- требует наличие `composer.json` и Composer в проекте;
- добавляет в `composer.json` пакеты `monolog/monolog` и `symfony/console`;
- добавляет `Loghouse\\Logger\\` в `autoload.psr-4`;
- выполняет установку зависимостей и `composer dump-autoload`.

Опции установщика:

- `--ref <branch|tag|commit>` — установить конкретную ветку, тег или commit;
- `--force` — перезаписать уже установленный модуль;
- `--no-composer` — не управлять Composer. Использовать только если зависимости уже установлены вручную.

### Ручная установка

1. Скопируйте папку `module/loghouse.logger` в:

```text
/local/modules/loghouse.logger
```

2. Добавьте в корневой `composer.json`:

```json
"require": {
    "monolog/monolog": "^3.0",
    "symfony/console": "^7.0"
},
"autoload": {
    "psr-4": {
        "Loghouse\\Logger\\": "local/modules/loghouse.logger/lib"
    }
}
```

3. Выполните:

```bash
composer install
composer dump-autoload
```

4. В админке Bitrix откройте:

```text
Настройки → Системные настройки → Модули → Loghouse Logger → Установить
```

При установке:

- регистрируется модуль `loghouse.logger`;
- создаётся таблица `loghouse_logger_log`;
- применяются настройки по умолчанию из `local/modules/loghouse.logger/default_option.php`.

При удалении можно сохранить данные: в форме удаления достаточно отметить соответствующую опцию, и таблица `loghouse_logger_log` не будет удалена.

## Настройки в админке

Путь:

```text
Настройки → Настройки модулей → Loghouse Logger
```

### Вкладка «Основные настройки»

| Параметр | Назначение |
| --- | --- |
| Формат данных (`formatter`) | `text`, `html`, `json` |
| Канал по умолчанию | Имя канала для `Logger::channel()` без аргумента |
| Минимальный уровень (общий) | Фоллбек-уровень для всех таргетов |
| Писать в файл / БД / Telegram | Какие таргеты активны по умолчанию |

### Вкладка «Файл»

| Параметр | Назначение |
| --- | --- |
| Папка для логов | Базовая папка. Итоговый путь: `<папка>/<канал>/app-YYYY-MM-DD.log` |
| Мин. уровень для файла | `debug`, `info`, `notice`, `warning`, `error`, `critical`, `alert`, `emergency` |
| Ротация файла | `none`, `day`, `week`, `month` |
| Сколько файлов хранить | По умолчанию `30`; `0` — без ограничения |

Разрешение пути `file_dir`:

- `/upload/...`, `/bitrix/...`, `/local/...` — относительно `DOCUMENT_ROOT`;
- всё остальное, включая `/logs`, — относительно корня проекта, то есть вне `DOCUMENT_ROOT`.

### Вкладка «База данных»

| Параметр | Назначение |
| --- | --- |
| Мин. уровень для БД | Записи ниже порога не попадают в `loghouse_logger_log` |

### Вкладка «Telegram»

| Параметр | Назначение |
| --- | --- |
| Bot Token | Токен бота из `@BotFather` |
| Chat ID | Пользователь, группа, супергруппа или канал |
| Мин. уровень для Telegram | По умолчанию рекомендуется высокий порог, например `error` |

## Использование в коде

```php
\Bitrix\Main\Loader::includeModule('loghouse.logger');

use Loghouse\Logger\Logger;

Logger::channel('api')->info('request', ['method' => 'POST', 'url' => $url]);
Logger::channel('api')->error('timeout', ['duration' => 30]);
```

`Logger::channel()` возвращает стандартный `Psr\Log\LoggerInterface` (`Monolog\Logger`), поэтому доступны все методы PSR-3:

```php
$log = Logger::channel('integration');
$log->debug('debug');
$log->info('info');
$log->notice('notice');
$log->warning('warning');
$log->error('error');
$log->critical('critical');
$log->alert('alert');
$log->emergency('emergency');
```

## Конфигурация каналов

Есть три способа настроить канал.

### 1. Только настройки из админки

```php
Logger::channel('api')->info('hello');
```

### 2. Inline-переопределение на один вызов

```php
Logger::channel('integration', [
    'targets'          => ['file', 'telegram'],
    'formatter'        => 'json',
    'min_level'        => 'warning',
    'file_rotation'    => 'day',
    'file_max_files'   => 14,
    'telegram_chat_id' => '-1001234567890',
])->error('1C sync failed', ['doc' => $id]);
```

Запись уйдёт в `/logs/integration/app-2026-04-17.log`.

### 3. Регистрация канала один раз

Например, в `init.php`:

```php
use Loghouse\Logger\Logger;

Logger::configure('api', [
    'targets'       => ['file'],
    'file_rotation' => 'day',
]);

Logger::configure('integration', [
    'targets'            => ['file', 'telegram'],
    'formatter'          => 'json',
    'telegram_chat_id'   => '-1001234567890',
    'telegram_min_level' => 'error',
]);

Logger::channel('api')->info('request');
Logger::channel('integration')->error('fail');
```

Если нужен нестандартный путь, можно передать `file_path`:

```php
Logger::channel('cron', ['file_path' => '/logs/cron/heavy.log'])->info('started');
```

### Ключи конфигурации

| Ключ | Тип | Значение |
| --- | --- | --- |
| `formatter` | `text` / `html` / `json` | Формат записи |
| `min_level` | строка | Общий фоллбек-уровень |
| `targets` | массив | `file`, `db`, `telegram` в любой комбинации |
| `file_dir` | строка | Базовая папка, по умолчанию `/logs` |
| `file_path` | строка | Полный путь, переопределяет `file_dir` + канал |
| `file_min_level` | строка | Мин. уровень для файла |
| `file_rotation` | `none` / `day` / `week` / `month` | Режим ротации |
| `file_max_files` | int | Сколько файлов хранить, `0` — все |
| `db_min_level` | строка | Мин. уровень для БД |
| `telegram_token` | строка | Bot token |
| `telegram_chat_id` | строка | Chat ID |
| `telegram_min_level` | строка | Мин. уровень для Telegram |

Уровни, по возрастанию важности:

```text
debug, info, notice, warning, error, critical, alert, emergency
```

## Ротация файлов

Используется `Monolog\Handler\RotatingFileHandler`.

Итоговый путь:

```text
<file_dir>/<channel>/<filename>
```

| Режим | Пример для канала `api` |
| --- | --- |
| `none` | `/logs/api/app.log` |
| `day` | `/logs/api/app-2026-04-17.log` |
| `week` | `/logs/api/app-2026-W16.log` |
| `month` | `/logs/api/app-2026-04.log` |

Если `file_max_files > 0`, Monolog удаляет старые файлы сверх лимита при записи.

Символы в имени канала, не входящие в `[A-Za-z0-9._-]`, заменяются на `_`.

## Форматы сообщений

| Формат | Класс Monolog | Когда использовать |
| --- | --- | --- |
| `text` | `LineFormatter` | Человекочитаемые файлы |
| `html` | `HtmlFormatter` | HTML-вывод и письма |
| `json` | `JsonFormatter` | Машинная обработка, ELK, Loki, Grafana |

## Таблица логов в БД

Таблица `loghouse_logger_log` создаётся при установке модуля.

| Поле | Тип | Описание |
| --- | --- | --- |
| `ID` | `INT UNSIGNED AI PK` | Идентификатор |
| `CHANNEL` | `VARCHAR(64)` | Канал |
| `LEVEL` | `SMALLINT` | Числовой уровень Monolog |
| `LEVEL_NAME` | `VARCHAR(16)` | `DEBUG`, `INFO` и так далее |
| `MESSAGE` | `TEXT` | Сообщение |
| `CONTEXT` | `MEDIUMTEXT` | JSON контекста |
| `EXTRA` | `MEDIUMTEXT` | JSON поля `extra` |
| `CREATED_AT` | `DATETIME` | Время записи |

Доступ через ORM:

```php
use Loghouse\Logger\Orm\LogTable;

$rows = LogTable::getList([
    'filter' => ['=CHANNEL' => 'api', '>=LEVEL' => 400],
    'order'  => ['ID' => 'DESC'],
    'limit'  => 100,
])->fetchAll();
```

## Консольная команда для тестирования

В проекте есть Symfony Console entrypoint `bin/console`.

Команда `logger:test` отправляет тестовые сообщения по всем восьми уровням в канал, указанный в настройке «Канал по умолчанию». Остальные параметры, включая формат, таргеты, пороги, Telegram и пути к файлам, также берутся из админки.

Пример:

```bash
php bin/console logger:test
```

## Тест из админки

На странице настроек модуля есть кнопка теста.

Путь:

```text
Настройки → Настройки модулей → Loghouse Logger
```

Кнопка запускает тестовую отправку по всем восьми уровням логирования с использованием текущих настроек модуля:

- используется канал по умолчанию;
- применяются выбранные таргеты: файл, БД, Telegram;
- учитываются пороги уровней, формат сообщений, пути к файлам и Telegram-настройки.

Это быстрый способ проверить модуль без запуска консольной команды вручную.

## Архитектура

```text
local/modules/loghouse.logger/
├── default_option.php
├── include.php
├── options.php
├── admin/
│   └── log_list.php
├── install/
│   ├── admin/
│   ├── index.php
│   └── version.php
├── lang/ru/
│   ├── admin/
│   ├── install/index.php
│   └── options.php
└── lib/
    ├── Cli/
    ├── Formatter/
    ├── Logger.php
    ├── Options.php
    ├── Handler/
    │   └── DatabaseHandler.php
    └── Orm/
        └── LogTable.php
```

- namespace: `Loghouse\\Logger\\` → `local/modules/loghouse.logger/lib`;
- кеширование: `Logger` кеширует собранные инстансы `Monolog\Logger` по ключу `channel + md5(overrides)`;
- `Logger::reset()` очищает внутренний кеш и полезен в тестах.

## Структура репозитория

- `module/` — поставка готового модуля;
- `docs/` — документация и ассеты;
- `scripts/install.sh` — скрипт автоматической установки в Bitrix-проект;
- `.github/` — шаблоны GitHub;
- `CHANGELOG.md` — история изменений.
