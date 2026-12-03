<?php

declare(strict_types=1);

if (!function_exists('trailguide_autoload')) {
    /**
     * Named PSR-4 autoloader for XaoTrailGuide\ and Xao\ namespaces.
     * Uses a named function and zero top-level variables so PHC worker-mode
     * bootstrap retains it cleanly across requests.
     */
    function trailguide_autoload(string $class): void
    {
        if (str_starts_with($class, 'XaoTrailGuide\\')) {
            $relative = substr($class, 14);
            $file = __DIR__ . DIRECTORY_SEPARATOR . str_replace('\\', DIRECTORY_SEPARATOR, $relative) . '.php';
            if (is_file($file)) {
                require_once $file;
            }
            return;
        }

        if (str_starts_with($class, 'Xao\\')) {
            $xaoRootEnv = getenv('XAO_ROOT');
            $xaoSrcDir = (is_string($xaoRootEnv) && $xaoRootEnv !== '')
                ? rtrim($xaoRootEnv, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'src'
                : dirname(__DIR__, 3) . DIRECTORY_SEPARATOR . 'Xao' . DIRECTORY_SEPARATOR . 'src';
            $relative = substr($class, 4);
            $file = $xaoSrcDir . DIRECTORY_SEPARATOR . str_replace('\\', DIRECTORY_SEPARATOR, $relative) . '.php';
            if (is_file($file)) {
                require_once $file;
            }
        }
    }
}

if (!defined('TRAILGUIDE_AUTOLOADER_REGISTERED')) {
    define('TRAILGUIDE_AUTOLOADER_REGISTERED', true);
    spl_autoload_register('trailguide_autoload');
}
