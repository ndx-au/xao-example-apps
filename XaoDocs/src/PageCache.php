<?php

declare(strict_types=1);

namespace XaoDocs;

final class PageCache
{
    public function __construct(private string $directory, private int $ttlSeconds)
    {
    }

    public function get(string $key): ?string
    {
        if ($this->ttlSeconds <= 0) {
            return null;
        }
        $path = $this->path($key);
        $written = @filemtime($path);
        if ($written === false || $written <= time() - $this->ttlSeconds) {
            return null;
        }
        $body = @file_get_contents($path);
        return is_string($body) && $body !== '' ? $body : null;
    }

    public function put(string $key, string $body): void
    {
        if ($this->ttlSeconds <= 0 || !is_writable($this->directory)) {
            return;
        }
        $tmp = @tempnam($this->directory, 'render-');
        if ($tmp === false) {
            return;
        }
        try {
            if (@file_put_contents($tmp, $body) === strlen($body)) {
                @rename($tmp, $this->path($key));
            }
        } finally {
            if (is_file($tmp)) {
                @unlink($tmp);
            }
        }
    }

    private function path(string $key): string
    {
        return $this->directory . '/' . hash('sha256', $key) . '.page';
    }
}
