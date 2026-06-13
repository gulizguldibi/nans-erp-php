<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('customer');

$orderId = (int) ($_GET['id'] ?? 0);
$order = dbFetchOne('sp_GetOrder', [$orderId]);

if (!$order || (int) $order['customer_id'] !== (int) currentUser()['customer_id']) {
    flash('danger', 'Sipariş bulunamadı.');
    redirect('customer/orders.php');
}

$items = dbFetchAll('sp_GetOrderItems', [$orderId]);
$pageTitle = 'Sipariş #' . $orderId;
$pageSubtitle = orderStatusLabel($order['status']);

require_once __DIR__ . '/../includes/header.php';
?>
<div class="nans-card">
    <div class="p-3 border-bottom d-flex justify-content-between align-items-center">
        <div>
            <div class="muted-label">Kargo</div>
            <strong><?= e($order['tracking_number'] ?? 'Takip no bekleniyor') ?></strong>
        </div>
        <span class="badge bg-<?= orderStatusClass($order['status']) ?>"><?= e(orderStatusLabel($order['status'])) ?></span>
    </div>
    <div class="table-responsive">
        <table class="table mb-0">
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
            <tfoot><tr><th colspan="4" class="text-end">Toplam</th><th><?= money($order['total']) ?></th></tr></tfoot>
        </table>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

