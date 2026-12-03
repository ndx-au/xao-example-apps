<?php

declare(strict_types=1);

namespace XaoMailForms;

use PDO;
use Xao\DomDoc;
use Xao\Http\Response;
use Xao\Xslt\Transformer;

final class MailForm
{
    public function __construct(private PDO $directory, private Transformer $view)
    {
    }

    public function handle(string $method, string $uri, array $fields): Response
    {
        $path = rawurldecode(explode('?', $uri, 2)[0]);
        if (in_array('..', explode('/', $path), true) || str_contains($path, '\\')) {
            return new Response(403, 'text/plain', 'Forbidden path.');
        }
        if ($path !== '/') {
            return new Response(404, 'text/plain', 'Page not found.');
        }
        if ($method !== 'GET' && $method !== 'POST') {
            return new Response(405, 'text/plain', 'Use GET or POST.', ['Allow' => 'GET, POST']);
        }

        $doc = new DomDoc('enquiry');
        $topics = $doc->ndAppendToRoot('topics');
        $selected = null;
        foreach ($this->directory->query('SELECT slug, label, mailbox FROM topics ORDER BY label')->fetchAll(PDO::FETCH_ASSOC) as $topic) {
            $isSelected = ($fields['topic'] ?? '') === $topic['slug'];
            $doc->ndAppendToNode($topics, 'topic', $topic['label'], [
                'slug' => $topic['slug'], 'selected' => $isSelected,
            ]);
            if ($isSelected) {
                $selected = $topic;
            }
        }

        $status = 200;
        if ($method === 'POST') {
            $body = $fields['message'] ?? '';
            $validBody = is_string($body) && trim($body) !== '' && strlen($body) <= 8000
                && preg_match('/^[\x{9}\x{a}\x{d}\x{20}-\x{d7ff}\x{e000}-\x{fffd}\x{10000}-\x{10ffff}]*$/uD', $body) === 1;
            if ($selected === null || !$validBody) {
                $doc->ndAppendToRoot('error', 'Choose a listed topic and enter a message of up to 8,000 UTF-8 bytes.');
                if ($validBody) {
                    $doc->ndAppendToRoot('message', $body);
                }
                $status = 422;
            } else {
                $body = str_replace(["\r\n", "\r"], "\n", $body);
                $body = str_replace("\n", "\r\n", $body);
                $href = 'mailto:' . $selected['mailbox'] . '?subject=' . rawurlencode($selected['label'])
                    . '&body=' . rawurlencode($body);
                $doc->ndAppendToRoot('draft', $selected['label'], ['mailbox' => $selected['mailbox'], 'href' => $href]);
            }
        }
        return new Response($status, 'text/html; charset=utf-8', $this->view->transform($doc, 'form.xsl'), ['Cache-Control' => 'no-store']);
    }
}
