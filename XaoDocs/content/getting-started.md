---
title: "Getting Started"
description: "Set up PHC, autoload Xao with zero Composer packages, transform your first DomDoc with XSLT 3.0, and run phc serve."
section: "Start Here"
order: 2
audience: "Developers new to Xao and PHC"
status: "stable"
tags: [quickstart, phc, autoload, xslt3]
---

# Getting Started

Xao requires **zero Composer runtime dependencies**. Everything runs directly on the **PHC** Rust application server (`phc` default build with built-in `xsl3` and `markdown-xml` extensions) or standard PHP 8.4+.

## Prerequisites

Verify that your `phc` binary includes the default-on `xsl` and `markdown-xml` features:

```bash
phc -m
phc run -r 'var_dump(extension_loaded("xsl"), function_exists("phc_markdown_to_xml"));'
```

Both checks should return `bool(true)`.

## Autoloading Xao

Include `src/autoload.php` once at the top of your entrypoint (and register it in `phc.toml` under `[code] preload`):

```php
<?php

declare(strict_types=1);

require_once __DIR__ . '/src/autoload.php';

use Xao\DomDoc;
use Xao\Xslt\Transformer;

$doc = new DomDoc('catalog');
$doc->ndAppendToRoot('item', 'Xao', ['slug' => 'xao']);

$transformer = Transformer::createDefault(__DIR__ . '/stylesheets');
echo $transformer->transform($doc, 'catalog.xsl');
```

`Transformer::createDefault()` inspects the runtime environment and automatically selects:

1. Explicit override via `$forcedDriver` or `XAO_XSLT_DRIVER` (`'native'`, `'saxon'`, or `'client'`).
2. `PhcNativeXsltDriver` when `extension_loaded('xsl')` is true (default in PHC).
3. `SaxonHttpDriver` when a sidecar URL is supplied.
4. `ClientSideXslDriver` as a zero-infra fallback.

## Running Under `phc serve`

Place a `phc.toml` file (PHC 1.0 schema) at your project root:

```toml
[http]
listen = "127.0.0.1:8080"
document_root = "public"
front_controller = "index.php"

[runtime]
backend = "threads"
workers = 2
queue = 16

[code]
validation = "checked"
preload = ["src/autoload.php"]

[sandbox]
allowed_roots = ["public", "src", "stylesheets", "data"]
allow_network = false
allow_file_databases = true

[php.ini]
display_errors = "0"
```

Validate the configuration and start the server:

```bash
phc check --config phc.toml
phc serve phc.toml
```

Use `validation = "immutable"` in `[code]` for read-only production deployments where preloaded code does not change without a restart. Notice `allow_network = false` works out of the box because `PhcNativeXsltDriver` runs XSLT 3.0 completely in-process with no external sidecar.

## Running Xao's Own Test & Parity Suites

From the `Xao` repository root:

```bash
./scripts/test.sh        # phc check + 14 PHP 8.4 vs PHC parity unit tests
./scripts/smoke-serve.sh # phc check --config + live phc serve smoke checks (checked + immutable preload)
bash scripts/ci.sh       # php -l + unit tests + Markdown relative-link check
```
