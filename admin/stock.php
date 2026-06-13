<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        dbExecute('sp_UpdateProductStock', [
            (int) $_POST['product_id'],
            (int) $_POST['warehouse_id'],
            (int) $_POST['quantity'],
            trim($_POST['notes'] ?? 'Admin stok güncellemesi'),
        ]);
        flash('success', 'Stok güncellendi.');
    } catch (Throwable $exception) {
        flash('danger', 'Stok güncellenemedi: ' . $exception->getMessage());
    }

    redirect('admin/stock.php');
}

$pageTitle = 'Stok Yönetimi';
$pageSubtitle = 'Depo bazında ürün stoklarını güncelleyin';
$stockRows = dbFetchAll('sp_ListStock');
$products = dbFetchAll('sp_ListProducts', ['']);
$warehouses = dbFetchAll('sp_ListWarehouses');

require_once __DIR__ . '/../includes/header.php';
?>
<div class="row g-3">
    <div class="col-lg-4">
        <div class="card">
            <div class="card-header"><h3 class="card-title">Stok Güncelle</h3></div>
            <div class="card-body">
                <form method="post">
                    <div class="mb-3">
                        <label class="form-label" for="product_id">Ürün</label>
                        <select id="product_id" class="form-select" name="product_id" required>
                            <?php foreach ($products as $product): ?>
                                <option value="<?= (int) $product['id'] ?>"><?= e($product['name']) ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="warehouse_id">Depo</label>
                        <select id="warehouse_id" class="form-select" name="warehouse_id" required>
                            <?php foreach ($warehouses as $warehouse): ?>
                                <option value="<?= (int) $warehouse['id'] ?>"><?= e($warehouse['name']) ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="quantity">Yeni Stok</label>
                        <input id="quantity" class="form-control" type="number" min="0" name="quantity" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="notes">Not</label>
                        <input id="notes" class="form-control" name="notes" value="Admin stok güncellemesi">
                    </div>
                    <button class="btn btn-primary w-100" type="submit"><i class="bi bi-arrow-repeat"></i> Güncelle</button>
                </form>
            </div>
        </div>
    </div>
    <div class="col-lg-8">
        <div class="card">
            <div class="card-header"><h3 class="card-title">Mevcut Stoklar</h3></div>
            <div class="card-body table-responsive p-0">
                <table class="table table-hover mb-0">
                    <thead><tr><th>Ürün</th><th>Depo</th><th>Stok</th><th>Son Güncelleme</th></tr></thead>
                    <tbody>
                    <?php foreach ($stockRows as $row): ?>
                        <tr>
                            <td><?= e($row['product_name']) ?></td>
                            <td><?= e($row['warehouse_name']) ?></td>
                            <td><span class="badge bg-<?= (int) $row['quantity'] <= 10 ? 'warning text-dark' : 'success' ?>"><?= (int) $row['quantity'] ?></span></td>
                            <td><?= e($row['last_updated']) ?></td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

