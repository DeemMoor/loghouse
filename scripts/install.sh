#!/usr/bin/env bash

set -euo pipefail

MODULE_ID="loghouse.logger"
PSR4_NAMESPACE='Loghouse\\Logger\\'
PSR4_PATH='local/modules/loghouse.logger/lib'
MONOLOG_VERSION='^3.0'
SYMFONY_CONSOLE_VERSION='^7.0'

usage() {
    cat <<'EOF'
Usage:
  ./scripts/install.sh --repo-url <git_repo_url>

Run this command from the root of a Bitrix project.

Options:
  --repo-url URL   Git repository URL of the module distribution repository.
  --ref REF        Optional branch, tag, or commit to checkout. Default: master
  --force          Replace an existing local/modules/loghouse.logger directory.
  --no-composer    Skip Composer management. Use only if dependencies are already installed manually.
  -h, --help       Show this help.
EOF
}

find_composer_cmd() {
    if command -v composer >/dev/null 2>&1; then
        return 0
    fi

    if [[ -f "composer.phar" ]] && command -v php >/dev/null 2>&1; then
        return 0
    fi

    return 1
}

run_composer() {
    if command -v composer >/dev/null 2>&1; then
        composer "$@"
        return
    fi

    if [[ -f "composer.phar" ]] && command -v php >/dev/null 2>&1; then
        php composer.phar "$@"
        return
    fi

    echo "Composer binary not found." >&2
    exit 1
}

update_composer_json() {
    php \
        -d detect_unicode=0 \
        -r '
$file = "composer.json";
$json = json_decode(file_get_contents($file), true);

if (!is_array($json)) {
    fwrite(STDERR, "composer.json is not valid JSON.\n");
    exit(1);
}

if (!isset($json["autoload"]) || !is_array($json["autoload"])) {
    $json["autoload"] = [];
}

if (!isset($json["autoload"]["psr-4"]) || !is_array($json["autoload"]["psr-4"])) {
    $json["autoload"]["psr-4"] = [];
}

$json["require"] = isset($json["require"]) && is_array($json["require"]) ? $json["require"] : [];
$json["require"]["monolog/monolog"] = "'"$MONOLOG_VERSION"'";
$json["require"]["symfony/console"] = "'"$SYMFONY_CONSOLE_VERSION"'";
$json["autoload"]["psr-4"]["'"$PSR4_NAMESPACE"'"] = "'"$PSR4_PATH"'";

$encoded = json_encode(
    $json,
    JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE
);

if ($encoded === false) {
    fwrite(STDERR, "Failed to encode composer.json.\n");
    exit(1);
}

file_put_contents($file, $encoded . PHP_EOL);
' 
    echo "Updated composer.json require and autoload.psr-4."
}

REPO_URL=""
REF="master"
FORCE=0
SKIP_COMPOSER=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --repo-url)
            REPO_URL="${2:-}"
            shift 2
            ;;
        --ref)
            REF="${2:-}"
            shift 2
            ;;
        --force)
            FORCE=1
            shift
            ;;
        --no-composer)
            SKIP_COMPOSER=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown argument: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [[ -z "$REPO_URL" ]]; then
    echo "--repo-url is required." >&2
    usage >&2
    exit 1
fi

if [[ ! -f "bitrix/.settings.php" && ! -f "bitrix/modules/main/include/prolog_before.php" ]]; then
    echo "Run this script from the root of a Bitrix project." >&2
    exit 1
fi

if ! command -v git >/dev/null 2>&1; then
    echo "git is required to install the module from the repository." >&2
    exit 1
fi

if [[ "$SKIP_COMPOSER" -eq 0 ]]; then
    if [[ ! -f "composer.json" ]]; then
        echo "composer.json not found in the project root." >&2
        echo "This module requires monolog/monolog and symfony/console." >&2
        echo "Create composer.json or install dependencies manually, then rerun the installer." >&2
        exit 1
    fi

    if ! command -v php >/dev/null 2>&1; then
        echo "php is not available. Cannot update composer.json automatically." >&2
        exit 1
    fi

    if ! find_composer_cmd; then
        echo "Composer binary not found." >&2
        echo "This module requires monolog/monolog and symfony/console." >&2
        echo "Install Composer or use --no-composer only if dependencies are already installed manually." >&2
        exit 1
    fi
fi

TMP_DIR="$(mktemp -d)"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "Cloning module repository..."
git clone --depth 1 --branch "$REF" "$REPO_URL" "$TMP_DIR/repo"

SRC_DIR="$TMP_DIR/repo/module/$MODULE_ID"
DST_DIR="local/modules/$MODULE_ID"

if [[ ! -d "$SRC_DIR" ]]; then
    echo "Module directory not found in repository: module/$MODULE_ID" >&2
    exit 1
fi

mkdir -p "local/modules"

if [[ -e "$DST_DIR" ]]; then
    if [[ "$FORCE" -ne 1 ]]; then
        echo "Destination already exists: $DST_DIR" >&2
        echo "Use --force to replace the existing module." >&2
        exit 1
    fi

    rm -rf "$DST_DIR"
fi

echo "Installing module to $DST_DIR..."
cp -R "$SRC_DIR" "$DST_DIR"

if [[ "$SKIP_COMPOSER" -eq 0 ]]; then
    echo "Installing required Composer packages..."
    run_composer require --no-interaction "monolog/monolog:${MONOLOG_VERSION}" "symfony/console:${SYMFONY_CONSOLE_VERSION}"

    update_composer_json

    echo "Running composer dump-autoload..."
    run_composer dump-autoload --no-interaction
fi

echo "Done. Module $MODULE_ID installed."
