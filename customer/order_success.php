<?php

require_once __DIR__ . '/../includes/session.php';

checkRole('customer');

$pageTitle = 'Sipariş Alındı';
$pageSubtitle = 'Siparişiniz başarıyla oluşturuldu';
$orderId = (int) ($_GET['id'] ?? 0);

require_once __DIR__ . '/../includes/header.php';
?>
<div class="nans-card p-5 text-center">
    <i class="bi bi-check-circle text-success success-icon"></i>
    <h2 class="h3 mt-3">Sipariş #<?= $orderId ?> oluşturuldu.</h2>
    <p class="text-muted">Kargo ve durum bilgilerini siparişlerim ekranından takip edebilirsiniz.</p>
    <div class="d-flex justify-content-center gap-2">
        <a class="btn btn-primary" href="<?= url('customer/orders.php') ?>">Siparişlerim</a>
        <a class="btn btn-outline-primary" href="<?= url('customer/index.php') ?>">Alışverişe Devam</a>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

