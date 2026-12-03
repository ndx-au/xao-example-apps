<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use Xao\Xslt\Transformer;
use XaoMailForms\MailForm;

$root = dirname(__DIR__);
$directory = new PDO('sqlite:' . $root . '/data/topics.sqlite');
$app = new MailForm($directory, Transformer::createDefault($root . '/themes'));
$app->handle($_SERVER['REQUEST_METHOD'] ?? 'GET', $_SERVER['REQUEST_URI'] ?? '/', $_POST)->emit();
