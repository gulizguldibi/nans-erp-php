<?php

declare(strict_types=1);

require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/functions.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function currentUser(): ?array
{
    if (!isset($_SESSION['user'])) {
        return null;
    }

    $_SESSION['user']['id'] = $_SESSION['user_id'] ?? $_SESSION['user']['id'];
    $_SESSION['user']['customer_id'] = $_SESSION['customer_id'] ?? $_SESSION['user']['customer_id'];
    $_SESSION['user']['role'] = $_SESSION['role'] ?? $_SESSION['user']['role'];

    return $_SESSION['user'];
}

function isLoggedIn(): bool
{
    return currentUser() !== null;
}

function requireLogin(): void
{
    if (!isLoggedIn()) {
        flash('warning', 'Devam etmek için giriş yapmalısınız.');
        redirect('login.php');
    }
}

function requireRole(string $role): void
{
    requireLogin();

    if ((currentUser()['role'] ?? null) !== $role) {
        flash('danger', 'Bu sayfaya erişim yetkiniz yok.');
        redirect('index.php');
    }
}

function checkRole(string $role): void
{
    requireRole($role);
}

function loginUser(array $user): void
{
    session_regenerate_id(true);

    $_SESSION['user'] = [
        'id' => (int) $user['id'],
        'customer_id' => isset($user['customer_id']) ? (int) $user['customer_id'] : null,
        'full_name' => $user['full_name'],
        'email' => $user['email'],
        'role' => $user['role'],
    ];
    $_SESSION['user_id'] = (int) $user['id'];
    $_SESSION['customer_id'] = isset($user['customer_id']) ? (int) $user['customer_id'] : null;
    $_SESSION['role'] = $user['role'];
}

function logoutUser(): void
{
    $_SESSION = [];

    if (ini_get('session.use_cookies')) {
        $params = session_get_cookie_params();
        setcookie(session_name(), '', time() - 42000, $params['path'], $params['domain'], $params['secure'], $params['httponly']);
    }

    session_destroy();
}
