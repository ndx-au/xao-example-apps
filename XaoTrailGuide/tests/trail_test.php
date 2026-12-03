<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use Xao\DomFactory;
use XaoTrailGuide\TrailApp;

function expect(bool $value, string $message): void
{
    if (!$value) {
        throw new RuntimeException($message);
    }
}

$app = new TrailApp();
$xml = $app->handle('GET', '/xml/tunnel-loop');
expect($xml->getStatus() === 200, 'Expected tunnel XML');
$doc = DomFactory::fromXml($xml->getBody());
$ns = ['t' => 'urn:xao:trail', 'a' => 'urn:xao:archive'];
foreach ([
    '/guide/packing-list/item' => 2,
    '//item[@id="pack-lamp"]/use[@stop="east-tunnel"]' => 1,
    '//item[@id="pack-lamp"]/use[@stop="west-tunnel"]' => 1,
    '//item[@id="pack-water"]/use[@stop="quarry-bench"]' => 1,
    '//t:stop[@light-required="yes"]' => 2,
    '//t:gear[@checklist-ref]' => 3,
    '//a:gear' => 1,
    '//a:gear[@checklist-ref]' => 0,
] as $path => $expected) {
    expect(count($doc->arrGetByXpath($path, null, $ns)) === $expected, $path);
}
$empty = DomFactory::fromXml($app->handle('GET', '/xml/meadow-walk')->getBody());
expect(count($empty->arrGetByXpath('//item')) === 0, 'Empty checklist');
expect(count($empty->arrGetByXpath('//*[@light-required]')) === 0, 'Empty overview flags');
foreach (['/xml/..%2Fbad' => 403, '/trail/Bad!' => 400, '/trail/missing' => 404] as $path => $expected) {
    expect($app->handle('GET', $path)->getStatus() === $expected, $path);
}
echo "Trail callbacks and routing passed\n";
