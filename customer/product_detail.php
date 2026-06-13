<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('customer');

$productId = (int) ($_GET['id'] ?? 0);
$product = dbFetchOne('sp_GetProduct', [$productId]);

if (!$product || (int) $product['active'] !== 1) {
    flash('danger', 'Ürün bulunamadı.');
    redirect('customer/index.php');
}

$variants = dbFetchAll('sp_ListProductVariants', [$productId]);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    addToCart([
        'id' => $product['id'],
        'name' => $product['name'],
        'price' => $product['price'],
    ], (int) ($_POST['qty'] ?? 1));
    flash('success', 'Ürün sepete eklendi.');
    redirect('customer/cart.php');
}

$pageTitle = $product['name'];
$pageSubtitle = $product['brand_name'] . ' · ' . ($product['category_name'] ?? 'Genel');

require_once __DIR__ . '/../includes/header.php';
?>
<div class="row g-4 align-items-start">
    <div class="col-lg-6">
        <div class="nans-card overflow-hidden">
            <?php if (!empty($product['image_url'])): ?>
                <img class="w-100 detail-img" src="<?= e($product['image_url']) ?>" alt="<?= e($product['name']) ?>">
            <?php else: ?>
                <div class="product-media detail-placeholder"><i class="bi bi-box-seam"></i></div>
            <?php endif; ?>
        </div>
    </div>
    <div class="col-lg-6">
        <div class="nans-card p-4">
            <div class="muted-label mb-2">Stok: <?= (int) $product['stock'] ?> adet</div>
            <h2 class="h3"><?= e($product['name']) ?></h2>
            <p class="text-muted"><?= e($product['description'] ?? '') ?></p>
            <div class="price fs-3 mb-4"><?= money($product['price']) ?></div>

            <?php if ($variants): ?>
                <div class="mb-3">
                    <label class="form-label">Varyantlar</label>
                    <div class="d-flex flex-wrap gap-2">
                        <?php foreach ($variants as $variant): ?>
                            <span class="badge text-bg-light border"><?= e($variant['name']) ?> <?= (float) $variant['additional_price'] > 0 ? '+ ' . money($variant['additional_price']) : '' ?></span>
                        <?php endforeach; ?>
                    </div>
                </div>
            <?php endif; ?>

            <form method="post" class="d-flex gap-2">
                <input class="form-control qty-input" type="number" min="1" max="<?= max(1, (int) $product['stock']) ?>" name="qty" value="1" <?= (int) $product['stock'] <= 0 ? 'disabled' : '' ?>>
                <button class="btn btn-primary" type="submit" <?= (int) $product['stock'] <= 0 ? 'disabled' : '' ?>>
                    <i class="bi bi-bag-plus"></i> Sepete Ekle
                </button>
            </form>
        </div>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>
