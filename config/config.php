<?php

declare(strict_types=1);

define('APP_NAME', 'NANS ERP');
define('APP_TAGLINE', 'Retail & E-Commerce Solutions');

define('DB_HOST', getenv('DB_HOST') ?: '127.0.0.1');
define('DB_PORT', getenv('DB_PORT') ?: '3306');
define('DB_NAME', getenv('DB_NAME') ?: 'nans_erp');
define('DB_USER', getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('DB_PASS') ?: '');
define('DB_CHARSET', 'utf8mb4');

define('BASE_URL', rtrim(getenv('APP_BASE_URL') ?: '', '/'));

define('ORDER_STATUSES', [
    'Pending' => 'Beklemede',
    'Processing' => 'Hazırlanıyor',
    'Shipped' => 'Kargoda',
    'Delivered' => 'Teslim Edildi',
    'Cancelled' => 'İptal',
]);
