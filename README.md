# NANS ERP - PHP and MySQL

NANS ERP is a PHP/MySQL enterprise resource planning prototype built for retail and e-commerce workflows. The project combines a role-based web application with a relational database that includes sample data, views, stored procedures, functions, and triggers.

## Highlights

- Admin and customer authentication
- Session-based role control
- Admin dashboard for products, orders, customers, stock, and reports
- Customer catalog, product detail, cart, checkout, and order tracking pages
- MySQL database script with tables, relationships, seed data, views, procedures, functions, and triggers
- Reporting pages powered by database views and stored procedures
- XAMPP-friendly local setup

## Tech Stack

- PHP
- MySQL / MariaDB
- PDO
- Bootstrap 5
- AdminLTE
- HTML, CSS, JavaScript

## Project Structure

```text
admin/       Admin dashboard and management pages
assets/      CSS and JavaScript files
config/      Application and database configuration
customer/    Customer storefront and account pages
database/    MySQL database setup script
includes/    Shared layout, session, database, and helper files
```

## Local Setup

1. Copy this folder into your XAMPP `htdocs` directory.
2. Start Apache and MySQL from XAMPP.
3. Open `http://localhost/phpmyadmin`.
4. Import `database/nans_erp_mysql.sql`.
5. Open the application:

```text
http://localhost/nans-erp-php
```

The default database settings are stored in `config/config.php` and can also be overridden with environment variables.

## Demo Accounts

All demo accounts use this password:

```text
password
```

Admin account:

```text
admin@nans.com
```

Customer accounts:

```text
guliz@nans.com
ayse@nans.com
```

## Database Notes

The original ERP database model was adapted for MySQL compatibility. The final script preserves the NANS ERP domain structure while converting SQL Server/T-SQL features into MySQL-friendly syntax such as `AUTO_INCREMENT`, MySQL date functions, `SIGNAL SQLSTATE`, and `DELIMITER`-based routines.

## Portfolio Note

This project demonstrates full-stack database-backed application development: schema design, SQL routines, role-based PHP pages, CRUD workflows, reporting, and a local deployment flow.
