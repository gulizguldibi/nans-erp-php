<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

$productId = isset($_GET['id']) ? (int) $_GET['id'] : 0;
$editing = $productId > 0;
$product = $editing ? dbFetchOne('sp_GetProduct', [$productId]) : null;

if ($editing && !$product) {
    flash('danger', 'Ürün bulunamadı.');
    redirect('admin/products.php');
}

$form = [
    'brand_id' => $product['brand_id'] ?? '',
    'name' => $product['name'] ?? '',
    'price' => $product['price'] ?? '',
    'description' => $product['description'] ?? '',
    'active' => $product['active'] ?? 1,
];
$error = null;
$brands = dbFetchAll('sp_ListBrands');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $form = [
        'brand_id' => (int) ($_POST['brand_id'] ?? 0),
        'name' => trim($_POST['name'] ?? ''),
        'price' => (float) ($_POST['price'] ?? 0),
        'description' => trim($_POST['description'] ?? ''),
        'active' => isset($_POST['active']) ? 1 : 0,
    ];

    try {
        if ($editing) {
            dbExecute('sp_UpdateProduct', [
                $productId,
                $form['name'],
                $form['price'],
                $form['description'],
                $form['active'],
                1,
            ]);
            flash('success', 'Ürün güncellendi.');
        } else {
            dbFetchOne('sp_InsertProduct', [
                $form['brand_id'],
                $form['name'],
                $form['price'],
                $form['description'],
            ]);
            flash('success', 'Ürün eklendi.');
        }

        redirect('admin/products.php');
    } catch (Throwable $exception) {
        $error = 'Ürün kaydedilemedi: ' . $exception->getMessage();
    }
}

$pageTitle = $editing ? 'Ürün Düzenle' : 'Ürün Ekle';
$pageSubtitle = 'Ürün katalog bilgisini yönetin';

require_once __DIR__ . '/../includes/header.php';
?>
<div class="card">
    <div class="card-body">
        <?php if ($error): ?>
            <div class="alert alert-danger"><?= e($error) ?></div>
        <?php endif; ?>
        <form method="post">
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="name">Ürün Adı</label>
                    <input id="name" class="form-control" name="name" value="<?= e($form['name']) ?>" required>
                </div>
                <div class="col-md-3 mb-3">
                    <label class="form-label" for="brand_id">Marka</label>
                    <select id="brand_id" class="form-select" name="brand_id" required>
                        <option value="">Seçiniz</option>
                        <?php foreach ($brands as $brand): ?>
                            <option value="<?= (int) $brand['id'] ?>" <?= (int) $form['brand_id'] === (int) $brand['id'] ? 'selected' : '' ?>>
                                <?= e($brand['name']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="col-md-3 mb-3">
                    <label class="form-label" for="price">Fiyat</label>
                    <input id="price" class="form-control" type="number" step="0.01" min="0" name="price" value="<?= e((string) $form['price']) ?>" required>
                </div>
            </div>
            <div class="mb-3">
                <label class="form-label" for="description">Açıklama</label>
                <textarea id="description" class="form-control" name="description" rows="4"><?= e($form['description']) ?></textarea>
            </div>
            <div class="form-check form-switch mb-4">
                <input class="form-check-input" type="checkbox" role="switch" id="active" name="active" <?= (int) $form['active'] === 1 ? 'checked' : '' ?>>
                <label class="form-check-label" for="active">Aktif ürün</label>
            </div>
            <div class="d-flex gap-2">
                <button class="btn btn-primary" type="submit"><i class="bi bi-check2"></i> Kaydet</button>
                <a class="btn btn-outline-secondary" href="<?= url('admin/products.php') ?>">Vazgeç</a>
            </div>
        </form>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

