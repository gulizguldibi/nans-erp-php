<?php

require_once __DIR__ . '/includes/session.php';

if (isLoggedIn()) {
    redirect((currentUser()['role'] ?? '') === 'admin' ? 'admin/dashboard.php' : 'customer/index.php');
}

redirect('login.php');

