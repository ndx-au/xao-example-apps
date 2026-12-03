<?php

declare(strict_types=1);

namespace XaoSite;

use DOMElement;
use DOMNode;
use Xao\DomDoc;

/**
 * Parses a Markdown page with optional YAML-subset frontmatter into structured
 * DOM fragments (hero, pipeline steps, and optional extra sections) so all
 * editorial copy lives in content/*.md rather than XSLT templates.
 */
final class HomeDocument
{
    private const CM_NS = 'http://commonmark.org/xml/1.0';

    /**
     * @return array{meta: array<string, mixed>, body: string}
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
     * Populate $doc with <page-meta>, <hero>, <pipeline>, and <extra-sections>
     * derived from $rawMarkdown, and return parsed frontmatter metadata.
     *
     * @return array<string, string>
     */
    public static function populate(DomDoc $doc, string $rawMarkdown): array
    {
        $split = self::splitFrontMatter($rawMarkdown);
        $metaNode = $doc->ndAppendToRoot('page-meta');
        foreach ($split['meta'] as $key => $value) {
            if (is_scalar($value) && preg_match('/^[a-zA-Z_][a-zA-Z0-9_-]*$/', $key) === 1) {
                $doc->ndAppendToNode($metaNode, $key, (string) $value);
            }
        }

        $parsed = new DomDoc(phc_markdown_to_dom($split['body'], ['gfm' => true, 'unsafe_html' => false]));
        $root = $parsed->getRoot();

        $heroNode = $doc->ndAppendToRoot('hero');
        $pipelineNode = $doc->ndAppendToRoot('pipeline');
        $extraNode = $doc->ndAppendToRoot('extra-sections');

        $mode = 'hero';
        $currentTarget = null;
        $stepCount = 0;

        foreach ($root->childNodes as $child) {
            if (!$child instanceof DOMElement) {
                continue;
            }
            $local = $child->localName;

            if ($local === 'thematic_break') {
                $mode = 'extra';
                $currentTarget = null;
                continue;
            }

            if ($local === 'heading' && $child->getAttribute('level') === '1' && $mode === 'hero') {
                $doc->ndAppendToNode($heroNode, 'headline', self::collectText($child));
                continue;
            }

            if ($local === 'heading' && $child->getAttribute('level') === '2') {
                if ($mode === 'hero') {
                    $mode = 'pipeline';
                }
                if ($mode === 'pipeline') {
                    $stepCount++;
                    [$title, $artifact] = self::splitStepHeading($child);
                    $step = $doc->ndAppendToNode($pipelineNode, 'step', null, [
                        'number' => sprintf('%02d', $stepCount),
                        'title' => $title,
                        'artifact' => $artifact,
                    ]);
                    $currentTarget = $step;
                } else {
                    $section = $doc->ndAppendToNode($extraNode, 'section', null, [
                        'title' => self::collectText($child),
                    ]);
                    $currentTarget = $section;
                }
                continue;
            }

            if ($mode === 'hero') {
                self::importCommonMarkNode($doc, $child, $heroNode);
                continue;
            }

            if ($currentTarget instanceof DOMElement) {
                self::importCommonMarkNode($doc, $child, $currentTarget);
            }
        }

        return $split['meta'];
    }

    private static function importCommonMarkNode(DomDoc $doc, DOMNode $source, DOMElement $parent): void
    {
        if ($source->nodeType === XML_TEXT_NODE) {
            $text = (string) $source->textContent;
            if ($text !== '') {
                $parent->appendChild($doc->getDocument()->createTextNode($text));
            }
            return;
        }
        if (!$source instanceof DOMElement) {
            return;
        }

        $el = $doc->getDocument()->createElementNS(self::CM_NS, $source->localName);
        if ($source->hasAttributes()) {
            foreach ($source->attributes as $attr) {
                $el->setAttribute($attr->nodeName, (string) $attr->nodeValue);
            }
        }
        $parent->appendChild($el);
        $hasChildElement = false;
        foreach ($source->childNodes as $child) {
            if ($child instanceof DOMElement) {
                $hasChildElement = true;
            }
            self::importCommonMarkNode($doc, $child, $el);
        }
        if (!$hasChildElement && $el->childNodes->length === 0 && $source->textContent !== '') {
            $el->appendChild($doc->getDocument()->createTextNode($source->textContent));
        }
    }

    /**
     * @return array{0: string, 1: string}
     */
    private static function splitStepHeading(DOMElement $heading): array
    {
        $titleParts = [];
        $artifact = '';
        foreach ($heading->childNodes as $child) {
            if ($child instanceof DOMElement && $child->localName === 'code') {
                $artifact = trim($child->textContent);
                continue;
            }
            $titleParts[] = self::collectText($child);
        }
        $title = trim(implode('', $titleParts));
        $title = trim(str_replace(['·', '|', '—'], '', $title));
        $title = preg_replace('/\s+/', ' ', $title) ?? $title;

        return [$title, $artifact];
    }

    private static function collectText(DOMNode $node): string
    {
        return trim($node->textContent);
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
