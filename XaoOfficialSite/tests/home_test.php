<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use XaoSite\SiteApp;

$app = new SiteApp();
$home = $app->handle('GET', '/');
if ($home->getStatus() !== 200 || !str_contains($home->getBody(), 'XML Application Objects')
    || !str_contains($home->getBody(), 'https://github.com/ndx-au/Xao')
    || !str_contains($home->getBody(), '/doc/getting-started')) {
    throw new RuntimeException('Homepage lacks the project introduction or destinations.');
}
foreach (['/missing' => 404, '/%2e%2e/private' => 403] as $path => $status) {
    if ($app->handle('GET', $path)->getStatus() !== $status) {
        throw new RuntimeException('Unexpected route status for ' . $path);
    }
}
if ($app->handle('POST', '/')->getStatus() !== 405) {
    throw new RuntimeException('Home must reject writes.');
}
echo "home_test: ok\n";
