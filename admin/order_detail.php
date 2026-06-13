<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

$orderId = (int) ($_GET['id'] ?? 0);
$order = dbFetchOne('sp_GetOrder', [$orderId]);

if (!$order) {
    flash('danger', 'Sipariş bulunamadı.');
    redirect('admin/orders.php');
}

$items = dbFetchAll('sp_GetOrderItems', [$orderId]);
$pageTitle = 'Sipariş #' . $orderId;
$pageSubtitle = $order['customer_name'] . ' · ' . orderStatusLabel($order['status']);

require_once __DIR__ . '/../includes/header.php';
?>
<div class="row g-3">
    <div class="col-lg-4">
        <div class="card">
            <div class="card-body">
                <div class="muted-label">Müşteri</div>
                <h5><?= e($order['customer_name']) ?></h5>
                <div class="muted-label">E-posta</div>
                <p><?= e($order['customer_email'] ?? '-') ?></p>
                <div class="muted-label">Kargo</div>
                <p><?= e($order['tracking_number'] ?? 'Henüz takip no yok') ?> · <?= e($order['shipment_status'] ?? '-') ?></p>
                <span class="badge bg-<?= orderStatusClass($order['status']) ?>"><?= e(orderStatusLabel($order['status'])) ?></span>
            </div>
        </div>
    </div>
    <div class="col-lg-8">
        <div class="card">
            <div class="card-body table-responsive p-0">
                <table class="table table-hover mb-0">
                    <thead><tr><th>Ürün</th><th>Varyant</th><th>Adet</th><th>Birim</th><th>Toplam</th></tr></thead>
                    <tbody>
                    <?php foreach ($items as $item): ?>
                        <tr>
                            <td><?= e($item['product_name']) ?></td>
                            <td><?= e($item['variant_name'] ?? '-') ?></td>
                            <td><?= (int) $item['quantity'] ?></td>
                            <td><?= money($item['unit_price']) ?></td>
                            <td><?= money($item['line_total']) ?></td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                    <tfoot>
                    <tr><th colspan="4" class="text-end">Genel Toplam</th><th><?= money($order['total']) ?></th></tr>
                    </tfoot>
                </table>
            </div>
        </div>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

