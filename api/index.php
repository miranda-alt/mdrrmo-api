
<?php

header('Content-Type: application/json; charset=utf-8');

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

http_response_code(200);

echo json_encode([
    'success' => true,
    'message' => 'MDRRMO API is running successfully.',
    'service' => 'MDRRMO Emergency Response System',
    'version' => '1.0',
    'endpoints' => [
        'incidents' => '/api/incidents/',
        'create' => '/api/incidents/create.php',
        'list' => '/api/incidents/list.php',
        'view' => '/api/incidents/view.php'
    ]
], JSON_PRETTY_PRINT);


