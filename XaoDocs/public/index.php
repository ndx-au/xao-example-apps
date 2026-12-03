<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use Xao\Xslt\Transformer;
use XaoDocs\ContentRepository;
use XaoDocs\DocsApp;
use XaoDocs\PageCache;
use XaoDocs\ThemeRegistry;

$baseDir = dirname(__DIR__);
$contentDir = $baseDir . '/content';
$themesDir = $baseDir . '/themes';

$repository = new ContentRepository($contentDir);
$themes = new ThemeRegistry($themesDir);
$transformer = Transformer::createDefault($themesDir);
$ttl = getenv('XAODOCS_CACHE_TTL');
$cacheDirectory = getenv('XAODOCS_CACHE_DIR') ?: $baseDir . '/var/cache';
$cache = new PageCache($cacheDirectory, $ttl === false ? 60 : (int) $ttl);
$app = new DocsApp($repository, $themes, $transformer, $cache);

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$uri = $_SERVER['REQUEST_URI'] ?? (PHP_SAPI === 'cli' ? '/health' : '/');

$response = $app->handle($method, $uri, $_GET);
$response->emit();
