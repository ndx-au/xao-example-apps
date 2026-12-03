<?php

declare(strict_types=1);

namespace XaoTrailGuide;

use Xao\App\SlugValidator;
use Xao\DomDoc;
use Xao\DomFactory;
use Xao\Exceptions\InvalidSlugException;
use Xao\Http\Response;
use Xao\Xslt\Transformer;

final class TrailApp
{
    private const ROUTES = [
        'tunnel-loop' => ['Tunnel Loop', 'An old railway walk through twin brick tunnels to a sunlit quarry.', ['east-tunnel', 'west-tunnel', 'quarry-bench']],
        'meadow-walk' => ['Meadow Walk', 'A short field-edge circuit through the old meadow gate.', ['meadow']],
    ];

    public function handle(string $method, string $uri): Response
    {
        if ($method !== 'GET') {
            return new Response(405, 'text/plain; charset=utf-8', 'Method not allowed', ['Allow' => 'GET']);
        }
        $path = rawurldecode(explode('?', $uri, 2)[0]);
        if ($path === '/') {
            $path = '/trail/tunnel-loop';
        }
        $xml = str_starts_with($path, '/xml/');
        if (!$xml && !str_starts_with($path, '/trail/')) {
            return new Response(404, 'text/plain', 'Trail not found');
        }
        try {
            $slug = SlugValidator::validate(substr($path, $xml ? 5 : 7));
        } catch (InvalidSlugException $error) {
            return new Response($error->getHttpStatus(), 'text/plain', 'Invalid trail');
        }
        if (!isset(self::ROUTES[$slug])) {
            return new Response(404, 'text/plain', 'Trail not found');
        }

        [$title, $summary, $files] = self::ROUTES[$slug];
        $doc = new DomDoc('guide');
        $doc->ndAppendToRoot('route', $summary, ['id' => $slug, 'title' => $title]);
        $stops = $doc->ndAppendToRoot('stops');
        $directory = dirname(__DIR__) . '/content';
        foreach ($files as $file) {
            $fragment = DomFactory::fromFile($directory . '/' . $file . '.xml', $directory);
            $doc->ndImportNode($fragment->getRoot(), true, $stops);
        }
        $packing = new PackingList();
        $doc->onElement('gear', [$packing, 'collectGear'], 'urn:xao:trail');
        $doc->onXPath('//t:stop[t:gear[@id="lamp"]]', [$packing, 'markDarkStop'], ['t' => 'urn:xao:trail']);
        $doc->processContentCallbacks();
        $packing->appendTo($doc);

        if ($xml) {
            return new Response(200, 'application/xml; charset=utf-8', $doc->toXml());
        }
        $theme = dirname(__DIR__) . '/themes';
        $transformer = Transformer::createDefault($theme);
        return new Response(200, 'text/html; charset=utf-8', $transformer->transform($doc, 'trail.xsl'));
    }
}
