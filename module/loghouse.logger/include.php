<?php

use Bitrix\Main\Loader;

$vendorAutoload = $_SERVER['DOCUMENT_ROOT'] . '/../vendor/autoload.php';
if (file_exists($vendorAutoload)) {
    require_once $vendorAutoload;
}

Loader::registerAutoLoadClasses('loghouse.logger', [
    'Loghouse\\Logger\\Logger'                 => 'lib/Logger.php',
    'Loghouse\\Logger\\Options'                => 'lib/Options.php',
    'Loghouse\\Logger\\Handler\\DatabaseHandler' => 'lib/Handler/DatabaseHandler.php',
    'Loghouse\\Logger\\Orm\\LogTable'           => 'lib/Orm/LogTable.php',
]);