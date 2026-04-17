# Установка

## Автоматическая установка

Из корня проекта Bitrix:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/DeemMoor/loghouse/master/scripts/install.sh) --repo-url https://github.com/DeemMoor/loghouse.git
```

Скрипт:

- скачивает репозиторий во временную директорию;
- копирует `module/loghouse.logger` в `local/modules/loghouse.logger`;
- требует наличие `composer.json` и Composer;
- добавляет в `composer.json` пакеты `monolog/monolog` и `symfony/console`;
- добавляет `Loghouse\\Logger\\` в `autoload.psr-4`;
- выполняет `composer require` и `composer dump-autoload`.

Опции:

- `--ref <branch|tag|commit>` — установить конкретную ветку, тег или commit;
- `--force` — перезаписать уже существующий модуль;
- `--no-composer` — не управлять Composer. Использовать только если зависимости уже установлены вручную.

## Ручная установка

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

4. Установите модуль в админке Bitrix:

```text
Настройки → Системные настройки → Модули → Loghouse Logger → Установить
```

При установке:

- регистрируется модуль `loghouse.logger`;
- создаётся таблица `loghouse_logger_log`;
- применяются настройки по умолчанию из `local/modules/loghouse.logger/default_option.php`.

При удалении можно сохранить данные: если отметить соответствующую опцию в форме удаления, таблица `loghouse_logger_log` не будет удалена.

## Проверка после установки

Путь в админке:

```text
Настройки → Настройки модулей → Loghouse Logger
```

На странице настроек есть кнопка теста, которая запускает тестовую отправку по всем восьми уровням логирования с использованием текущих настроек модуля.
