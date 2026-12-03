<?php

declare(strict_types=1);

if (!function_exists('xaomailforms_autoload')) {
    /**
     * Named PSR-4 autoloader for XaoMailForms\ and Xao\ namespaces.
     * Uses a named function and zero top-level variables so PHC worker-mode
     * bootstrap retains it cleanly across requests.
     */
    function xaomailforms_autoload(string $class): void
    {
        if (str_starts_with($class, 'XaoMailForms\\')) {
            $relative = substr($class, 13);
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

if (!defined('XAOMAILFORMS_AUTOLOADER_REGISTERED')) {
    define('XAOMAILFORMS_AUTOLOADER_REGISTERED', true);
    spl_autoload_register('xaomailforms_autoload');
}
