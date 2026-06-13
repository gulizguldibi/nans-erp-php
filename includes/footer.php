<?php

$user = currentUser();
$isAdmin = ($user['role'] ?? null) === 'admin';
?>
<?php if ($isAdmin): ?>
            </div>
        </section>
    </main>
    <footer class="main-footer">
        <strong>NANS ERP</strong>
        <span class="text-muted ms-2">PHP session, PDO ve MySQL stored procedure MVP.</span>
    </footer>
</div>
<script src="https://cdn.jsdelivr.net/npm/jquery@3.7.1/dist/jquery.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/admin-lte@3.2/dist/js/adminlte.min.js"></script>
<?php else: ?>
    </div>
</main>
<footer class="customer-footer">
    <div class="container d-flex flex-column flex-md-row justify-content-between gap-2">
        <span class="fw-semibold">NANS Retail & E-Commerce Solutions</span>
        <span class="text-muted">Güvenli oturum, sepet ve sipariş takibi.</span>
    </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<?php endif; ?>
<script src="<?= url('assets/js/app.js') ?>"></script>
</body>
</html>

