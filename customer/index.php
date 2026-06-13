<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('customer');

$search = trim($_GET['q'] ?? '');
$products = dbFetchAll('sp_ListProducts', [$search]);

$pageTitle = 'Ürünler';
$pageSubtitle = 'NANS kataloğundaki ürünleri inceleyin ve sepete ekleyin';

require_once __DIR__ . '/../includes/header.php';
?>
<form class="nans-card p-3 mb-4" method="get">
    <div class="row g-2">
        <div class="col-md-10">
            <input class="form-control" type="search" name="q" value="<?= e($search) ?>" placeholder="Ürün, marka veya kategori ara">
        </div>
        <div class="col-md-2">
            <button class="btn btn-primary w-100" type="submit"><i class="bi bi-search"></i> Ara</button>
        </div>
    </div>
</form>

<div class="row g-3">
    <?php foreach ($products as $product): ?>
        <?php if ((int) $product['active'] !== 1) { continue; } ?>
        <div class="col-md-6 col-lg-4">
            <article class="nans-card product-card">
                <?php if (!empty($product['image_url'])): ?>
                    <img class="w-100 product-img" src="<?= e($product['image_url']) ?>" alt="<?= e($product['name']) ?>">
                <?php else: ?>
                    <div class="product-media"><i class="bi bi-box-seam"></i></div>
                <?php endif; ?>
                <div class="p-3">
                    <div class="muted-label"><?= e($product['brand_name']) ?> · <?= e($product['category_name'] ?? 'Genel') ?></div>
                    <h2 class="h5 mb-2"><?= e($product['name']) ?></h2>
                    <p class="text-muted small product-description"><?= e($product['description'] ?? '') ?></p>
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="price"><?= money($product['price']) ?></span>
                        <a class="btn btn-primary" href="<?= url('customer/product_detail.php?id=' . (int) $product['id']) ?>">İncele</a>
                    </div>
                </div>
            </article>
        </div>
    <?php endforeach; ?>
    <?php if (!$products): ?>
        <div class="col-12"><p class="text-muted">Ürün bulunamadı.</p></div>
    <?php endif; ?>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>
