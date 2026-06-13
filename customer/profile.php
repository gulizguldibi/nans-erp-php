<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('customer');

$customerId = (int) currentUser()['customer_id'];
$profile = dbFetchOne('sp_GetCustomerProfile', [$customerId]);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $firstName = trim($_POST['first_name'] ?? '');
    $lastName = trim($_POST['last_name'] ?? '');
    $phone = trim($_POST['phone'] ?? '');
    $address = trim($_POST['address'] ?? '');

    try {
        dbExecute('sp_UpdateCustomerProfile', [$customerId, $firstName, $lastName, $phone, $address]);
        $_SESSION['user']['full_name'] = trim($firstName . ' ' . $lastName);
        flash('success', 'Profil güncellendi.');
        redirect('customer/profile.php');
    } catch (Throwable $exception) {
        flash('danger', 'Profil güncellenemedi: ' . $exception->getMessage());
    }
}

$profile = dbFetchOne('sp_GetCustomerProfile', [$customerId]);
$pageTitle = 'Profil';
$pageSubtitle = 'Müşteri bilgilerinizi güncelleyin';

require_once __DIR__ . '/../includes/header.php';
?>
<div class="nans-card p-4">
    <form method="post">
        <div class="row">
            <div class="col-md-6 mb-3">
                <label class="form-label" for="first_name">Ad</label>
                <input id="first_name" class="form-control" name="first_name" value="<?= e($profile['first_name'] ?? '') ?>" required>
            </div>
            <div class="col-md-6 mb-3">
                <label class="form-label" for="last_name">Soyad</label>
                <input id="last_name" class="form-control" name="last_name" value="<?= e($profile['last_name'] ?? '') ?>" required>
            </div>
        </div>
        <div class="mb-3">
            <label class="form-label" for="email">E-posta</label>
            <input id="email" class="form-control" value="<?= e($profile['email'] ?? '') ?>" disabled>
        </div>
        <div class="mb-3">
            <label class="form-label" for="phone">Telefon</label>
            <input id="phone" class="form-control" name="phone" value="<?= e($profile['phone'] ?? '') ?>">
        </div>
        <div class="mb-3">
            <label class="form-label" for="address">Adres</label>
            <textarea id="address" class="form-control" name="address" rows="3"><?= e($profile['address'] ?? '') ?></textarea>
        </div>
        <button class="btn btn-primary" type="submit"><i class="bi bi-check2"></i> Kaydet</button>
    </form>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>

