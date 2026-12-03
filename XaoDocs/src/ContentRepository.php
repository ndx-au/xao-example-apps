<?php

declare(strict_types=1);

namespace XaoDocs;

use Xao\App\SlugValidator;
use Xao\Exceptions\InvalidSlugException;
use Xao\Exceptions\XaoException;

/**
 * Flat-file Markdown content repository with strict slug allowlist and realpath containment.
 */
final class ContentRepository
{
    private string $contentDir;

    public function __construct(string $contentDir)
    {
        $resolved = realpath($contentDir);
        if ($resolved === false || !is_dir($resolved)) {
            throw new XaoException(
                'Content directory does not exist.',
                'CONTENT_DIR_INVALID',
                ['contentDir' => $contentDir]
            );
        }
        $this->contentDir = rtrim($resolved, DIRECTORY_SEPARATOR);
    }

    public function getContentDir(): string
    {
        return $this->contentDir;
    }

    /**
     * List all Markdown documents sorted by frontmatter order, then title.
     *
     * @return array<int, array<string, mixed>>
     */
    public function listPages(): array
    {
        $entries = scandir($this->contentDir);
        if ($entries === false) {
            return [];
        }

        $pages = [];
        foreach ($entries as $entry) {
            if ($entry === '.' || $entry === '..' || !str_ends_with($entry, '.md')) {
                continue;
            }
            $slug = substr($entry, 0, -3);
            if (preg_match('/^[a-z0-9]+(?:-[a-z0-9]+)*$/', $slug) !== 1) {
                continue;
            }
            $page = $this->loadPageRecord($slug, false);
            if ($page !== null) {
                $pages[] = $page;
            }
        }

        usort($pages, static function (array $a, array $b): int {
            $orderCmp = ($a['order'] <=> $b['order']);
            if ($orderCmp !== 0) {
                return $orderCmp;
            }
            return strcmp((string) $a['title'], (string) $b['title']);
        });

        return $pages;
    }

    /**
     * Group sorted pages into ordered navigation sections.
     *
     * @return array<int, array{name: string, items: array<int, array<string, mixed>>}>
     */
    public function getSections(): array
    {
        $pages = $this->listPages();
        $grouped = [];

        foreach ($pages as $page) {
            $section = (string) $page['section'];
            if (!isset($grouped[$section])) {
                $grouped[$section] = [
                    'name' => $section,
                    'items' => [],
                ];
            }
            $grouped[$section]['items'][] = $page;
        }

        return array_values($grouped);
    }

    /**
     * Load a single page by slug, enforcing strict validation and realpath containment.
     * Returns null when the document does not exist.
     *
     * @return array<string, mixed>|null
     */
    public function getPage(string $rawSlug): ?array
    {
        $slug = SlugValidator::validate($rawSlug);
        $page = $this->loadPageRecord($slug, true);
        if ($page === null) {
            return null;
        }

        $all = $this->listPages();
        $prev = null;
        $next = null;
        $count = count($all);
        for ($i = 0; $i < $count; $i++) {
            if ($all[$i]['slug'] === $slug) {
                if ($i > 0) {
                    $prev = [
                        'slug' => $all[$i - 1]['slug'],
                        'title' => $all[$i - 1]['title'],
                    ];
                }
                if ($i + 1 < $count) {
                    $next = [
                        'slug' => $all[$i + 1]['slug'],
                        'title' => $all[$i + 1]['title'],
                    ];
                }
                break;
            }
        }

        $page['prev'] = $prev;
        $page['next'] = $next;
        return $page;
    }

    public function resolvePagePath(string $slug): ?string
    {
        SlugValidator::validate($slug);
        $candidate = $this->contentDir . DIRECTORY_SEPARATOR . $slug . '.md';
        $resolved = realpath($candidate);
        if ($resolved === false || !is_file($resolved)) {
            return null;
        }

        $prefix = $this->contentDir . DIRECTORY_SEPARATOR;
        if (!str_starts_with($resolved, $prefix)) {
            throw new InvalidSlugException(
                'Document resolves outside the content directory.',
                403,
                'SLUG_TRAVERSAL',
                ['slug' => $slug]
            );
        }

        return $resolved;
    }

    /**
     * @return array<string, mixed>|null
     */
    private function loadPageRecord(string $slug, bool $includeBody): ?array
    {
        $resolved = $this->resolvePagePath($slug);
        if ($resolved === null) {
            return null;
        }
        $raw = file_get_contents($resolved);
        if ($raw === false) {
            throw new XaoException('Failed to read Markdown document.', 'CONTENT_READ_ERROR', ['slug' => $slug]);
        }

        $parsed = FrontMatterParser::parse($raw);
        $meta = $parsed['meta'];
        $body = $parsed['body'];

        $words = self::countWords($body);
        $readingMinutes = max(1, (int) ceil($words / 220));

        $tags = [];
        if (isset($meta['tags']) && is_array($meta['tags'])) {
            foreach ($meta['tags'] as $tag) {
                $t = trim((string) $tag);
                if ($t !== '') {
                    $tags[] = $t;
                }
            }
        }

        $record = [
            'slug' => $slug,
            'title' => isset($meta['title']) && is_string($meta['title']) && $meta['title'] !== ''
                ? $meta['title']
                : ucwords(str_replace('-', ' ', $slug)),
            'description' => isset($meta['description']) && is_string($meta['description'])
                ? $meta['description']
                : '',
            'section' => isset($meta['section']) && is_string($meta['section']) && $meta['section'] !== ''
                ? $meta['section']
                : 'Documentation',
            'order' => isset($meta['order']) && is_int($meta['order']) ? $meta['order'] : 999,
            'audience' => isset($meta['audience']) && is_string($meta['audience']) && $meta['audience'] !== ''
                ? $meta['audience']
                : 'Developers',
            'status' => isset($meta['status']) && is_string($meta['status']) && $meta['status'] !== ''
                ? $meta['status']
                : 'stable',
            'tags' => $tags,
            'words' => $words,
            'reading_minutes' => $readingMinutes,
            'source_file' => 'content/' . $slug . '.md',
        ];

        if ($includeBody) {
            $record['body'] = $body;
        }

        return $record;
    }

    private static function countWords(string $markdownBody): int
    {
        $stripped = preg_replace('/```.*?```/s', ' ', $markdownBody) ?? $markdownBody;
        $stripped = preg_replace('/[`#*_>\[\]()|!-]+/', ' ', $stripped) ?? $stripped;
        $trimmed = trim($stripped);
        if ($trimmed === '') {
            return 0;
        }
        $parts = preg_split('/\s+/', $trimmed);
        return is_array($parts) ? count($parts) : 0;
    }
}
