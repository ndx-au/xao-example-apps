<?php

declare(strict_types=1);

namespace XaoDocs;

use Xao\DomDoc;
use Xao\Exceptions\XaoException;

/**
 * Converts Markdown content to CommonMark XML 1.0 DomDoc via PHC's native
 * markdown-xml extension (comrak), with safe unsafe_html = false defaults.
 */
final class MarkdownBridge
{
    public static function isAvailable(): bool
    {
        return function_exists('phc_markdown_to_dom');
    }

    /**
     * Convert raw Markdown body text (frontmatter already stripped) into a
     * CommonMark XML 1.0 DomDoc (`http://commonmark.org/xml/1.0`).
     */
    public static function toDomDoc(string $markdownBody): DomDoc
    {
        if (!self::isAvailable()) {
            throw new XaoException(
                'PHC markdown-xml extension (phc_markdown_to_dom) is not available.',
                'MARKDOWN_EXTENSION_UNAVAILABLE'
            );
        }

        $dom = phc_markdown_to_dom($markdownBody, [
            'gfm' => true,
            'unsafe_html' => false,
        ]);

        return new DomDoc($dom);
    }
}
