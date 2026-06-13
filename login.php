<?php

require_once __DIR__ . '/includes/session.php';
require_once __DIR__ . '/includes/db.php';

if (isLoggedIn()) {
    redirect((currentUser()['role'] ?? '') === 'admin' ? 'admin/dashboard.php' : 'customer/index.php');
}

$email = '';
$error = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $password = (string) ($_POST['password'] ?? '');

    try {
        $user = dbFetchOne('sp_authenticate_user', [$email]);

        if ($user && $user['status'] === 'active' && password_verify($password, $user['password_hash'])) {
            loginUser($user);
            flash('success', 'Hoş geldiniz, ' . $user['full_name'] . '.');
            redirect($user['role'] === 'admin' ? 'admin/dashboard.php' : 'customer/index.php');
        }

        $error = 'E-posta veya şifre hatalı.';
    } catch (Throwable $exception) {
        $error = 'Veritabanı bağlantısı kurulamadı. Kurulum bilgilerini kontrol edin.';
    }
}
?>
<!doctype html>
<html lang="tr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Giriş | <?= APP_NAME ?></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<?= url('assets/css/app.css') ?>">
</head>
<body class="auth-shell">
    <section class="auth-card">
        <div class="mb-4">
            <div class="auth-logo">NANS ERP</div>
            <p class="text-muted mb-0">Admin ve müşteri paneline güvenli giriş.</p>
        </div>

        <?php foreach (consumeFlash() as $message): ?>
            <div class="alert alert-<?= e($message['type']) ?>"><?= e($message['message']) ?></div>
        <?php endforeach; ?>

        <?php if ($error): ?>
            <div class="alert alert-danger"><?= e($error) ?></div>
        <?php endif; ?>

        <form method="post">
            <div class="mb-3">
                <label for="email" class="form-label">E-posta</label>
                <input id="email" class="form-control" type="email" name="email" value="<?= e($email) ?>" required autofocus>
            </div>
            <div class="mb-3">
                <label for="password" class="form-label">Şifre</label>
                <input id="password" class="form-control" type="password" name="password" required>
            </div>
            <button class="btn btn-primary w-100" type="submit">Giriş Yap</button>
        </form>

        <div class="d-flex justify-content-between align-items-center mt-4 small">
            <span class="text-muted">Müşteri hesabınız yok mu?</span>
            <a href="<?= url('register.php') ?>">Kayıt olun</a>
        </div>
    </section>
</body>
</html>

