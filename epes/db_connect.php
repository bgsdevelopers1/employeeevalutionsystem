<?php

require_once __DIR__ . '/d1_client.php';

loadDotEnv([
    __DIR__ . '/.env',
    dirname(__DIR__) . '/.env',
]);

$accountId = getenv('CF_ACCOUNT_ID') ?: ($_ENV['CF_ACCOUNT_ID'] ?? '');
$databaseId = getenv('CF_D1_DATABASE_ID') ?: ($_ENV['CF_D1_DATABASE_ID'] ?? '');
$apiToken = getenv('CF_API_TOKEN') ?: ($_ENV['CF_API_TOKEN'] ?? '');

$conn = new D1Connection($accountId, $databaseId, $apiToken);
if ($conn->connect_error) {
    die('Could not connect to Cloudflare D1: ' . $conn->connect_error);
}
