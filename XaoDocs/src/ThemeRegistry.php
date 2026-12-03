<?php

declare(strict_types=1);

namespace XaoDocs;

use Xao\Exceptions\InvalidSlugException;
use Xao\Exceptions\XaoException;

/**
 * Registry of allowlisted XSLT 3.0 theme collections under themes/<id>/theme.json.
 */
final class ThemeRegistry
{
    /** @var array<int, string> */
    private const THEME_ORDER = ['atlas', 'folio', 'console', 'reader', 'handbook'];

    private string $themesDir;

    /** @var array<string, array<string, string>> */
    private array $themes = [];

    public function __construct(string $themesDir)
    {
        $resolved = realpath($themesDir);
        if ($resolved === false || !is_dir($resolved)) {
            throw new XaoException('Themes directory does not exist.', 'THEMES_DIR_INVALID', ['themesDir' => $themesDir]);
        }
        $this->themesDir = rtrim($resolved, DIRECTORY_SEPARATOR);
        $this->loadThemes();
    }

    public function getDefaultThemeId(): string
    {
        return 'atlas';
    }

    /**
     * @return array<int, array<string, string>>
     */
    public function all(): array
    {
        return array_values($this->themes);
    }

    /**
     * Resolve and validate a theme ID (omitted/empty defaults to 'atlas').
     *
     * @return array<string, string>
     */
    public function resolve(?string $requestedTheme): array
    {
        if ($requestedTheme === null || trim($requestedTheme) === '') {
            return $this->themes[$this->getDefaultThemeId()];
        }

        $id = strtolower(trim($requestedTheme));
        if (!isset($this->themes[$id])) {
            throw new InvalidSlugException(
                'Unknown theme collection requested.',
                400,
                'UNKNOWN_THEME',
                ['theme' => $requestedTheme]
            );
        }

        return $this->themes[$id];
    }

    private function loadThemes(): void
    {
        foreach (self::THEME_ORDER as $id) {
            $manifestPath = $this->themesDir . DIRECTORY_SEPARATOR . $id . DIRECTORY_SEPARATOR . 'theme.json';
            if (!is_file($manifestPath)) {
                continue;
            }
            $json = file_get_contents($manifestPath);
            if ($json === false) {
                throw new XaoException('Failed to read theme manifest.', 'THEME_MANIFEST_ERROR', ['theme' => $id]);
            }
            $data = json_decode($json, true, 16, JSON_THROW_ON_ERROR);
            if (!is_array($data)) {
                throw new XaoException('Invalid theme manifest JSON.', 'THEME_MANIFEST_ERROR', ['theme' => $id]);
            }

            $this->themes[$id] = [
                'id' => $id,
                'name' => (string) ($data['name'] ?? ucfirst($id)),
                'tagline' => (string) ($data['tagline'] ?? ''),
                'audience' => (string) ($data['audience'] ?? ''),
                'structure' => (string) ($data['structure'] ?? ''),
                'stylesheet' => (string) ($data['stylesheet'] ?? ($id . '/page.xsl')),
                'css' => (string) ($data['css'] ?? ('/assets/' . $id . '.css')),
            ];
        }

        if (!isset($this->themes[$this->getDefaultThemeId()])) {
            throw new XaoException('Default theme "atlas" is missing.', 'THEME_MANIFEST_MISSING');
        }
    }
}
