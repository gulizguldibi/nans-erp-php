<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

$pageTitle = 'Dashboard';
$pageSubtitle = 'Satış, stok ve müşteri özetleri';

$stats = dbFetchOne('sp_DashboardStats') ?? [];
$lowStock = dbFetchAll('sp_DashboardLowStock');
$dailySales = dbFetchAll('sp_DashboardDailySales');

require_once __DIR__ . '/../includes/header.php';
?>
<div class="row g-3 mb-3">
    <div class="col-md-3">
        <div class="stat-tile">
            <span>Toplam Sipariş</span>
            <strong><?= (int) ($stats['total_orders'] ?? 0) ?></strong>
        </div>
    </div>
    <div class="col-md-3">
        <div class="stat-tile">
            <span>Aktif Müşteri</span>
            <strong><?= (int) ($stats['active_customers'] ?? 0) ?></strong>
        </div>
    </div>
    <div class="col-md-3">
        <div class="stat-tile">
            <span>Aktif Ürün</span>
            <strong><?= (int) ($stats['active_products'] ?? 0) ?></strong>
        </div>
    </div>
    <div class="col-md-3">
        <div class="stat-tile">
            <span>Toplam Ciro</span>
            <strong><?= money($stats['total_revenue'] ?? 0) ?></strong>
        </div>
    </div>
</div>

<div class="row g-3">
    <div class="col-lg-7">
        <div class="card">
            <div class="card-header">
                <h3 class="card-title">Günlük Satış Özeti</h3>
            </div>
            <div class="card-body table-responsive p-0">
                <table class="table table-hover mb-0">
                    <thead>
                    <tr>
                        <th>Tarih</th>
                        <th>Kanal</th>
                        <th>Sipariş</th>
                        <th>Adet</th>
                        <th>Ciro</th>
                    </tr>
                    </thead>
                    <tbody>
                    <?php foreach ($dailySales as $row): ?>
                        <tr>
                            <td><?= e($row['SalesDate']) ?></td>
                            <td><?= e($row['ChannelName']) ?></td>
                            <td><?= (int) $row['TotalOrder'] ?></td>
                            <td><?= (int) $row['TotalItemsSold'] ?></td>
                            <td><?= money($row['DailyRevenue']) ?></td>
                        </tr>
                    <?php endforeach; ?>
                    <?php if (!$dailySales): ?>
                        <tr><td colspan="5" class="text-muted">Henüz satış kaydı yok.</td></tr>
                    <?php endif; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <div class="col-lg-5">
        <div class="card">
            <div class="card-header">
                <h3 class="card-title">Düşük Stok Uyarıları</h3>
            </div>
            <div class="card-body">
                <?php foreach ($lowStock as $item): ?>
                    <div class="d-flex justify-content-between align-items-center border-bottom py-2">
                        <div>
                            <div class="fw-semibold"><?= e($item['ProductName']) ?></div>
                            <div class="small text-muted"><?= e($item['WareHouseName']) ?> · <?= e($item['BrandName']) ?></div>
                        </div>
                        <span class="badge bg-warning text-dark"><?= (int) $item['CurrentStock'] ?> adet</span>
                    </div>
                <?php endforeach; ?>
                <?php if (!$lowStock): ?>
                    <p class="text-muted mb-0">Düşük stok uyarısı yok.</p>
                <?php endif; ?>
            </div>
        </div>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>
