<?php

declare(strict_types=1);

namespace XaoSite;

use Xao\DomDoc;

/**
 * Conglomerates frontmatter metadata (<page-meta>) and the raw CommonMark XML
 * tree (<page><cm:document>) into Xao\DomDoc so XSLT 3.0 owns all section
 * matching and presentation.
 */
final class HomeDocument
{
    /**
     * @return array{meta: array<string, string>, body: string}
     */
    public static function splitFrontMatter(string $rawMarkdown): array
    {
        $normalized = str_replace(["\r\n", "\r"], "\n", $rawMarkdown);
        if (!str_starts_with($normalized, "---\n")) {
            return ['meta' => [], 'body' => $normalized];
        }

        $endMarker = strpos($normalized, "\n---\n", 4);
        $endOffset = 5;
        if ($endMarker === false) {
            if (str_ends_with($normalized, "\n---")) {
                $endMarker = strlen($normalized) - 4;
                $endOffset = 4;
            } else {
                return ['meta' => [], 'body' => $normalized];
            }
        }

        $yamlBlock = substr($normalized, 4, $endMarker - 4);
        $body = ltrim(substr($normalized, $endMarker + $endOffset), "\n");

        return [
            'meta' => self::parseYamlSubset($yamlBlock),
            'body' => $body,
        ];
    }

    /**
     * Populate $doc with <page-meta> and raw <page><cm:document> from $rawMarkdown.
     *
     * @return array<string, string>
     */
    public static function populate(DomDoc $doc, string $rawMarkdown): array
    {
        $split = self::splitFrontMatter($rawMarkdown);
        $metaNode = $doc->ndAppendToRoot('page-meta');
        foreach ($split['meta'] as $key => $value) {
            if (preg_match('/^[a-zA-Z_][a-zA-Z0-9_-]*$/', $key) === 1) {
                $doc->ndAppendToNode($metaNode, $key, $value);
            }
        }

        $parsed = new DomDoc(phc_markdown_to_dom($split['body'], ['unsafe_html' => false]));
        $cleanParsed = new \DOMDocument();
        $cleanParsed->loadXML($parsed->toXml());
        $pageNode = $doc->ndAppendToRoot('page');
        $doc->ndImportNode((new DomDoc($cleanParsed))->getRoot(), true, $pageNode);

        return $split['meta'];
    }

    /**
     * @return array<string, string>
     */
    private static function parseYamlSubset(string $block): array
    {
        $meta = [];
        foreach (explode("\n", $block) as $line) {
            $trimmed = trim($line);
            if ($trimmed === '' || str_starts_with($trimmed, '#')) {
                continue;
            }
            $colonPos = strpos($line, ':');
            if ($colonPos === false) {
                continue;
            }
            $key = trim(substr($line, 0, $colonPos));
            $rawValue = trim(substr($line, $colonPos + 1));
            if ($key === '') {
                continue;
            }
            $len = strlen($rawValue);
            if ($len >= 2) {
                $first = $rawValue[0];
                $last = $rawValue[$len - 1];
                if (($first === '"' && $last === '"') || ($first === "'" && $last === "'")) {
                    $rawValue = substr($rawValue, 1, -1);
                }
            }
            $meta[$key] = $rawValue;
        }
        return $meta;
    }
}
