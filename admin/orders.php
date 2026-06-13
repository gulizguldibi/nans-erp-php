<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        dbExecute('sp_UpdateOrder', [(int) $_POST['order_id'], $_POST['status']]);
        flash('success', 'Sipariş durumu güncellendi.');
    } catch (Throwable $exception) {
        flash('danger', 'Sipariş güncellenemedi: ' . $exception->getMessage());
    }

    redirect('admin/orders.php');
}

$pageTitle = 'Sipariş Yönetimi';
$pageSubtitle = 'Siparişleri listeleyin ve durum güncelleyin';
$orders = dbFetchAll('sp_ListOrders');

require_once __DIR__ . '/../includes/header.php';
?>
<div class="card">
    <div class="card-body table-responsive p-0">
        <table class="table table-hover mb-0">
            <thead>
            <tr>
                <th>No</th>
                <th>Müşteri</th>
                <th>Tarih</th>
                <th>Toplam</th>
                <th>Durum</th>
                <th></th>
            </tr>
            </thead>
            <tbody>
            <?php foreach ($orders as $order): ?>
                <tr>
                    <td>#<?= (int) $order['id'] ?></td>
                    <td><?= e($order['customer_name']) ?></td>
                    <td><?= e($order['order_date']) ?></td>
                    <td><?= money($order['total']) ?></td>
                    <td>
                        <form class="d-flex gap-2" method="post">
                            <input type="hidden" name="order_id" value="<?= (int) $order['id'] ?>">
                            <select class="form-select form-select-sm" name="status">
                                <?php foreach (ORDER_STATUSES as $value => $label): ?>
                                    <option value="<?= e($value) ?>" <?= $order['status'] === $value ? 'selected' : '' ?>><?= e($label) ?></option>
                                <?php endforeach; ?>
                            </select>
                            <button class="btn btn-sm btn-outline-primary" type="submit"><i class="bi bi-check2"></i></button>
                        </form>
                    </td>
                    <td class="text-end">
                        <a class="btn btn-sm btn-outline-secondary" href="<?= url('admin/order_detail.php?id=' . (int) $order['id']) ?>">Detay</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

