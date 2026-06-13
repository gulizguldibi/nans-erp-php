<?php

require_once __DIR__ . '/includes/session.php';

logoutUser();
session_start();
flash('success', 'Güvenli çıkış yapıldı.');
redirect('login.php');

