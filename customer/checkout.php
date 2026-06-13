<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('customer');

if (!cartItems()) {
    flash('warning', 'Ödeme için sepetinizde ürün olmalı.');
    redirect('customer/cart.php');
}

$paymentMethods = dbFetchAll('sp_ListPaymentMethods');
$error = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $method = $_POST['payment_method'] ?? 'Credit Card';
    $customerId = (int) currentUser()['customer_id'];

    try {
        db()->beginTransaction();

        $channel = dbFetchOne('sp_GetOnlineSalesChannel');
        $order = dbFetchOne('sp_InsertOrder', [$customerId, (int) $channel['id'], 'Pending']);
        $orderId = (int) $order['NewOrderID'];
        $shipmentWarehouseId = null;

        foreach (cartItems() as $item) {
            $warehouse = dbFetchOne('sp_FindWarehouseForProduct', [(int) $item['product_id'], (int) $item['qty']]);

            if (!$warehouse) {
                throw new RuntimeException($item['name'] . ' için yeterli stok yok.');
            }

            $shipmentWarehouseId ??= (int) $warehouse['id'];

            dbExecute('sp_AddOrderItem', [
                $orderId,
                (int) $item['product_id'],
                null,
                (int) $item['qty'],
                (float) $item['price'],
                (int) $warehouse['id'],
            ]);
        }

        dbExecute('sp_CreatePayment', [$orderId, $method, cartTotal()]);
        dbExecute('sp_CreateShipment', [$orderId, $shipmentWarehouseId]);

        db()->commit();
        clearCart();
        redirect('customer/order_success.php?id=' . $orderId);
    } catch (Throwable $exception) {
        if (db()->inTransaction()) {
            db()->rollBack();
        }
        $error = 'Sipariş oluşturulamadı: ' . $exception->getMessage();
    }
}

$pageTitle = 'Ödeme';
$pageSubtitle = 'Ödeme simülasyonu ile siparişi tamamlayın';

require_once __DIR__ . '/../includes/header.php';
?>
<div class="row g-3">
    <div class="col-lg-7">
        <div class="nans-card p-4">
            <?php if ($error): ?>
                <div class="alert alert-danger"><?= e($error) ?></div>
            <?php endif; ?>
            <form method="post">
                <div class="mb-3">
                    <label class="form-label" for="payment_method">Ödeme Yöntemi</label>
                    <select id="payment_method" class="form-select" name="payment_method">
                        <?php foreach ($paymentMethods as $method): ?>
                            <option value="<?= e($method['name']) ?>"><?= e($method['name']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <button class="btn btn-primary" type="submit"><i class="bi bi-credit-card"></i> Siparişi Onayla</button>
            </form>
        </div>
    </div>
    <div class="col-lg-5">
        <div class="nans-card p-4">
            <h2 class="h5">Sipariş Özeti</h2>
            <?php foreach (cartItems() as $item): ?>
                <div class="d-flex justify-content-between border-bottom py-2">
                    <span><?= e($item['name']) ?> × <?= (int) $item['qty'] ?></span>
                    <strong><?= money($item['price'] * $item['qty']) ?></strong>
                </div>
            <?php endforeach; ?>
            <div class="d-flex justify-content-between pt-3 fs-5">
                <span>Toplam</span>
                <strong><?= money(cartTotal()) ?></strong>
            </div>
        </div>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>
