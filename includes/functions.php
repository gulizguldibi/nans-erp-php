<?php

declare(strict_types=1);

function e(?string $value): string
{
    return htmlspecialchars((string) $value, ENT_QUOTES, 'UTF-8');
}

function url(string $path = ''): string
{
    static $basePath = null;

    $path = ltrim($path, '/');

    if (BASE_URL !== '') {
        return BASE_URL . ($path === '' ? '/' : '/' . $path);
    }

    if ($basePath === null) {
        $script = $_SERVER['SCRIPT_NAME'] ?? '';
        $basePath = str_contains($script, '/admin/') || str_contains($script, '/customer/')
            ? dirname(dirname($script))
            : dirname($script);
        $basePath = rtrim(str_replace('\\', '/', $basePath), '/');
        $basePath = $basePath === '' || $basePath === '.' ? '' : $basePath;
    }

    return $basePath . ($path === '' ? '/' : '/' . $path);
}

function redirect(string $path): never
{
    header('Location: ' . url($path));
    exit;
}

function flash(string $type, string $message): void
{
    $_SESSION['flash'][] = [
        'type' => $type,
        'message' => $message,
    ];
}

function consumeFlash(): array
{
    $messages = $_SESSION['flash'] ?? [];
    unset($_SESSION['flash']);

    return $messages;
}

function money(float|int|string|null $amount): string
{
    return number_format((float) $amount, 2, ',', '.') . ' TL';
}

function orderStatusLabel(string $status): string
{
    return ORDER_STATUSES[$status] ?? ucfirst($status);
}

function orderStatusClass(string $status): string
{
    return match ($status) {
        'Pending' => 'warning',
        'Processing' => 'primary',
        'Shipped' => 'secondary',
        'Delivered' => 'success',
        'Cancelled' => 'danger',
        default => 'light',
    };
}

function userInitials(?string $fullName): string
{
    $parts = preg_split('/\s+/', trim((string) $fullName));
    $initials = '';

    foreach ($parts as $part) {
        if ($part !== '') {
            $initials .= mb_strtoupper(mb_substr($part, 0, 1));
        }

        if (mb_strlen($initials) >= 2) {
            break;
        }
    }

    return $initials ?: 'N';
}

function cartItems(): array
{
    return $_SESSION['cart']['items'] ?? [];
}

function cartCount(): int
{
    $count = 0;
    foreach (cartItems() as $item) {
        $count += (int) $item['qty'];
    }

    return $count;
}

function cartTotal(): float
{
    $total = 0.0;
    foreach (cartItems() as $item) {
        $total += (float) $item['price'] * (int) $item['qty'];
    }

    return $total;
}

function saveCart(array $items): void
{
    $normalized = [];
    foreach ($items as $item) {
        $qty = max(1, (int) $item['qty']);
        $normalized[(int) $item['product_id']] = [
            'product_id' => (int) $item['product_id'],
            'name' => (string) $item['name'],
            'qty' => $qty,
            'price' => (float) $item['price'],
        ];
    }

    $_SESSION['cart'] = [
        'items' => array_values($normalized),
        'total' => array_reduce($normalized, fn ($carry, $item) => $carry + ($item['qty'] * $item['price']), 0.0),
        'updated_at' => date('Y-m-d H:i:s'),
    ];
}

function addToCart(array $product, int $qty = 1): void
{
    $items = cartItems();
    $productId = (int) $product['id'];
    $found = false;

    foreach ($items as &$item) {
        if ((int) $item['product_id'] === $productId) {
            $item['qty'] += max(1, $qty);
            $found = true;
            break;
        }
    }

    if (!$found) {
        $items[] = [
            'product_id' => $productId,
            'name' => $product['name'],
            'qty' => max(1, $qty),
            'price' => (float) $product['price'],
        ];
    }

    saveCart($items);
}

function removeFromCart(int $productId): void
{
    $items = array_values(array_filter(
        cartItems(),
        fn ($item) => (int) $item['product_id'] !== $productId
    ));

    saveCart($items);
}

function clearCart(): void
{
    unset($_SESSION['cart']);
}

function activeClass(string $needle): string
{
    $script = $_SERVER['SCRIPT_NAME'] ?? '';
    return str_contains($script, $needle) ? 'active' : '';
}
