<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use Xao\Xslt\Transformer;
use XaoMailForms\MailForm;

function check(bool $condition, string $message): void
{
    if (!$condition) {
        throw new RuntimeException($message);
    }
}

$root = dirname(__DIR__);
$app = new MailForm(new PDO('sqlite:' . $root . '/data/topics.sqlite'), Transformer::createDefault($root . '/themes'));
$form = $app->handle('GET', '/', []);
check($form->getStatus() === 200 && str_contains($form->getBody(), '<textarea') && str_contains($form->getBody(), 'value="documentation"'), 'Missing form controls');
$reply = $app->handle('POST', '/', ['topic' => 'project', 'message' => "Hi & welcome\n☀"]);
check($reply->getStatus() === 200 && str_contains($reply->getBody(), 'mailto:project@example.org?subject=Project%20enquiries&amp;body=Hi%20%26%20welcome%0D%0A%E2%98%80'), 'Incorrect draft: ' . $reply->getBody());
$invalid = $app->handle('POST', '/', ['topic' => 'missing', 'message' => '<script>no</script>']);
check($invalid->getStatus() === 422 && !str_contains($invalid->getBody(), 'mailto:') && !str_contains($invalid->getBody(), '<script>'), 'Invalid topic or unsafe text');
check($app->handle('GET', '/..%2fprivate', [])->getStatus() === 403, 'Traversal accepted');
check($app->handle('GET', '/data/topics.sqlite', [])->getStatus() === 404, 'Private directory exposed');
check($app->handle('POST', '/', ['topic'=>'project', 'message'=>[]])->getStatus() === 422, 'Array input');
echo "Mail form tests passed.\n";
