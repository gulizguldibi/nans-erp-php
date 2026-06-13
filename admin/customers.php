<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        dbExecute('sp_UpdateCustomer', [
            (int) $_POST['customer_id'],
            $_POST['first_name'],
            $_POST['last_name'],
            (int) $_POST['active'],
        ]);
        flash('success', 'Müşteri durumu güncellendi.');
    } catch (Throwable $exception) {
        flash('danger', 'Müşteri güncellenemedi: ' . $exception->getMessage());
    }

    redirect('admin/customers.php');
}

$pageTitle = 'Müşteriler';
$pageSubtitle = 'Müşteri listesini ve hesap durumlarını yönetin';
$customers = dbFetchAll('sp_ListCustomers');

require_once __DIR__ . '/../includes/header.php';
?>
<div class="card">
    <div class="card-body table-responsive p-0">
        <table class="table table-hover mb-0">
            <thead><tr><th>Müşteri</th><th>E-posta</th><th>Telefon</th><th>Sipariş</th><th>Harcama</th><th>Durum</th><th></th></tr></thead>
            <tbody>
            <?php foreach ($customers as $customer): ?>
                <tr>
                    <td class="fw-semibold"><?= e($customer['full_name']) ?></td>
                    <td><?= e($customer['email'] ?? '-') ?></td>
                    <td><?= e($customer['phone'] ?? '-') ?></td>
                    <td><?= (int) $customer['order_count'] ?></td>
                    <td><?= money($customer['total_spent']) ?></td>
                    <td><span class="badge bg-<?= (int) $customer['active'] === 1 ? 'success' : 'secondary' ?>"><?= (int) $customer['active'] === 1 ? 'Aktif' : 'Pasif' ?></span></td>
                    <td class="text-end">
                        <form method="post">
                            <input type="hidden" name="customer_id" value="<?= (int) $customer['id'] ?>">
                            <input type="hidden" name="first_name" value="<?= e($customer['first_name']) ?>">
                            <input type="hidden" name="last_name" value="<?= e($customer['last_name']) ?>">
                            <input type="hidden" name="active" value="<?= (int) $customer['active'] === 1 ? 0 : 1 ?>">
                            <button class="btn btn-sm btn-outline-secondary" type="submit">
                                <?= (int) $customer['active'] === 1 ? 'Pasife Al' : 'Aktifleştir' ?>
                            </button>
                        </form>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

