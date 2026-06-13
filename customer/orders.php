<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('customer');

$orders = dbFetchAll('sp_CustomerOrders', [(int) currentUser()['customer_id']]);
$pageTitle = 'Siparişlerim';
$pageSubtitle = 'Geçmiş siparişlerinizi ve kargo durumunu takip edin';

require_once __DIR__ . '/../includes/header.php';
?>
<div class="nans-card">
    <div class="table-responsive">
        <table class="table mb-0">
            <thead><tr><th>Sipariş</th><th>Tarih</th><th>Toplam</th><th>Durum</th><th>Kargo</th><th></th></tr></thead>
            <tbody>
            <?php foreach ($orders as $order): ?>
                <tr>
                    <td>#<?= (int) $order['id'] ?></td>
                    <td><?= e($order['order_date']) ?></td>
                    <td><?= money($order['total']) ?></td>
                    <td><span class="badge bg-<?= orderStatusClass($order['status']) ?>"><?= e(orderStatusLabel($order['status'])) ?></span></td>
                    <td><?= e($order['tracking_number'] ?? '-') ?> · <?= e($order['shipment_status'] ?? '-') ?></td>
                    <td class="text-end"><a class="btn btn-sm btn-outline-primary" href="<?= url('customer/order_detail.php?id=' . (int) $order['id']) ?>">Detay</a></td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$orders): ?>
                <tr><td colspan="6" class="text-muted">Henüz siparişiniz yok.</td></tr>
            <?php endif; ?>
            </tbody>
        </table>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

