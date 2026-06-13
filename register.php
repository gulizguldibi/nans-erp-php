<?php

require_once __DIR__ . '/includes/session.php';
require_once __DIR__ . '/includes/db.php';

if (isLoggedIn()) {
    redirect('index.php');
}

$form = [
    'full_name' => '',
    'email' => '',
    'phone' => '',
    'address' => '',
];
$error = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $form = [
        'full_name' => trim($_POST['full_name'] ?? ''),
        'email' => trim($_POST['email'] ?? ''),
        'phone' => trim($_POST['phone'] ?? ''),
        'address' => trim($_POST['address'] ?? ''),
    ];
    $password = (string) ($_POST['password'] ?? '');
    $passwordConfirm = (string) ($_POST['password_confirm'] ?? '');

    if ($password !== $passwordConfirm) {
        $error = 'Şifreler eşleşmiyor.';
    } elseif (mb_strlen($password) < 6) {
        $error = 'Şifre en az 6 karakter olmalı.';
    } else {
        try {
            dbExecute('sp_create_customer_user', [
                $form['full_name'],
                $form['email'],
                password_hash($password, PASSWORD_DEFAULT),
                $form['phone'],
                $form['address'],
            ]);
            flash('success', 'Kaydınız oluşturuldu. Şimdi giriş yapabilirsiniz.');
            redirect('login.php');
        } catch (Throwable $exception) {
            $error = 'Bu e-posta zaten kayıtlı olabilir veya veritabanı hazır değil.';
        }
    }
}
?>
<!doctype html>
<html lang="tr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Kayıt | <?= APP_NAME ?></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<?= url('assets/css/app.css') ?>">
</head>
<body class="auth-shell">
    <section class="auth-card">
        <div class="mb-4">
            <div class="auth-logo">NANS</div>
            <p class="text-muted mb-0">Müşteri hesabınızı oluşturun.</p>
        </div>

        <?php if ($error): ?>
            <div class="alert alert-danger"><?= e($error) ?></div>
        <?php endif; ?>

        <form method="post">
            <div class="mb-3">
                <label class="form-label" for="full_name">Ad Soyad</label>
                <input id="full_name" class="form-control" name="full_name" value="<?= e($form['full_name']) ?>" required>
            </div>
            <div class="mb-3">
                <label class="form-label" for="email">E-posta</label>
                <input id="email" class="form-control" type="email" name="email" value="<?= e($form['email']) ?>" required>
            </div>
            <div class="mb-3">
                <label class="form-label" for="phone">Telefon</label>
                <input id="phone" class="form-control" name="phone" value="<?= e($form['phone']) ?>">
            </div>
            <div class="mb-3">
                <label class="form-label" for="address">Adres</label>
                <textarea id="address" class="form-control" name="address" rows="2"><?= e($form['address']) ?></textarea>
            </div>
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="password">Şifre</label>
                    <input id="password" class="form-control" type="password" name="password" required>
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="password_confirm">Şifre Tekrar</label>
                    <input id="password_confirm" class="form-control" type="password" name="password_confirm" required>
                </div>
            </div>
            <button class="btn btn-primary w-100" type="submit">Kayıt Ol</button>
        </form>

        <div class="mt-4 small">
            <a href="<?= url('login.php') ?>">Giriş ekranına dön</a>
        </div>
    </section>
</body>
</html>

