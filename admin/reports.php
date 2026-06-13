<?php

require_once __DIR__ . '/../includes/session.php';
require_once __DIR__ . '/../includes/db.php';

checkRole('admin');

$pageTitle = 'Raporlar';
$pageSubtitle = 'View ve function çıktılarıyla satış, stok ve müşteri analizi';

$dailySales = dbFetchAll('sp_ReportDailySales');
$lowStock = dbFetchAll('sp_ReportLowStock');
$spending = dbFetchAll('sp_ReportCustomerSpending');

require_once __DIR__ . '/../includes/header.php';
?>
<div class="row g-3">
    <div class="col-lg-6">
        <div class="card">
            <div class="card-header"><h3 class="card-title">Satış Özeti</h3></div>
            <div class="card-body table-responsive p-0">
                <table class="table mb-0">
                    <thead><tr><th>Tarih</th><th>Kanal</th><th>Sipariş</th><th>Ciro</th></tr></thead>
                    <tbody>
                    <?php foreach ($dailySales as $row): ?>
                        <tr><td><?= e($row['SalesDate']) ?></td><td><?= e($row['ChannelName']) ?></td><td><?= (int) $row['TotalOrder'] ?></td><td><?= money($row['DailyRevenue']) ?></td></tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <div class="col-lg-6">
        <div class="card">
            <div class="card-header"><h3 class="card-title">Müşteri Harcama Kartı</h3></div>
            <div class="card-body table-responsive p-0">
                <table class="table mb-0">
                    <thead><tr><th>Müşteri</th><th>Sipariş</th><th>Toplam</th><th>Son Sipariş</th></tr></thead>
                    <tbody>
                    <?php foreach ($spending as $row): ?>
                        <tr><td><?= e($row['CustomerName']) ?></td><td><?= (int) $row['OrderCount'] ?></td><td><?= money($row['TotalSpent']) ?></td><td><?= e($row['LastOrderDate'] ?? '-') ?></td></tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <div class="col-12">
        <div class="card">
            <div class="card-header"><h3 class="card-title">Düşük Stok Raporu</h3></div>
            <div class="card-body table-responsive p-0">
                <table class="table mb-0">
                    <thead><tr><th>Ürün</th><th>Marka</th><th>Depo</th><th>Stok</th><th>Durum</th></tr></thead>
                    <tbody>
                    <?php foreach ($lowStock as $row): ?>
                        <tr><td><?= e($row['ProductName']) ?></td><td><?= e($row['BrandName']) ?></td><td><?= e($row['WareHouseName']) ?></td><td><?= (int) $row['CurrentStock'] ?></td><td><?= e($row['StockStatus']) ?></td></tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
<?php require_once __DIR__ . '/../includes/footer.php'; ?>
