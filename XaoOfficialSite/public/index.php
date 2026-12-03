<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

$app = new XaoSite\SiteApp();
$app->handle($_SERVER['REQUEST_METHOD'] ?? 'GET', $_SERVER['REQUEST_URI'] ?? '/', $_GET)->emit();
