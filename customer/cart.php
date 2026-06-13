<?php

require_once __DIR__ . '/../includes/session.php';

checkRole('customer');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? 'update';

    if ($action === 'remove') {
        removeFromCart((int) $_POST['product_id']);
        flash('success', 'Ürün sepetten çıkarıldı.');
    } elseif ($action === 'clear') {
        clearCart();
        flash('success', 'Sepet temizlendi.');
    } else {
        $items = cartItems();
        foreach ($items as &$item) {
            $productId = (int) $item['product_id'];
            if (isset($_POST['qty'][$productId])) {
                $item['qty'] = max(1, (int) $_POST['qty'][$productId]);
            }
        }
        saveCart($items);
        flash('success', 'Sepet güncellendi.');
    }

    redirect('customer/cart.php');
}

$pageTitle = 'Sepet';
$pageSubtitle = 'Session içinde tutulan alışveriş sepetiniz';
$items = cartItems();

require_once __DIR__ . '/../includes/header.php';
?>
<div class="nans-card">
    <?php if ($items): ?>
        <form method="post">
            <div class="table-responsive">
                <table class="table mb-0">
                    <thead><tr><th>Ürün</th><th>Adet</th><th>Birim</th><th>Toplam</th><th></th></tr></thead>
                    <tbody>
                    <?php foreach ($items as $item): ?>
                        <tr>
                            <td class="fw-semibold"><?= e($item['name']) ?></td>
                            <td><input class="form-control qty-input" type="number" min="1" name="qty[<?= (int) $item['product_id'] ?>]" value="<?= (int) $item['qty'] ?>"></td>
                            <td><?= money($item['price']) ?></td>
                            <td><?= money($item['price'] * $item['qty']) ?></td>
                            <td class="text-end">
                                <button class="btn btn-sm btn-outline-danger" type="submit" name="action" value="remove" formaction="<?= url('customer/cart.php') ?>" onclick="this.form.product_id.value='<?= (int) $item['product_id'] ?>'">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                    <tfoot>
                    <tr><th colspan="3" class="text-end">Sepet Toplamı</th><th><?= money(cartTotal()) ?></th><th></th></tr>
                    </tfoot>
                </table>
            </div>
            <input type="hidden" name="product_id" value="">
            <div class="p-3 d-flex flex-column flex-md-row gap-2 justify-content-between">
                <div class="d-flex gap-2">
                    <button class="btn btn-outline-primary" type="submit" name="action" value="update"><i class="bi bi-arrow-repeat"></i> Güncelle</button>
                    <button class="btn btn-outline-secondary" type="submit" name="action" value="clear" data-confirm="Sepeti temizlemek istiyor musunuz?">Temizle</button>
                </div>
                <a class="btn btn-primary" href="<?= url('customer/checkout.php') ?>">Ödemeye Geç</a>
            </div>
        </form>
    <?php else: ?>
        <div class="p-4 text-center">
            <p class="text-muted">Sepetiniz boş.</p>
            <a class="btn btn-primary" href="<?= url('customer/index.php') ?>">Ürünlere Dön</a>
        </div>
    <?php endif; ?>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>
