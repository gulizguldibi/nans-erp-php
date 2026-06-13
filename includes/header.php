<?php

require_once __DIR__ . '/session.php';

$user = currentUser();
$isAdmin = ($user['role'] ?? null) === 'admin';
$title = $pageTitle ?? APP_NAME;
$bodyClass = $isAdmin ? 'hold-transition sidebar-mini layout-fixed' : 'customer-shell';
?>
<!doctype html>
<html lang="tr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= e($title) ?> | <?= APP_NAME ?></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <?php if ($isAdmin): ?>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/admin-lte@3.2/dist/css/adminlte.min.css">
    <?php endif; ?>
    <link rel="stylesheet" href="<?= url('assets/css/app.css') ?>">
</head>
<body class="<?= e($bodyClass) ?>">
<?php if ($isAdmin): ?>
<div class="wrapper">
    <nav class="main-header navbar navbar-expand navbar-white navbar-light">
        <ul class="navbar-nav">
            <li class="nav-item">
                <a class="nav-link" data-widget="pushmenu" href="#" role="button"><i class="bi bi-list"></i></a>
            </li>
            <li class="nav-item d-none d-sm-inline-block">
                <span class="nav-link text-muted"><?= APP_TAGLINE ?></span>
            </li>
        </ul>
        <ul class="navbar-nav ms-auto">
            <li class="nav-item">
                <span class="nav-link fw-semibold"><?= e($user['full_name'] ?? '') ?></span>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="<?= url('logout.php') ?>"><i class="bi bi-box-arrow-right"></i> Çıkış</a>
            </li>
        </ul>
    </nav>

    <aside class="main-sidebar sidebar-dark-primary elevation-4">
        <a href="<?= url('admin/dashboard.php') ?>" class="brand-link text-decoration-none">
            <span class="brand-text fw-bold ps-2">NANS ERP</span>
        </a>
        <div class="sidebar">
            <div class="user-panel mt-3 pb-3 mb-3 d-flex align-items-center">
                <div class="avatar-chip"><?= e(userInitials($user['full_name'] ?? '')) ?></div>
                <div class="info">
                    <a href="#" class="d-block text-decoration-none"><?= e($user['full_name'] ?? '') ?></a>
                </div>
            </div>
            <nav class="mt-2">
                <ul class="nav nav-pills nav-sidebar flex-column" role="menu">
                    <li class="nav-item"><a href="<?= url('admin/dashboard.php') ?>" class="nav-link <?= activeClass('/admin/dashboard.php') ?>"><i class="nav-icon bi bi-speedometer2"></i><p>Dashboard</p></a></li>
                    <li class="nav-item"><a href="<?= url('admin/products.php') ?>" class="nav-link <?= activeClass('/admin/products') ?>"><i class="nav-icon bi bi-box-seam"></i><p>Ürünler</p></a></li>
                    <li class="nav-item"><a href="<?= url('admin/stock.php') ?>" class="nav-link <?= activeClass('/admin/stock.php') ?>"><i class="nav-icon bi bi-stack"></i><p>Stok</p></a></li>
                    <li class="nav-item"><a href="<?= url('admin/orders.php') ?>" class="nav-link <?= activeClass('/admin/orders') ?>"><i class="nav-icon bi bi-receipt"></i><p>Siparişler</p></a></li>
                    <li class="nav-item"><a href="<?= url('admin/customers.php') ?>" class="nav-link <?= activeClass('/admin/customers.php') ?>"><i class="nav-icon bi bi-people"></i><p>Müşteriler</p></a></li>
                    <li class="nav-item"><a href="<?= url('admin/reports.php') ?>" class="nav-link <?= activeClass('/admin/reports.php') ?>"><i class="nav-icon bi bi-graph-up-arrow"></i><p>Raporlar</p></a></li>
                </ul>
            </nav>
        </div>
    </aside>

    <main class="content-wrapper">
        <section class="content-header">
            <div class="container-fluid">
                <div class="d-flex justify-content-between align-items-center gap-3">
                    <div>
                        <h1 class="m-0"><?= e($pageTitle ?? 'Dashboard') ?></h1>
                        <?php if (!empty($pageSubtitle)): ?>
                            <p class="text-muted mb-0"><?= e($pageSubtitle) ?></p>
                        <?php endif; ?>
                    </div>
                    <?= $pageAction ?? '' ?>
                </div>
            </div>
        </section>
        <section class="content">
            <div class="container-fluid">
<?php else: ?>
<nav class="navbar navbar-expand-lg customer-nav sticky-top">
    <div class="container">
        <a class="navbar-brand fw-bold" href="<?= url('customer/index.php') ?>">NANS</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#customerNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="customerNav">
            <ul class="navbar-nav me-auto">
                <li class="nav-item"><a class="nav-link <?= activeClass('/customer/index.php') ?>" href="<?= url('customer/index.php') ?>">Ürünler</a></li>
                <?php if (isLoggedIn()): ?>
                    <li class="nav-item"><a class="nav-link <?= activeClass('/customer/orders') ?>" href="<?= url('customer/orders.php') ?>">Siparişlerim</a></li>
                    <li class="nav-item"><a class="nav-link <?= activeClass('/customer/profile.php') ?>" href="<?= url('customer/profile.php') ?>">Profil</a></li>
                <?php endif; ?>
            </ul>
            <div class="d-flex align-items-center gap-2">
                <a class="btn btn-outline-primary position-relative" href="<?= url('customer/cart.php') ?>">
                    <i class="bi bi-bag"></i>
                    <?php if (cartCount() > 0): ?>
                        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger"><?= cartCount() ?></span>
                    <?php endif; ?>
                </a>
                <?php if (isLoggedIn()): ?>
                    <span class="small text-muted d-none d-md-inline"><?= e($user['full_name'] ?? '') ?></span>
                    <a class="btn btn-primary" href="<?= url('logout.php') ?>">Çıkış</a>
                <?php else: ?>
                    <a class="btn btn-outline-primary" href="<?= url('login.php') ?>">Giriş</a>
                    <a class="btn btn-primary" href="<?= url('register.php') ?>">Kayıt</a>
                <?php endif; ?>
            </div>
        </div>
    </div>
</nav>
<main class="customer-main">
    <div class="container py-4">
        <?php if (!empty($pageTitle)): ?>
            <div class="page-heading">
                <h1><?= e($pageTitle) ?></h1>
                <?php if (!empty($pageSubtitle)): ?>
                    <p><?= e($pageSubtitle) ?></p>
                <?php endif; ?>
            </div>
        <?php endif; ?>
<?php endif; ?>

<?php foreach (consumeFlash() as $message): ?>
    <div class="alert alert-<?= e($message['type']) ?> alert-dismissible fade show" role="alert">
        <?= e($message['message']) ?>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Kapat"></button>
    </div>
<?php endforeach; ?>

