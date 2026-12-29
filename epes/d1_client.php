<?php

if (!defined('MYSQLI_ASSOC')) define('MYSQLI_ASSOC', 1);
if (!defined('MYSQLI_NUM')) define('MYSQLI_NUM', 2);
if (!defined('MYSQLI_BOTH')) define('MYSQLI_BOTH', 3);

class D1Result {
    private $rows = [];
    private $index = 0;
    public $num_rows = 0;

    public function __construct(array $rows) {
        $this->rows = array_values($rows);
        $this->num_rows = count($this->rows);
    }

    public function fetch_assoc() {
        if ($this->index >= $this->num_rows) {
            return null;
        }
        return $this->rows[$this->index++];
    }

    public function fetch_row() {
        $row = $this->fetch_assoc();
        if ($row === null) {
            return null;
        }
        return array_values($row);
    }

    public function fetch_array($mode = MYSQLI_BOTH) {
        $row = $this->fetch_assoc();
        if ($row === null) {
            return null;
        }
        if ($mode === MYSQLI_ASSOC) {
            return $row;
        }
        $num = array_values($row);
        if ($mode === MYSQLI_NUM) {
            return $num;
        }
        return array_merge($num, $row);
    }

    public function data_seek($offset) {
        $offset = (int)$offset;
        if ($offset >= 0 && $offset < $this->num_rows) {
            $this->index = $offset;
            return true;
        }
        return false;
    }

    public function free() {
        $this->rows = [];
        $this->num_rows = 0;
        $this->index = 0;
    }

    public function close() {
        $this->free();
    }
}

class D1Connection {
    private $accountId;
    private $databaseId;
    private $apiToken;
    public $insert_id = 0;
    public $affected_rows = 0;
    public $error = '';
    public $connect_error = null;

    public function __construct($accountId, $databaseId, $apiToken) {
        $this->accountId = trim((string)$accountId);
        $this->databaseId = trim((string)$databaseId);
        $this->apiToken = trim((string)$apiToken);

        if ($this->accountId === '' || $this->databaseId === '' || $this->apiToken === '') {
            $this->connect_error = 'Cloudflare D1 credentials are not configured (CF_ACCOUNT_ID, CF_D1_DATABASE_ID, CF_API_TOKEN).';
        }
    }

    public function real_escape_string($str) {
        return str_replace("'", "''", (string)$str);
    }

    public function escape_string($str) {
        return $this->real_escape_string($str);
    }

    public function set_charset($charset) {
        return true;
    }

    public function close() {
        return true;
    }

    public function query($sql) {
        $this->error = '';
        $translated = $this->translateSql($sql);

        $url = "https://api.cloudflare.com/client/v4/accounts/{$this->accountId}/d1/database/{$this->databaseId}/query";
        $payload = json_encode(['sql' => $translated]);

        $ch = curl_init($url);
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_HTTPHEADER => [
                "Authorization: Bearer {$this->apiToken}",
                "Content-Type: application/json",
            ],
            CURLOPT_TIMEOUT => 30,
        ]);

        $response = curl_exec($ch);
        $curlErr = curl_error($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($response === false) {
            $this->error = "D1 cURL error: " . $curlErr;
            return false;
        }

        $data = json_decode($response, true);
        if (!is_array($data) || empty($data['success'])) {
            $errMsg = 'Unknown D1 error';
            if (!empty($data['errors'][0]['message'])) {
                $errMsg = $data['errors'][0]['message'];
            } elseif ($httpCode >= 400) {
                $errMsg = "HTTP {$httpCode}: {$response}";
            }
            $this->error = $errMsg;
            return false;
        }

        $first = $data['result'][0] ?? [];
        $meta = $first['meta'] ?? [];
        $this->insert_id = (int)($meta['last_row_id'] ?? 0);
        $this->affected_rows = (int)($meta['changes'] ?? 0);

        $trimmed = ltrim($translated);
        if (preg_match('/^(SELECT|PRAGMA|WITH|EXPLAIN)\b/i', $trimmed)) {
            return new D1Result($first['results'] ?? []);
        }

        return true;
    }

    private function translateSql($sql) {
        // Convert MySQL backslash-escaped quotes \' inside literals to SQLite ''
        $sql = str_replace("\\'", "''", $sql);

        // Convert unix_timestamp(...) to unixepoch(...)
        $sql = preg_replace('/\bunix_timestamp\s*\(/i', 'unixepoch(', $sql);

        // Convert INSERT INTO table SET col1=val1, col2=val2 -> INSERT INTO table (col1, col2) VALUES (val1, val2)
        if (preg_match('/^\s*INSERT\s+INTO\s+`?([a-zA-Z0-9_]+)`?\s+SET\s+(.+)$/is', $sql, $m)) {
            $table = $m[1];
            $setClause = trim($m[2]);
            $pairs = $this->splitAssignments($setClause);
            $cols = [];
            $vals = [];
            foreach ($pairs as $pair) {
                $eqPos = strpos($pair, '=');
                if ($eqPos === false) continue;
                $col = trim(substr($pair, 0, $eqPos), " \t\n\r\0\x0B`");
                $val = trim(substr($pair, $eqPos + 1));
                if ($col !== '') {
                    $cols[] = "`{$col}`";
                    $vals[] = $val;
                }
            }
            if (!empty($cols)) {
                $sql = "INSERT INTO `{$table}` (" . implode(', ', $cols) . ") VALUES (" . implode(', ', $vals) . ")";
            }
        } elseif (preg_match('/^\s*UPDATE\s+`?([a-zA-Z0-9_]+)`?\s+SET\s*,\s*(.+)$/is', $sql, $m)) {
            // Strip accidental leading comma after UPDATE ... SET
            $sql = "UPDATE `{$m[1]}` SET {$m[2]}";
        }

        return $sql;
    }

    private function splitAssignments($str) {
        $parts = [];
        $current = '';
        $inQuote = false;
        $quoteChar = '';
        $len = strlen($str);

        for ($i = 0; $i < $len; $i++) {
            $ch = $str[$i];
            if ($inQuote) {
                $current .= $ch;
                if ($ch === $quoteChar) {
                    // Check for doubled quote ''
                    if ($i + 1 < $len && $str[$i + 1] === $quoteChar) {
                        $current .= $str[++$i];
                    } else {
                        $inQuote = false;
                    }
                }
            } else {
                if ($ch === "'" || $ch === '"') {
                    $inQuote = true;
                    $quoteChar = $ch;
                    $current .= $ch;
                } elseif ($ch === ',') {
                    $trimmed = trim($current);
                    if ($trimmed !== '') {
                        $parts[] = $trimmed;
                    }
                    $current = '';
                } else {
                    $current .= $ch;
                }
            }
        }

        $trimmed = trim($current);
        if ($trimmed !== '') {
            $parts[] = $trimmed;
        }
        return $parts;
    }
}

function loadDotEnv($paths) {
    foreach ($paths as $path) {
        if (!is_file($path)) continue;
        $lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        foreach ($lines as $line) {
            $line = trim($line);
            if ($line === '' || $line[0] === '#') continue;
            $pos = strpos($line, '=');
            if ($pos === false) continue;
            $key = trim(substr($line, 0, $pos));
            $val = trim(substr($line, $pos + 1));
            $val = trim($val, "\"'");
            if (getenv($key) === false) {
                putenv("{$key}={$val}");
                $_ENV[$key] = $val;
            }
        }
    }
}
