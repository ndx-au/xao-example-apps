<?php

declare(strict_types=1);

namespace XaoDocs;

/**
 * Pure-PHP parser for --- delimited YAML-subset frontmatter in Markdown files.
 * Works identically under PHC and PHP 8.4 with zero external extensions.
 */
final class FrontMatterParser
{
    /**
     * Parse optional leading frontmatter and return ['meta' => array, 'body' => string].
     *
     * @return array{meta: array<string, mixed>, body: string}
     */
    public static function parse(string $rawMarkdown): array
    {
        $normalized = str_replace(["\r\n", "\r"], "\n", $rawMarkdown);
        if (!str_starts_with($normalized, "---\n")) {
            return [
                'meta' => [],
                'body' => $normalized,
            ];
        }

        $endMarker = strpos($normalized, "\n---\n", 4);
        $endOffset = 5;
        if ($endMarker === false) {
            if (str_ends_with($normalized, "\n---")) {
                $endMarker = strlen($normalized) - 4;
                $endOffset = 4;
            } else {
                return [
                    'meta' => [],
                    'body' => $normalized,
                ];
            }
        }

        $yamlBlock = substr($normalized, 4, $endMarker - 4);
        $body = ltrim(substr($normalized, $endMarker + $endOffset), "\n");

        return [
            'meta' => self::parseKeyValues($yamlBlock),
            'body' => $body,
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private static function parseKeyValues(string $block): array
    {
        $meta = [];
        $lines = explode("\n", $block);
        $currentListKey = null;

        foreach ($lines as $line) {
            $trimmed = trim($line);
            if ($trimmed === '' || str_starts_with($trimmed, '#')) {
                continue;
            }

            if ($currentListKey !== null && str_starts_with($trimmed, '- ')) {
                $item = self::unquote(trim(substr($trimmed, 2)));
                if ($item !== '') {
                    $meta[$currentListKey][] = $item;
                }
                continue;
            }

            $currentListKey = null;
            $colonPos = strpos($line, ':');
            if ($colonPos === false) {
                continue;
            }

            $key = trim(substr($line, 0, $colonPos));
            if ($key === '') {
                continue;
            }

            $rawValue = trim(substr($line, $colonPos + 1));
            if ($rawValue === '') {
                $meta[$key] = [];
                $currentListKey = $key;
                continue;
            }

            $meta[$key] = self::parseScalarOrInlineList($rawValue);
        }

        return $meta;
    }

    private static function parseScalarOrInlineList(string $rawValue): mixed
    {
        if (str_starts_with($rawValue, '[') && str_ends_with($rawValue, ']')) {
            $inner = trim(substr($rawValue, 1, -1));
            if ($inner === '') {
                return [];
            }

            $items = [];
            foreach (explode(',', $inner) as $part) {
                $clean = self::unquote(trim($part));
                if ($clean !== '') {
                    $items[] = $clean;
                }
            }
            return $items;
        }

        if (preg_match('/^-?\d+$/', $rawValue) === 1) {
            return (int) $rawValue;
        }

        if ($rawValue === 'true') {
            return true;
        }
        if ($rawValue === 'false') {
            return false;
        }

        return self::unquote($rawValue);
    }

    private static function unquote(string $value): string
    {
        $len = strlen($value);
        if ($len >= 2) {
            $first = $value[0];
            $last = $value[$len - 1];
            if (($first === '"' && $last === '"') || ($first === "'" && $last === "'")) {
                return substr($value, 1, -1);
            }
        }
        return $value;
    }
}
