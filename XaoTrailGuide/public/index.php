<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use XaoTrailGuide\TrailApp;

$app = new TrailApp();
$response = $app->handle($_SERVER['REQUEST_METHOD'] ?? 'GET', $_SERVER['REQUEST_URI'] ?? '/');
$response->emit();
