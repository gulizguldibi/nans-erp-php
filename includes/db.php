<?php

declare(strict_types=1);

require_once __DIR__ . '/../config/config.php';

function db(): PDO
{
    static $pdo = null;

    if ($pdo instanceof PDO) {
        return $pdo;
    }

    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=%s',
        DB_HOST,
        DB_PORT,
        DB_NAME,
        DB_CHARSET
    );

    $pdo = new PDO($dsn, DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);

    return $pdo;
}

function procedureSql(string $name, array $params): string
{
    $placeholders = implode(', ', array_fill(0, count($params), '?'));
    return sprintf('CALL %s(%s)', $name, $placeholders);
}

function dbFetchAll(string $procedure, array $params = []): array
{
    $stmt = db()->prepare(procedureSql($procedure, $params));
    $stmt->execute(array_values($params));
    $rows = $stmt->fetchAll();
    $stmt->closeCursor();

    return $rows;
}

function dbFetchOne(string $procedure, array $params = []): ?array
{
    $stmt = db()->prepare(procedureSql($procedure, $params));
    $stmt->execute(array_values($params));
    $row = $stmt->fetch();
    $stmt->closeCursor();

    return $row ?: null;
}

function dbExecute(string $procedure, array $params = []): void
{
    $stmt = db()->prepare(procedureSql($procedure, $params));
    $stmt->execute(array_values($params));
    $stmt->closeCursor();
}
