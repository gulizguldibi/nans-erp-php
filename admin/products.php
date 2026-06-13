<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

$pageTitle = 'Ürün Yönetimi';
$pageSubtitle = 'Ürünleri listeleyin, ekleyin ve güncelleyin';
$pageAction = '<a class="btn btn-primary" href="' . e(url('admin/products_form.php')) . '"><i class="bi bi-plus-lg"></i> Ürün Ekle</a>';

$search = trim($_GET['q'] ?? '');
$products = dbFetchAll('sp_ListProducts', [$search]);

require_once __DIR__ . '/../includes/header.php';
?>
<div class="card">
    <div class="card-header">
        <form class="row g-2" method="get">
            <div class="col-md-10">
                <input class="form-control" type="search" name="q" value="<?= e($search) ?>" placeholder="Ürün, marka veya kategori ara">
            </div>
            <div class="col-md-2">
                <button class="btn btn-outline-primary w-100" type="submit"><i class="bi bi-search"></i> Ara</button>
            </div>
        </form>
    </div>
    <div class="card-body table-responsive p-0">
        <table class="table table-hover mb-0">
            <thead>
            <tr>
                <th>Ürün</th>
                <th>Marka</th>
                <th>Kategori</th>
                <th>Stok</th>
                <th>Fiyat</th>
                <th>Durum</th>
                <th></th>
            </tr>
            </thead>
            <tbody>
            <?php foreach ($products as $product): ?>
                <tr>
                    <td class="fw-semibold"><?= e($product['name']) ?></td>
                    <td><?= e($product['brand_name']) ?></td>
                    <td><?= e($product['category_name'] ?? '-') ?></td>
                    <td><?= (int) $product['stock'] ?></td>
                    <td><?= money($product['price']) ?></td>
                    <td>
                        <span class="badge bg-<?= (int) $product['active'] === 1 ? 'success' : 'secondary' ?>">
                            <?= (int) $product['active'] === 1 ? 'Aktif' : 'Pasif' ?>
                        </span>
                    </td>
                    <td class="text-end">
                        <a class="btn btn-sm btn-outline-primary" href="<?= url('admin/products_form.php?id=' . (int) $product['id']) ?>">
                            <i class="bi bi-pencil"></i>
                        </a>
                    </td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$products): ?>
                <tr><td colspan="7" class="text-muted">Ürün bulunamadı.</td></tr>
            <?php endif; ?>
            </tbody>
        </table>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

