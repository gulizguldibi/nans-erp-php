CREATE DATABASE IF NOT EXISTS nans_erp
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_turkish_ci;

USE nans_erp;

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TRIGGER IF EXISTS trg_Products_After_Insert;
DROP TRIGGER IF EXISTS trg_Products_InsteadOfDelete;
DROP TRIGGER IF EXISTS trg_Products_AfterUpdate;

DROP VIEW IF EXISTS vw_Order_Details_Inner;
DROP VIEW IF EXISTS vw_ProductsWithPromottions;
DROP VIEW IF EXISTS vw_WarehouseInventory_Right;
DROP VIEW IF EXISTS vw_CustomersOrders_Full;
DROP VIEW IF EXISTS vw_DailySales_Summary;
DROP VIEW IF EXISTS vw_LowStockAlert;
DROP VIEW IF EXISTS vw_CustomerSpendingCard;

DROP TABLE IF EXISTS Products_Backup;
DROP TABLE IF EXISTS CustomerFeedback;
DROP TABLE IF EXISTS ShipmentTracking;
DROP TABLE IF EXISTS Shipments;
DROP TABLE IF EXISTS StockMovements;
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS ReturnItems;
DROP TABLE IF EXISTS `Returns`;
DROP TABLE IF EXISTS PaymentDetails;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS OrderCoupons;
DROP TABLE IF EXISTS OrderItems;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS PaymentMethods;
DROP TABLE IF EXISTS CustomerAddresses;
DROP TABLE IF EXISTS CustomerPhones;
DROP TABLE IF EXISTS CustomersEmails;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS ProductPromotions;
DROP TABLE IF EXISTS Coupons;
DROP TABLE IF EXISTS Promotions;
DROP TABLE IF EXISTS SuppliersEmails;
DROP TABLE IF EXISTS SuppliersPhones;
DROP TABLE IF EXISTS SupplierAddress;
DROP TABLE IF EXISTS Suppliers;
DROP TABLE IF EXISTS ProductImages;
DROP TABLE IF EXISTS ProductVariants;
DROP TABLE IF EXISTS ProductAttributeValues;
DROP TABLE IF EXISTS ProductAttributes;
DROP TABLE IF EXISTS ProductCategories;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Categories;
DROP TABLE IF EXISTS BrandCountries;
DROP TABLE IF EXISTS BrandSupport;
DROP TABLE IF EXISTS Brands;
DROP TABLE IF EXISTS WareHouses;
DROP TABLE IF EXISTS ShipmentCompaniesPhones;
DROP TABLE IF EXISTS ShipmentCompaniesEmails;
DROP TABLE IF EXISTS ShipmentCompanies;
DROP TABLE IF EXISTS SalesChannels;
DROP TABLE IF EXISTS Cities;
DROP TABLE IF EXISTS Countries;
DROP TABLE IF EXISTS UserRoles;
DROP TABLE IF EXISTS Roles;
DROP TABLE IF EXISTS UserPhones;
DROP TABLE IF EXISTS UserEmails;
DROP TABLE IF EXISTS Users;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE Users (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    UserName VARCHAR(100) NOT NULL UNIQUE,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    PassWordHash VARCHAR(500) NOT NULL,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    IsActive TINYINT(1) DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE UserEmails (
    UserEmailID INT AUTO_INCREMENT PRIMARY KEY,
    UserID INT NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
) ENGINE=InnoDB;

CREATE TABLE UserPhones (
    UserPhoneID INT AUTO_INCREMENT PRIMARY KEY,
    UserID INT NOT NULL,
    Phone VARCHAR(50) NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
) ENGINE=InnoDB;

CREATE TABLE Roles (
    RoleID INT AUTO_INCREMENT PRIMARY KEY,
    RoleName VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE UserRoles (
    UserRoleID INT AUTO_INCREMENT PRIMARY KEY,
    UserID INT NOT NULL,
    RoleID INT NOT NULL,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
) ENGINE=InnoDB;

CREATE TABLE Countries (
    CountryID INT AUTO_INCREMENT PRIMARY KEY,
    CountryName VARCHAR(100) NOT NULL,
    ISOCode VARCHAR(10),
    Region VARCHAR(50)
) ENGINE=InnoDB;

CREATE TABLE Cities (
    CityID INT AUTO_INCREMENT PRIMARY KEY,
    CityName VARCHAR(50) NOT NULL,
    CountryID INT NOT NULL,
    FOREIGN KEY (CountryID) REFERENCES Countries(CountryID)
) ENGINE=InnoDB;

CREATE TABLE SalesChannels (
    SalesChannelID INT AUTO_INCREMENT PRIMARY KEY,
    ChannelName VARCHAR(100) NOT NULL,
    ChannelType VARCHAR(50) NOT NULL,
    IsOnline TINYINT(1) DEFAULT 1,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE ShipmentCompanies (
    ShipmentCompanyID INT AUTO_INCREMENT PRIMARY KEY,
    CompanyName VARCHAR(150) NOT NULL,
    CountryID INT,
    IsActive TINYINT(1) DEFAULT 1,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (CountryID) REFERENCES Countries(CountryID)
) ENGINE=InnoDB;

CREATE TABLE ShipmentCompaniesEmails (
    ShipmentCompanyEmailID INT AUTO_INCREMENT PRIMARY KEY,
    ShipmentCompanyID INT NOT NULL,
    Email VARCHAR(100) NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (ShipmentCompanyID) REFERENCES ShipmentCompanies(ShipmentCompanyID)
) ENGINE=InnoDB;

CREATE TABLE ShipmentCompaniesPhones (
    ShipmentCompanyPhoneID INT AUTO_INCREMENT PRIMARY KEY,
    ShipmentCompanyID INT NOT NULL,
    Phone VARCHAR(50) NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (ShipmentCompanyID) REFERENCES ShipmentCompanies(ShipmentCompanyID)
) ENGINE=InnoDB;

CREATE TABLE WareHouses (
    WareHouseID INT AUTO_INCREMENT PRIMARY KEY,
    WareHouseName VARCHAR(150) NOT NULL,
    CityID INT NOT NULL,
    IsMain TINYINT(1) DEFAULT 0,
    Notes VARCHAR(200),
    FOREIGN KEY (CityID) REFERENCES Cities(CityID)
) ENGINE=InnoDB;

CREATE TABLE Brands (
    BrandID INT AUTO_INCREMENT PRIMARY KEY,
    BrandName VARCHAR(100) NOT NULL UNIQUE,
    CityID INT NOT NULL,
    Website VARCHAR(100),
    LogoURL VARCHAR(200),
    Description VARCHAR(300),
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    UpdateDate DATETIME,
    IsActive TINYINT(1) DEFAULT 1,
    CreatedBy INT NOT NULL,
    FOREIGN KEY (CityID) REFERENCES Cities(CityID),
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserID)
) ENGINE=InnoDB;

CREATE TABLE BrandSupport (
    BrandSupportID INT AUTO_INCREMENT PRIMARY KEY,
    BrandID INT NOT NULL,
    SupportEmail VARCHAR(100) NOT NULL,
    SupportPhone VARCHAR(20) NOT NULL,
    Notes VARCHAR(200),
    FOREIGN KEY (BrandID) REFERENCES Brands(BrandID)
) ENGINE=InnoDB;

CREATE TABLE BrandCountries (
    BrandID INT NOT NULL,
    CountryID INT NOT NULL,
    PRIMARY KEY (BrandID, CountryID),
    FOREIGN KEY (BrandID) REFERENCES Brands(BrandID),
    FOREIGN KEY (CountryID) REFERENCES Countries(CountryID)
) ENGINE=InnoDB;

CREATE TABLE Categories (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Products (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    BrandID INT NOT NULL,
    ProductName VARCHAR(150) NOT NULL,
    BasePrice DECIMAL(10,2) NOT NULL,
    Description TEXT,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    UpdateDate DATETIME,
    IsActive TINYINT(1) DEFAULT 1,
    CHECK (BasePrice >= 0),
    FOREIGN KEY (BrandID) REFERENCES Brands(BrandID)
) ENGINE=InnoDB;

CREATE TABLE ProductCategories (
    ProductID INT NOT NULL,
    CategoryID INT NOT NULL,
    PRIMARY KEY (ProductID, CategoryID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
) ENGINE=InnoDB;

CREATE TABLE ProductAttributes (
    AttributeID INT AUTO_INCREMENT PRIMARY KEY,
    AttributeName VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE ProductAttributeValues (
    ProductAttributeValueID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    AttributeID INT NOT NULL,
    `Value` VARCHAR(100) NOT NULL,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (AttributeID) REFERENCES ProductAttributes(AttributeID)
) ENGINE=InnoDB;

CREATE TABLE ProductVariants (
    VariantID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    VariantName VARCHAR(100) NOT NULL,
    SKU VARCHAR(50) NOT NULL UNIQUE,
    AdditionalPrice DECIMAL(10,2) DEFAULT 0,
    CHECK (AdditionalPrice >= 0),
    CHECK (CHAR_LENGTH(TRIM(VariantName)) > 0),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
) ENGINE=InnoDB;

CREATE TABLE ProductImages (
    ImageID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    ImageURL VARCHAR(300) NOT NULL,
    IsMain TINYINT(1) DEFAULT 0,
    AltText VARCHAR(150),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
) ENGINE=InnoDB;

CREATE TABLE Suppliers (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierName VARCHAR(150) NOT NULL UNIQUE,
    ContactName VARCHAR(100),
    IsActive TINYINT(1) DEFAULT 1,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE SupplierAddress (
    SupplierAddressID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    Address VARCHAR(200) NOT NULL,
    CityID INT NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    FOREIGN KEY (CityID) REFERENCES Cities(CityID)
) ENGINE=InnoDB;

CREATE TABLE SuppliersPhones (
    SupplierPhoneID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
) ENGINE=InnoDB;

CREATE TABLE SuppliersEmails (
    SupplierEmailID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    Email VARCHAR(100) NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
) ENGINE=InnoDB;

CREATE TABLE Promotions (
    PromotionID INT AUTO_INCREMENT PRIMARY KEY,
    PromotionName VARCHAR(150) NOT NULL,
    Description VARCHAR(150),
    StartDate DATETIME,
    EndDate DATETIME,
    DiscountRate DECIMAL(5,2),
    IsActive TINYINT(1) DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE Coupons (
    CouponID INT AUTO_INCREMENT PRIMARY KEY,
    CouponCode VARCHAR(50) NOT NULL UNIQUE,
    PromotionID INT,
    MaxUsageCount INT,
    ExpirationDate DATETIME,
    IsActive TINYINT(1) DEFAULT 1,
    FOREIGN KEY (PromotionID) REFERENCES Promotions(PromotionID)
) ENGINE=InnoDB;

CREATE TABLE ProductPromotions (
    ProductPromotionID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    PromotionID INT NOT NULL,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (PromotionID) REFERENCES Promotions(PromotionID)
) ENGINE=InnoDB;

CREATE TABLE Customers (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    IsActive TINYINT(1) DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE CustomersEmails (
    CustomerEmailID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
) ENGINE=InnoDB;

CREATE TABLE CustomerPhones (
    CustomerPhoneID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
) ENGINE=InnoDB;

CREATE TABLE CustomerAddresses (
    CustomerAddressID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    Address VARCHAR(200) NOT NULL,
    CityID INT NOT NULL,
    IsPrimary TINYINT(1) DEFAULT 0,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (CityID) REFERENCES Cities(CityID)
) ENGINE=InnoDB;

CREATE TABLE PaymentMethods (
    PaymentMethodID INT AUTO_INCREMENT PRIMARY KEY,
    MethodName VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Orders (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    SalesChannelID INT NOT NULL,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(50) DEFAULT 'Pending',
    CreatedBy INT,
    CHECK (Status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (SalesChannelID) REFERENCES SalesChannels(SalesChannelID),
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserID)
) ENGINE=InnoDB;

CREATE TABLE OrderItems (
    OrderItemID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    VariantID INT,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    CHECK (Quantity > 0),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (VariantID) REFERENCES ProductVariants(VariantID)
) ENGINE=InnoDB;

CREATE TABLE OrderCoupons (
    OrderCouponID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    CouponID INT NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (CouponID) REFERENCES Coupons(CouponID)
) ENGINE=InnoDB;

CREATE TABLE Payments (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    PaymentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Notes VARCHAR(200),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
) ENGINE=InnoDB;

CREATE TABLE PaymentDetails (
    PaymentDetailID INT AUTO_INCREMENT PRIMARY KEY,
    PaymentID INT NOT NULL,
    PaymentMethodID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (PaymentID) REFERENCES Payments(PaymentID),
    FOREIGN KEY (PaymentMethodID) REFERENCES PaymentMethods(PaymentMethodID)
) ENGINE=InnoDB;

CREATE TABLE `Returns` (
    ReturnID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    ReturnDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(50),
    CHECK (Status IN ('Pending', 'Approved', 'Rejected', 'Completed')),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
) ENGINE=InnoDB;

CREATE TABLE ReturnItems (
    ReturnItemID INT AUTO_INCREMENT PRIMARY KEY,
    ReturnID INT NOT NULL,
    OrderItemID INT NOT NULL,
    ReturnedQuantity INT NOT NULL,
    RefundAmount DECIMAL(10,2),
    `Condition` VARCHAR(50),
    Notes VARCHAR(200),
    FOREIGN KEY (ReturnID) REFERENCES `Returns`(ReturnID),
    FOREIGN KEY (OrderItemID) REFERENCES OrderItems(OrderItemID)
) ENGINE=InnoDB;

CREATE TABLE Inventory (
    InventoryID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    WareHouseID INT NOT NULL,
    Quantity INT NOT NULL,
    LastUpdated DATETIME DEFAULT CURRENT_TIMESTAMP,
    CHECK (Quantity >= 0),
    UNIQUE KEY uq_inventory_product_warehouse (ProductID, WareHouseID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (WareHouseID) REFERENCES WareHouses(WareHouseID)
) ENGINE=InnoDB;

CREATE TABLE StockMovements (
    StockMovementID INT AUTO_INCREMENT PRIMARY KEY,
    InventoryID INT NOT NULL,
    MovementType VARCHAR(50) NOT NULL,
    Quantity INT NOT NULL,
    MovementDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Notes VARCHAR(200),
    FOREIGN KEY (InventoryID) REFERENCES Inventory(InventoryID)
) ENGINE=InnoDB;

CREATE TABLE Shipments (
    ShipmentID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    ShipmentCompanyID INT NOT NULL,
    WareHouseID INT,
    ShippedDate DATETIME,
    DeliveredDate DATETIME,
    TrackingNumber VARCHAR(100),
    Status VARCHAR(50),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ShipmentCompanyID) REFERENCES ShipmentCompanies(ShipmentCompanyID),
    FOREIGN KEY (WareHouseID) REFERENCES WareHouses(WareHouseID)
) ENGINE=InnoDB;

CREATE TABLE ShipmentTracking (
    ShipmentTrackingID INT AUTO_INCREMENT PRIMARY KEY,
    ShipmentID INT NOT NULL,
    Status VARCHAR(50),
    UpdateDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Notes VARCHAR(200),
    FOREIGN KEY (ShipmentID) REFERENCES Shipments(ShipmentID)
) ENGINE=InnoDB;

CREATE TABLE CustomerFeedback (
    FeedbackID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderItemID INT,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    Comment VARCHAR(300),
    FeedbackDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    IsVisible TINYINT(1) DEFAULT 1,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (OrderItemID) REFERENCES OrderItems(OrderItemID)
) ENGINE=InnoDB;

CREATE TABLE Products_Backup (
    BackupID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    BrandID INT NOT NULL,
    ProductName VARCHAR(200) NOT NULL,
    BasePrice DECIMAL(18,2) NOT NULL,
    Description TEXT,
    CreatedDate DATETIME,
    UpdateDate DATETIME,
    IsActive TINYINT(1),
    BackupDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    BackupUser VARCHAR(256) NOT NULL,
    IsDeleted TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB;

INSERT INTO Roles (RoleName) VALUES
('Admin'), ('Manager'), ('User'), ('Support'), ('Guest');

INSERT INTO Users (UserName, FirstName, LastName, PassWordHash) VALUES
('gulizadmin', 'Güliz', 'Güldibi', '$2y$10$hLm68yvKebAFUX4qU8CO3ud6L9/JOBjTf0NDqUWlPNlMie/Jyzoai'),
('mehmetk', 'Mehmet', 'Kaya', '$2y$10$hLm68yvKebAFUX4qU8CO3ud6L9/JOBjTf0NDqUWlPNlMie/Jyzoai'),
('aysed', 'Ayşe', 'Demir', '$2y$10$hLm68yvKebAFUX4qU8CO3ud6L9/JOBjTf0NDqUWlPNlMie/Jyzoai'),
('gulizg', 'Güliz', 'Güldibi', '$2y$10$hLm68yvKebAFUX4qU8CO3ud6L9/JOBjTf0NDqUWlPNlMie/Jyzoai'),
('alic', 'Ali', 'Çelik', '$2y$10$hLm68yvKebAFUX4qU8CO3ud6L9/JOBjTf0NDqUWlPNlMie/Jyzoai');

INSERT INTO UserEmails (UserID, Email, IsPrimary)
SELECT UserID, 'admin@nans.com', 1 FROM Users WHERE UserName = 'gulizadmin' UNION ALL
SELECT UserID, 'manager@nans.com', 1 FROM Users WHERE UserName = 'mehmetk' UNION ALL
SELECT UserID, 'ayse@nans.com', 1 FROM Users WHERE UserName = 'aysed' UNION ALL
SELECT UserID, 'guliz@nans.com', 1 FROM Users WHERE UserName = 'gulizg' UNION ALL
SELECT UserID, 'guest@nans.com', 1 FROM Users WHERE UserName = 'alic';

INSERT INTO UserRoles (UserID, RoleID)
SELECT u.UserID, r.RoleID FROM Users u JOIN Roles r ON r.RoleName = 'Admin' WHERE u.UserName = 'gulizadmin' UNION ALL
SELECT u.UserID, r.RoleID FROM Users u JOIN Roles r ON r.RoleName = 'Manager' WHERE u.UserName = 'mehmetk' UNION ALL
SELECT u.UserID, r.RoleID FROM Users u JOIN Roles r ON r.RoleName = 'User' WHERE u.UserName = 'aysed' UNION ALL
SELECT u.UserID, r.RoleID FROM Users u JOIN Roles r ON r.RoleName = 'User' WHERE u.UserName = 'gulizg' UNION ALL
SELECT u.UserID, r.RoleID FROM Users u JOIN Roles r ON r.RoleName = 'Guest' WHERE u.UserName = 'alic';

INSERT INTO Countries (CountryName, ISOCode, Region) VALUES
('Turkey', 'TR', 'Europe'),
('Germany', 'DE', 'Europe'),
('USA', 'US', 'North America'),
('France', 'FR', 'Europe'),
('Italy', 'IT', 'Europe');

INSERT INTO Cities (CityName, CountryID)
SELECT 'Istanbul', CountryID FROM Countries WHERE CountryName = 'Turkey' UNION ALL
SELECT 'Berlin', CountryID FROM Countries WHERE CountryName = 'Germany' UNION ALL
SELECT 'New York', CountryID FROM Countries WHERE CountryName = 'USA' UNION ALL
SELECT 'Paris', CountryID FROM Countries WHERE CountryName = 'France' UNION ALL
SELECT 'Rome', CountryID FROM Countries WHERE CountryName = 'Italy';

INSERT INTO SalesChannels (ChannelName, ChannelType, IsOnline) VALUES
('Online Store', 'Online', 1),
('Retail Store', 'Offline', 0),
('Mobile App', 'Online', 1),
('Marketplace', 'Online', 1),
('Direct Sales', 'Offline', 0);

INSERT INTO ShipmentCompanies (CompanyName, CountryID)
SELECT 'DHL', CountryID FROM Countries WHERE CountryName = 'Germany' UNION ALL
SELECT 'UPS', CountryID FROM Countries WHERE CountryName = 'USA' UNION ALL
SELECT 'FedEx', CountryID FROM Countries WHERE CountryName = 'USA' UNION ALL
SELECT 'Aras Kargo', CountryID FROM Countries WHERE CountryName = 'Turkey' UNION ALL
SELECT 'MNG Kargo', CountryID FROM Countries WHERE CountryName = 'Turkey';

INSERT INTO WareHouses (WareHouseName, CityID, IsMain, Notes)
SELECT 'Main Warehouse', CityID, 1, 'Primary warehouse for Istanbul' FROM Cities WHERE CityName = 'Istanbul' UNION ALL
SELECT 'Berlin Warehouse', CityID, 0, 'Secondary warehouse for Berlin' FROM Cities WHERE CityName = 'Berlin';

INSERT INTO Categories (CategoryName) VALUES
('Electronics'), ('Clothing'), ('Books'), ('Toys'), ('Home');

INSERT INTO PaymentMethods (MethodName) VALUES
('Credit Card'), ('Debit Card'), ('PayPal'), ('Bank Transfer'), ('Cash on Delivery');

INSERT INTO Brands (BrandName, CityID, CreatedBy)
SELECT 'Apple', c.CityID, u.UserID FROM Cities c JOIN Users u ON u.UserName = 'gulizadmin' WHERE c.CityName = 'New York' UNION ALL
SELECT 'Samsung', c.CityID, u.UserID FROM Cities c JOIN Users u ON u.UserName = 'mehmetk' WHERE c.CityName = 'Istanbul' UNION ALL
SELECT 'Nike', c.CityID, u.UserID FROM Cities c JOIN Users u ON u.UserName = 'gulizadmin' WHERE c.CityName = 'Berlin' UNION ALL
SELECT 'Adidas', c.CityID, u.UserID FROM Cities c JOIN Users u ON u.UserName = 'mehmetk' WHERE c.CityName = 'Paris' UNION ALL
SELECT 'Sony', c.CityID, u.UserID FROM Cities c JOIN Users u ON u.UserName = 'gulizadmin' WHERE c.CityName = 'Rome';

INSERT INTO Suppliers (SupplierName, ContactName) VALUES
('Tech Supply', 'John Doe'),
('Clothing Co', 'Jane Smith'),
('Book World', 'Robert Brown'),
('Toy House', 'Emily White'),
('Home Goods', 'Michael Green');

INSERT INTO Promotions (PromotionName, Description, StartDate, EndDate, DiscountRate, IsActive) VALUES
('Black Friday', 'Selected electronics discount', DATE_SUB(CURRENT_DATE, INTERVAL 10 DAY), DATE_ADD(CURRENT_DATE, INTERVAL 20 DAY), 10.00, 1),
('Summer Sale', 'Seasonal customer campaign', DATE_SUB(CURRENT_DATE, INTERVAL 5 DAY), DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY), 5.00, 1);

INSERT INTO Products (BrandID, ProductName, BasePrice, Description)
SELECT BrandID, 'iPhone 14', 1200.00, '128GB smartphone with premium camera system' FROM Brands WHERE BrandName = 'Apple' UNION ALL
SELECT BrandID, 'Galaxy S23', 1000.00, 'Android flagship smartphone' FROM Brands WHERE BrandName = 'Samsung' UNION ALL
SELECT BrandID, 'Air Max 2023', 200.00, 'Daily running sneaker' FROM Brands WHERE BrandName = 'Nike' UNION ALL
SELECT BrandID, 'Ultraboost 22', 180.00, 'Responsive running shoe' FROM Brands WHERE BrandName = 'Adidas' UNION ALL
SELECT BrandID, 'PlayStation 5', 500.00, 'Next generation game console' FROM Brands WHERE BrandName = 'Sony';

INSERT INTO ProductVariants (ProductID, VariantName, SKU, AdditionalPrice)
SELECT ProductID, '128GB', 'SKU-AP-128', 0 FROM Products WHERE ProductName = 'iPhone 14' UNION ALL
SELECT ProductID, '256GB', 'SKU-AP-256', 100 FROM Products WHERE ProductName = 'iPhone 14' UNION ALL
SELECT ProductID, 'Black', 'SKU-SG-BL', 0 FROM Products WHERE ProductName = 'Galaxy S23' UNION ALL
SELECT ProductID, 'White', 'SKU-SG-WH', 0 FROM Products WHERE ProductName = 'Galaxy S23' UNION ALL
SELECT ProductID, 'Size 42', 'SKU-NK-42', 0 FROM Products WHERE ProductName = 'Air Max 2023';

INSERT INTO ProductAttributes (AttributeName) VALUES
('Color'), ('Size'), ('Memory'), ('Weight'), ('Material');

INSERT INTO ProductAttributeValues (ProductID, AttributeID, `Value`)
SELECT p.ProductID, a.AttributeID, 'Red' FROM Products p JOIN ProductAttributes a ON a.AttributeName = 'Color' WHERE p.ProductName = 'iPhone 14' UNION ALL
SELECT p.ProductID, a.AttributeID, '128GB' FROM Products p JOIN ProductAttributes a ON a.AttributeName = 'Memory' WHERE p.ProductName = 'iPhone 14';

INSERT INTO ProductCategories (ProductID, CategoryID)
SELECT p.ProductID, c.CategoryID FROM Products p JOIN Categories c ON c.CategoryName = 'Electronics' WHERE p.ProductName = 'iPhone 14' UNION ALL
SELECT p.ProductID, c.CategoryID FROM Products p JOIN Categories c ON c.CategoryName = 'Electronics' WHERE p.ProductName = 'Galaxy S23' UNION ALL
SELECT p.ProductID, c.CategoryID FROM Products p JOIN Categories c ON c.CategoryName = 'Clothing' WHERE p.ProductName = 'Air Max 2023' UNION ALL
SELECT p.ProductID, c.CategoryID FROM Products p JOIN Categories c ON c.CategoryName = 'Clothing' WHERE p.ProductName = 'Ultraboost 22' UNION ALL
SELECT p.ProductID, c.CategoryID FROM Products p JOIN Categories c ON c.CategoryName = 'Electronics' WHERE p.ProductName = 'PlayStation 5';

INSERT INTO ProductImages (ProductID, ImageURL, IsMain, AltText)
SELECT ProductID, 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?auto=format&fit=crop&w=900&q=80', 1, ProductName FROM Products WHERE ProductName = 'iPhone 14' UNION ALL
SELECT ProductID, 'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?auto=format&fit=crop&w=900&q=80', 1, ProductName FROM Products WHERE ProductName = 'Galaxy S23' UNION ALL
SELECT ProductID, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=900&q=80', 1, ProductName FROM Products WHERE ProductName = 'Air Max 2023' UNION ALL
SELECT ProductID, 'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=900&q=80', 1, ProductName FROM Products WHERE ProductName = 'Ultraboost 22' UNION ALL
SELECT ProductID, 'https://images.unsplash.com/photo-1607853202273-797f1c22a38e?auto=format&fit=crop&w=900&q=80', 1, ProductName FROM Products WHERE ProductName = 'PlayStation 5';

INSERT INTO Customers (FirstName, LastName) VALUES
('Ayşe', 'Demir'),
('Güliz', 'Güldibi'),
('Mehmet', 'Kaya');

INSERT INTO CustomersEmails (CustomerID, Email, IsPrimary)
SELECT CustomerID, 'ayse@nans.com', 1 FROM Customers WHERE FirstName = 'Ayşe' UNION ALL
SELECT CustomerID, 'guliz@nans.com', 1 FROM Customers WHERE FirstName = 'Güliz' UNION ALL
SELECT CustomerID, 'mehmet@example.com', 1 FROM Customers WHERE FirstName = 'Mehmet';

INSERT INTO CustomerPhones (CustomerID, Phone, IsPrimary)
SELECT CustomerID, '+905551112233', 1 FROM Customers WHERE FirstName = 'Ayşe' UNION ALL
SELECT CustomerID, '+905554445566', 1 FROM Customers WHERE FirstName = 'Güliz' UNION ALL
SELECT CustomerID, '+905557778899', 1 FROM Customers WHERE FirstName = 'Mehmet';

INSERT INTO CustomerAddresses (CustomerID, Address, CityID, IsPrimary)
SELECT c.CustomerID, 'Bağdat Caddesi No: 24', ci.CityID, 1 FROM Customers c JOIN Cities ci ON ci.CityName = 'Istanbul' WHERE c.FirstName = 'Ayşe' UNION ALL
SELECT c.CustomerID, 'NANS Residence D: 12', ci.CityID, 1 FROM Customers c JOIN Cities ci ON ci.CityName = 'Istanbul' WHERE c.FirstName = 'Güliz' UNION ALL
SELECT c.CustomerID, '456 Elm St', ci.CityID, 1 FROM Customers c JOIN Cities ci ON ci.CityName = 'Berlin' WHERE c.FirstName = 'Mehmet';

INSERT INTO Inventory (ProductID, WareHouseID, Quantity)
SELECT p.ProductID, w.WareHouseID, 50 FROM Products p JOIN WareHouses w ON w.WareHouseName = 'Main Warehouse' WHERE p.ProductName = 'iPhone 14' UNION ALL
SELECT p.ProductID, w.WareHouseID, 30 FROM Products p JOIN WareHouses w ON w.WareHouseName = 'Main Warehouse' WHERE p.ProductName = 'Galaxy S23' UNION ALL
SELECT p.ProductID, w.WareHouseID, 8 FROM Products p JOIN WareHouses w ON w.WareHouseName = 'Main Warehouse' WHERE p.ProductName = 'Air Max 2023' UNION ALL
SELECT p.ProductID, w.WareHouseID, 12 FROM Products p JOIN WareHouses w ON w.WareHouseName = 'Berlin Warehouse' WHERE p.ProductName = 'Ultraboost 22' UNION ALL
SELECT p.ProductID, w.WareHouseID, 4 FROM Products p JOIN WareHouses w ON w.WareHouseName = 'Main Warehouse' WHERE p.ProductName = 'PlayStation 5';

INSERT INTO StockMovements (InventoryID, MovementType, Quantity, Notes)
SELECT InventoryID, 'In', Quantity, 'Initial stock' FROM Inventory;

INSERT INTO Orders (CustomerID, SalesChannelID, Status, CreatedBy)
SELECT c.CustomerID, s.SalesChannelID, 'Pending', u.UserID FROM Customers c JOIN SalesChannels s ON s.ChannelName = 'Online Store' JOIN Users u ON u.UserName = 'gulizadmin' WHERE c.FirstName = 'Ayşe' UNION ALL
SELECT c.CustomerID, s.SalesChannelID, 'Shipped', u.UserID FROM Customers c JOIN SalesChannels s ON s.ChannelName = 'Retail Store' JOIN Users u ON u.UserName = 'mehmetk' WHERE c.FirstName = 'Güliz';

INSERT INTO OrderItems (OrderID, ProductID, VariantID, Quantity, UnitPrice)
SELECT o.OrderID, p.ProductID, v.VariantID, 1, p.BasePrice FROM Orders o JOIN Customers c ON c.CustomerID = o.CustomerID JOIN Products p ON p.ProductName = 'iPhone 14' JOIN ProductVariants v ON v.ProductID = p.ProductID AND v.VariantName = '128GB' WHERE c.FirstName = 'Ayşe' UNION ALL
SELECT o.OrderID, p.ProductID, v.VariantID, 2, p.BasePrice FROM Orders o JOIN Customers c ON c.CustomerID = o.CustomerID JOIN Products p ON p.ProductName = 'Galaxy S23' JOIN ProductVariants v ON v.ProductID = p.ProductID AND v.VariantName = 'Black' WHERE c.FirstName = 'Güliz';

INSERT INTO Shipments (OrderID, ShipmentCompanyID, WareHouseID, ShippedDate, TrackingNumber, Status)
SELECT o.OrderID, sc.ShipmentCompanyID, w.WareHouseID, NOW(), 'TRK-NANS-1001', 'Preparing' FROM Orders o JOIN ShipmentCompanies sc ON sc.CompanyName = 'Aras Kargo' JOIN WareHouses w ON w.WareHouseName = 'Main Warehouse' WHERE o.Status = 'Pending' UNION ALL
SELECT o.OrderID, sc.ShipmentCompanyID, w.WareHouseID, NOW(), 'TRK-NANS-1002', 'Shipped' FROM Orders o JOIN ShipmentCompanies sc ON sc.CompanyName = 'DHL' JOIN WareHouses w ON w.WareHouseName = 'Main Warehouse' WHERE o.Status = 'Shipped';

INSERT INTO ShipmentTracking (ShipmentID, Status, Notes)
SELECT ShipmentID, Status, 'Shipment created' FROM Shipments;

INSERT INTO Payments (OrderID, Notes)
SELECT OrderID, 'Payment simulation' FROM Orders;

INSERT INTO PaymentDetails (PaymentID, PaymentMethodID, Amount)
SELECT p.PaymentID, pm.PaymentMethodID, totals.OrderTotal
FROM Payments p
JOIN PaymentMethods pm ON pm.MethodName = 'Credit Card'
JOIN (
    SELECT OrderID, SUM(Quantity * UnitPrice) AS OrderTotal
    FROM OrderItems
    GROUP BY OrderID
) totals ON totals.OrderID = p.OrderID;

INSERT INTO `Returns` (OrderID, Status)
SELECT OrderID, 'Pending' FROM Orders ORDER BY OrderID LIMIT 1;

INSERT INTO ReturnItems (ReturnID, OrderItemID, ReturnedQuantity, RefundAmount, `Condition`, Notes)
SELECT r.ReturnID, oi.OrderItemID, 1, oi.UnitPrice, 'New', 'Defective product'
FROM `Returns` r
JOIN OrderItems oi ON oi.OrderID = r.OrderID
LIMIT 1;

INSERT INTO CustomerFeedback (CustomerID, OrderItemID, Rating, Comment, IsVisible)
SELECT o.CustomerID, oi.OrderItemID, 5, 'Excellent product', 1
FROM Orders o
JOIN OrderItems oi ON oi.OrderID = o.OrderID
LIMIT 1;

INSERT INTO Coupons (CouponCode, PromotionID, MaxUsageCount, ExpirationDate)
SELECT 'DISC10', PromotionID, 100, DATE_ADD(NOW(), INTERVAL 30 DAY) FROM Promotions WHERE PromotionName = 'Black Friday' UNION ALL
SELECT 'WELCOME5', PromotionID, 50, DATE_ADD(NOW(), INTERVAL 60 DAY) FROM Promotions WHERE PromotionName = 'Summer Sale';

INSERT INTO ProductPromotions (ProductID, PromotionID)
SELECT p.ProductID, pr.PromotionID FROM Products p JOIN Promotions pr ON pr.PromotionName = 'Black Friday' WHERE p.ProductName = 'iPhone 14' UNION ALL
SELECT p.ProductID, pr.PromotionID FROM Products p JOIN Promotions pr ON pr.PromotionName = 'Summer Sale' WHERE p.ProductName = 'Galaxy S23';

INSERT INTO BrandSupport (BrandID, SupportEmail, SupportPhone, Notes)
SELECT BrandID, 'support@apple.com', '+1234567890', '24/7 support' FROM Brands WHERE BrandName = 'Apple' UNION ALL
SELECT BrandID, 'support@samsung.com', '+9876543210', 'Weekdays only' FROM Brands WHERE BrandName = 'Samsung';

INSERT INTO BrandCountries (BrandID, CountryID)
SELECT b.BrandID, c.CountryID FROM Brands b JOIN Countries c ON c.CountryName = 'USA' WHERE b.BrandName = 'Apple' UNION ALL
SELECT b.BrandID, c.CountryID FROM Brands b JOIN Countries c ON c.CountryName = 'Germany' WHERE b.BrandName = 'Samsung';

INSERT INTO ShipmentCompaniesEmails (ShipmentCompanyID, Email, IsPrimary)
SELECT ShipmentCompanyID, 'info@dhl.de', 1 FROM ShipmentCompanies WHERE CompanyName = 'DHL' UNION ALL
SELECT ShipmentCompanyID, 'info@ups.com', 1 FROM ShipmentCompanies WHERE CompanyName = 'UPS';

INSERT INTO ShipmentCompaniesPhones (ShipmentCompanyID, Phone, IsPrimary)
SELECT ShipmentCompanyID, '+491234567890', 1 FROM ShipmentCompanies WHERE CompanyName = 'DHL' UNION ALL
SELECT ShipmentCompanyID, '+11234567890', 1 FROM ShipmentCompanies WHERE CompanyName = 'UPS';

CREATE OR REPLACE VIEW vw_Order_Details_Inner AS
SELECT
    o.OrderDate,
    o.OrderID,
    o.Status AS OrderStatus,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    p.ProductName,
    oi.Quantity,
    oi.UnitPrice,
    oi.Quantity * oi.UnitPrice AS LineTotal,
    sc.ChannelName AS SalesChannel
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN Products p ON oi.ProductID = p.ProductID
INNER JOIN SalesChannels sc ON sc.SalesChannelID = o.SalesChannelID;

CREATE OR REPLACE VIEW vw_ProductsWithPromottions AS
SELECT
    p.ProductID,
    p.ProductName,
    p.BasePrice,
    b.BrandName,
    pr.PromotionName,
    pr.DiscountRate,
    CASE
        WHEN pr.DiscountRate IS NOT NULL THEN p.BasePrice * (1 - pr.DiscountRate / 100)
        ELSE p.BasePrice
    END AS DiscountedPrice
FROM Products p
INNER JOIN Brands b ON b.BrandID = p.BrandID
LEFT JOIN ProductPromotions pp ON pp.ProductID = p.ProductID
LEFT JOIN Promotions pr ON pr.PromotionID = pp.PromotionID
    AND pr.IsActive = 1
    AND NOW() BETWEEN pr.StartDate AND pr.EndDate;

CREATE OR REPLACE VIEW vw_WarehouseInventory_Right AS
SELECT
    w.WareHouseID,
    w.WareHouseName,
    ci.CityName,
    p.ProductName,
    COALESCE(inv.Quantity, 0) AS StockQty,
    inv.LastUpdated
FROM WareHouses w
INNER JOIN Cities ci ON w.CityID = ci.CityID
LEFT JOIN Inventory inv ON inv.WareHouseID = w.WareHouseID
LEFT JOIN Products p ON inv.ProductID = p.ProductID;

CREATE OR REPLACE VIEW vw_CustomersOrders_Full AS
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.IsActive AS CustomerActive,
    o.OrderID,
    o.OrderDate,
    o.Status AS OrderStatus
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
UNION
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.IsActive AS CustomerActive,
    o.OrderID,
    o.OrderDate,
    o.Status AS OrderStatus
FROM Orders o
LEFT JOIN Customers c ON c.CustomerID = o.CustomerID;

CREATE OR REPLACE VIEW vw_DailySales_Summary AS
SELECT
    DATE(o.OrderDate) AS SalesDate,
    sc.ChannelName,
    COUNT(DISTINCT o.OrderID) AS TotalOrder,
    SUM(oi.Quantity) AS TotalItemsSold,
    SUM(oi.Quantity * oi.UnitPrice) AS DailyRevenue
FROM Orders o
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN SalesChannels sc ON o.SalesChannelID = sc.SalesChannelID
WHERE o.Status <> 'Cancelled'
GROUP BY DATE(o.OrderDate), sc.ChannelName;

CREATE OR REPLACE VIEW vw_LowStockAlert AS
SELECT
    p.ProductID,
    p.ProductName,
    b.BrandName,
    w.WareHouseName,
    i.Quantity AS CurrentStock,
    CASE
        WHEN i.Quantity = 0 THEN 'Out of stock'
        WHEN i.Quantity <= 5 THEN 'Critical'
        ELSE 'Low'
    END AS StockStatus
FROM Inventory i
INNER JOIN Products p ON i.ProductID = p.ProductID
INNER JOIN Brands b ON p.BrandID = b.BrandID
INNER JOIN WareHouses w ON i.WareHouseID = w.WareHouseID
WHERE i.Quantity <= 10;

CREATE OR REPLACE VIEW vw_CustomerSpendingCard AS
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    COUNT(DISTINCT o.OrderID) AS OrderCount,
    COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0) AS TotalSpent,
    MAX(o.OrderDate) AS LastOrderDate
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
LEFT JOIN OrderItems oi ON o.OrderID = oi.OrderID
GROUP BY c.CustomerID, c.FirstName, c.LastName;

DELIMITER //

DROP PROCEDURE IF EXISTS sp_authenticate_user//
CREATE PROCEDURE sp_authenticate_user(IN p_email VARCHAR(100))
BEGIN
    SELECT
        u.UserID AS id,
        c.CustomerID AS customer_id,
        CONCAT(u.FirstName, ' ', u.LastName) AS full_name,
        ue.Email AS email,
        CASE
            WHEN r.RoleName IN ('Admin', 'Manager', 'Support') THEN 'admin'
            ELSE 'customer'
        END AS role,
        u.PassWordHash AS password_hash,
        CASE WHEN u.IsActive = 1 THEN 'active' ELSE 'inactive' END AS status
    FROM Users u
    INNER JOIN UserEmails ue ON ue.UserID = u.UserID AND ue.IsPrimary = 1
    INNER JOIN UserRoles ur ON ur.UserID = u.UserID
    INNER JOIN Roles r ON r.RoleID = ur.RoleID
    LEFT JOIN CustomersEmails ce ON ce.Email = ue.Email AND ce.IsPrimary = 1
    LEFT JOIN Customers c ON c.CustomerID = ce.CustomerID
    WHERE ue.Email = p_email
    ORDER BY FIELD(r.RoleName, 'Admin', 'Manager', 'Support', 'User', 'Guest')
    LIMIT 1;
END//

DROP PROCEDURE IF EXISTS sp_create_customer_user//
CREATE PROCEDURE sp_create_customer_user(
    IN p_full_name VARCHAR(120),
    IN p_email VARCHAR(100),
    IN p_password_hash VARCHAR(500),
    IN p_phone VARCHAR(20),
    IN p_address VARCHAR(200)
)
BEGIN
    DECLARE v_first VARCHAR(50);
    DECLARE v_last VARCHAR(50);
    DECLARE v_user_id INT;
    DECLARE v_customer_id INT;
    DECLARE v_role_id INT;
    DECLARE v_city_id INT;

    SET v_first = SUBSTRING_INDEX(TRIM(p_full_name), ' ', 1);
    SET v_last = TRIM(SUBSTRING(TRIM(p_full_name), CHAR_LENGTH(v_first) + 1));
    IF v_last = '' THEN
        SET v_last = '-';
    END IF;

    SELECT RoleID INTO v_role_id FROM Roles WHERE RoleName = 'User' LIMIT 1;
    SELECT CityID INTO v_city_id FROM Cities WHERE CityName = 'Istanbul' LIMIT 1;

    INSERT INTO Users (UserName, FirstName, LastName, PassWordHash)
    VALUES (LOWER(REPLACE(SUBSTRING_INDEX(p_email, '@', 1), '.', '')), v_first, v_last, p_password_hash);
    SET v_user_id = LAST_INSERT_ID();

    INSERT INTO UserEmails (UserID, Email, IsPrimary)
    VALUES (v_user_id, p_email, 1);

    INSERT INTO UserRoles (UserID, RoleID)
    VALUES (v_user_id, v_role_id);

    INSERT INTO Customers (FirstName, LastName)
    VALUES (v_first, v_last);
    SET v_customer_id = LAST_INSERT_ID();

    INSERT INTO CustomersEmails (CustomerID, Email, IsPrimary)
    VALUES (v_customer_id, p_email, 1);

    IF p_phone IS NOT NULL AND TRIM(p_phone) <> '' THEN
        INSERT INTO CustomerPhones (CustomerID, Phone, IsPrimary)
        VALUES (v_customer_id, p_phone, 1);
    END IF;

    IF p_address IS NOT NULL AND TRIM(p_address) <> '' THEN
        INSERT INTO CustomerAddresses (CustomerID, Address, CityID, IsPrimary)
        VALUES (v_customer_id, p_address, v_city_id, 1);
    END IF;

    SELECT v_customer_id AS NewCustomerID;
END//

DROP PROCEDURE IF EXISTS sp_InsertProduct//
CREATE PROCEDURE sp_InsertProduct(
    IN p_BrandID INT,
    IN p_ProductName VARCHAR(200),
    IN p_BasePrice DECIMAL(18,2),
    IN p_Description TEXT
)
BEGIN
    INSERT INTO Products (BrandID, ProductName, BasePrice, Description, CreatedDate, IsActive)
    VALUES (p_BrandID, p_ProductName, p_BasePrice, p_Description, NOW(), 1);
    SELECT LAST_INSERT_ID() AS NewProductID;
END//

DROP PROCEDURE IF EXISTS sp_UpdateProduct//
CREATE PROCEDURE sp_UpdateProduct(
    IN p_ProductID INT,
    IN p_ProductName VARCHAR(200),
    IN p_BasePrice DECIMAL(18,2),
    IN p_Description TEXT,
    IN p_IsActive TINYINT,
    IN p_AllowDiscount TINYINT
)
BEGIN
    DECLARE v_CurrentPrice DECIMAL(18,2);

    SELECT BasePrice INTO v_CurrentPrice FROM Products WHERE ProductID = p_ProductID;

    IF p_BasePrice < v_CurrentPrice AND p_AllowDiscount = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: You do not have permission to apply discount';
    ELSE
        UPDATE Products
        SET ProductName = p_ProductName,
            BasePrice = p_BasePrice,
            Description = p_Description,
            IsActive = p_IsActive,
            UpdateDate = NOW()
        WHERE ProductID = p_ProductID;
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_UpdateProductStock//
CREATE PROCEDURE sp_UpdateProductStock(
    IN p_ProductID INT,
    IN p_WareHouseID INT,
    IN p_Quantity INT,
    IN p_Notes VARCHAR(250)
)
BEGIN
    DECLARE v_inventory_id INT;

    SELECT InventoryID INTO v_inventory_id
    FROM Inventory
    WHERE ProductID = p_ProductID AND WareHouseID = p_WareHouseID
    LIMIT 1;

    IF v_inventory_id IS NULL THEN
        INSERT INTO Inventory (ProductID, WareHouseID, Quantity, LastUpdated)
        VALUES (p_ProductID, p_WareHouseID, p_Quantity, NOW());
        SET v_inventory_id = LAST_INSERT_ID();
    ELSE
        UPDATE Inventory
        SET Quantity = p_Quantity,
            LastUpdated = NOW()
        WHERE InventoryID = v_inventory_id;
    END IF;

    INSERT INTO StockMovements (InventoryID, MovementType, Quantity, Notes)
    VALUES (v_inventory_id, 'Adjust', p_Quantity, COALESCE(p_Notes, 'Manual stock update'));
END//

DROP PROCEDURE IF EXISTS sp_UpdateBrandPrices//
CREATE PROCEDURE sp_UpdateBrandPrices(IN p_BrandID INT, IN p_IncreaseRate DECIMAL(5,2))
BEGIN
    UPDATE Products
    SET BasePrice = BasePrice * (1 + (p_IncreaseRate / 100)),
        UpdateDate = NOW()
    WHERE BrandID = p_BrandID AND IsActive = 1;
END//

DROP PROCEDURE IF EXISTS sp_InsertCustomer//
CREATE PROCEDURE sp_InsertCustomer(IN p_FirstName VARCHAR(50), IN p_LastName VARCHAR(50))
BEGIN
    IF TRIM(p_FirstName) = '' OR TRIM(p_LastName) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Last name and first name cannot be empty';
    ELSE
        INSERT INTO Customers (FirstName, LastName, CreatedDate, IsActive)
        VALUES (p_FirstName, p_LastName, NOW(), 1);
        SELECT LAST_INSERT_ID() AS NewCustomerID;
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_UpdateCustomer//
CREATE PROCEDURE sp_UpdateCustomer(
    IN p_CustomerID INT,
    IN p_FirstName VARCHAR(50),
    IN p_LastName VARCHAR(50),
    IN p_IsActive TINYINT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Customers WHERE CustomerID = p_CustomerID) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Customer not found';
    ELSE
        UPDATE Customers
        SET FirstName = p_FirstName,
            LastName = p_LastName,
            IsActive = p_IsActive
        WHERE CustomerID = p_CustomerID;
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_InsertOrder//
CREATE PROCEDURE sp_InsertOrder(
    IN p_CustomerID INT,
    IN p_SalesChannelID INT,
    IN p_Status VARCHAR(50)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Customers WHERE CustomerID = p_CustomerID AND IsActive = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Active customer not found';
    ELSEIF NOT EXISTS (SELECT 1 FROM SalesChannels WHERE SalesChannelID = p_SalesChannelID) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Invalid sales channel';
    ELSE
        INSERT INTO Orders (CustomerID, SalesChannelID, OrderDate, Status)
        VALUES (p_CustomerID, p_SalesChannelID, NOW(), COALESCE(p_Status, 'Pending'));
        SELECT LAST_INSERT_ID() AS NewOrderID;
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_AddOrderItem//
CREATE PROCEDURE sp_AddOrderItem(
    IN p_OrderID INT,
    IN p_ProductID INT,
    IN p_VariantID INT,
    IN p_Quantity INT,
    IN p_UnitPrice DECIMAL(10,2),
    IN p_WareHouseID INT
)
BEGIN
    DECLARE v_inventory_id INT;
    DECLARE v_stock_qty INT;

    SELECT InventoryID, Quantity INTO v_inventory_id, v_stock_qty
    FROM Inventory
    WHERE ProductID = p_ProductID AND WareHouseID = p_WareHouseID
    LIMIT 1;

    IF v_inventory_id IS NULL OR v_stock_qty < p_Quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Insufficient stock';
    ELSE
        INSERT INTO OrderItems (OrderID, ProductID, VariantID, Quantity, UnitPrice)
        VALUES (p_OrderID, p_ProductID, p_VariantID, p_Quantity, p_UnitPrice);

        UPDATE Inventory
        SET Quantity = Quantity - p_Quantity,
            LastUpdated = NOW()
        WHERE InventoryID = v_inventory_id;

        INSERT INTO StockMovements (InventoryID, MovementType, Quantity, Notes)
        VALUES (v_inventory_id, 'Out', p_Quantity, CONCAT('Order #', p_OrderID));
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_CreatePayment//
CREATE PROCEDURE sp_CreatePayment(
    IN p_OrderID INT,
    IN p_MethodName VARCHAR(50),
    IN p_Amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_payment_id INT;
    DECLARE v_method_id INT;

    SELECT PaymentMethodID INTO v_method_id FROM PaymentMethods WHERE MethodName = p_MethodName LIMIT 1;

    IF v_method_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Payment method not found';
    ELSE
        INSERT INTO Payments (OrderID, Notes)
        VALUES (p_OrderID, CONCAT('Simulated payment: ', p_MethodName));
        SET v_payment_id = LAST_INSERT_ID();

        INSERT INTO PaymentDetails (PaymentID, PaymentMethodID, Amount)
        VALUES (v_payment_id, v_method_id, p_Amount);
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_CreateShipment//
CREATE PROCEDURE sp_CreateShipment(IN p_OrderID INT, IN p_WareHouseID INT)
BEGIN
    DECLARE v_company_id INT;
    DECLARE v_shipment_id INT;

    SELECT ShipmentCompanyID INTO v_company_id
    FROM ShipmentCompanies
    WHERE IsActive = 1
    ORDER BY FIELD(CompanyName, 'Aras Kargo', 'MNG Kargo', 'DHL'), CompanyName
    LIMIT 1;

    INSERT INTO Shipments (OrderID, ShipmentCompanyID, WareHouseID, TrackingNumber, Status)
    VALUES (p_OrderID, v_company_id, p_WareHouseID, CONCAT('TRK-NANS-', p_OrderID, '-', DATE_FORMAT(NOW(), '%H%i%s')), 'Preparing');

    SET v_shipment_id = LAST_INSERT_ID();

    INSERT INTO ShipmentTracking (ShipmentID, Status, Notes)
    VALUES (v_shipment_id, 'Preparing', 'Order received and shipment created');
END//

DROP PROCEDURE IF EXISTS sp_UpdateOrder//
CREATE PROCEDURE sp_UpdateOrder(IN p_OrderID INT, IN p_Status VARCHAR(50))
BEGIN
    DECLARE v_CurrentStatus VARCHAR(50);

    SELECT Status INTO v_CurrentStatus FROM Orders WHERE OrderID = p_OrderID;

    IF v_CurrentStatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Order not found';
    ELSEIF v_CurrentStatus IN ('Cancelled', 'Delivered') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Cannot update delivered or cancelled order';
    ELSE
        UPDATE Orders SET Status = p_Status WHERE OrderID = p_OrderID;
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_DeleteOrder//
CREATE PROCEDURE sp_DeleteOrder(IN p_OrderID INT)
BEGIN
    DECLARE v_CurrentStatus VARCHAR(50);

    SELECT Status INTO v_CurrentStatus FROM Orders WHERE OrderID = p_OrderID;

    IF v_CurrentStatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Order not found';
    ELSEIF v_CurrentStatus IN ('Shipped', 'Delivered') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Shipped or delivered orders cannot be cancelled directly';
    ELSE
        UPDATE Orders SET Status = 'Cancelled' WHERE OrderID = p_OrderID;
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_PlaceOrder//
CREATE PROCEDURE sp_PlaceOrder(
    IN p_CustomerID INT,
    IN p_SalesChannelID INT,
    IN p_ProductID INT,
    IN p_VariantID INT,
    IN p_Quantity INT,
    IN p_ShipmentCompanyID INT,
    IN p_WareHouseID INT
)
BEGIN
    DECLARE v_OrderID INT;
    DECLARE v_UnitPrice DECIMAL(18,2);
    DECLARE v_inventory_id INT;
    DECLARE v_stock_qty INT;

    START TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM Customers WHERE CustomerID = p_CustomerID AND IsActive = 1) THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Active customer not found';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM SalesChannels WHERE SalesChannelID = p_SalesChannelID) THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Invalid sales channel';
    END IF;

    SELECT BasePrice
    INTO v_UnitPrice
    FROM Products
    WHERE ProductID = p_ProductID AND IsActive = 1;

    SELECT InventoryID, Quantity
    INTO v_inventory_id, v_stock_qty
    FROM Inventory
    WHERE ProductID = p_ProductID AND WareHouseID = p_WareHouseID
    LIMIT 1;

    IF v_UnitPrice IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Product is not active';
    ELSEIF v_inventory_id IS NULL OR v_stock_qty < p_Quantity THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: Insufficient stock';
    ELSE
        INSERT INTO Orders (CustomerID, SalesChannelID, OrderDate, Status)
        VALUES (p_CustomerID, p_SalesChannelID, NOW(), 'Pending');
        SET v_OrderID = LAST_INSERT_ID();

        INSERT INTO OrderItems (OrderID, ProductID, VariantID, Quantity, UnitPrice)
        VALUES (v_OrderID, p_ProductID, p_VariantID, p_Quantity, v_UnitPrice);

        UPDATE Inventory
        SET Quantity = Quantity - p_Quantity,
            LastUpdated = NOW()
        WHERE InventoryID = v_inventory_id;

        INSERT INTO StockMovements (InventoryID, MovementType, Quantity, Notes)
        VALUES (v_inventory_id, 'Out', p_Quantity, CONCAT('Order #', v_OrderID));

        INSERT INTO Shipments (OrderID, ShipmentCompanyID, WareHouseID, Status)
        VALUES (v_OrderID, p_ShipmentCompanyID, p_WareHouseID, 'Preparing');

        COMMIT;
        SELECT v_OrderID AS NewOrderID, 'Success: Order placed successfully.' AS Result;
    END IF;
END//

DROP PROCEDURE IF EXISTS sp_ListProducts//
CREATE PROCEDURE sp_ListProducts(IN p_Search VARCHAR(100))
BEGIN
    SELECT
        p.ProductID AS id,
        p.ProductName AS name,
        b.BrandName AS brand_name,
        c.CategoryName AS category_name,
        p.BasePrice AS price,
        p.Description AS description,
        p.IsActive AS active,
        COALESCE(SUM(i.Quantity), 0) AS stock,
        MAX(pi.ImageURL) AS image_url
    FROM Products p
    INNER JOIN Brands b ON b.BrandID = p.BrandID
    LEFT JOIN ProductCategories pc ON pc.ProductID = p.ProductID
    LEFT JOIN Categories c ON c.CategoryID = pc.CategoryID
    LEFT JOIN Inventory i ON i.ProductID = p.ProductID
    LEFT JOIN ProductImages pi ON pi.ProductID = p.ProductID AND pi.IsMain = 1
    WHERE (p_Search IS NULL OR p_Search = '' OR p.ProductName LIKE CONCAT('%', p_Search, '%') OR b.BrandName LIKE CONCAT('%', p_Search, '%') OR c.CategoryName LIKE CONCAT('%', p_Search, '%'))
    GROUP BY p.ProductID, p.ProductName, b.BrandName, c.CategoryName, p.BasePrice, p.Description, p.IsActive
    ORDER BY p.ProductName;
END//

DROP PROCEDURE IF EXISTS sp_GetProduct//
CREATE PROCEDURE sp_GetProduct(IN p_ProductID INT)
BEGIN
    SELECT
        p.ProductID AS id,
        p.BrandID AS brand_id,
        p.ProductName AS name,
        b.BrandName AS brand_name,
        c.CategoryName AS category_name,
        p.BasePrice AS price,
        p.Description AS description,
        p.IsActive AS active,
        COALESCE(SUM(i.Quantity), 0) AS stock,
        MAX(pi.ImageURL) AS image_url
    FROM Products p
    INNER JOIN Brands b ON b.BrandID = p.BrandID
    LEFT JOIN ProductCategories pc ON pc.ProductID = p.ProductID
    LEFT JOIN Categories c ON c.CategoryID = pc.CategoryID
    LEFT JOIN Inventory i ON i.ProductID = p.ProductID
    LEFT JOIN ProductImages pi ON pi.ProductID = p.ProductID AND pi.IsMain = 1
    WHERE p.ProductID = p_ProductID
    GROUP BY p.ProductID, p.BrandID, p.ProductName, b.BrandName, c.CategoryName, p.BasePrice, p.Description, p.IsActive;
END//

DROP PROCEDURE IF EXISTS sp_ListBrands//
CREATE PROCEDURE sp_ListBrands()
BEGIN
    SELECT BrandID AS id, BrandName AS name FROM Brands WHERE IsActive = 1 ORDER BY BrandName;
END//

DROP PROCEDURE IF EXISTS sp_ListWarehouses//
CREATE PROCEDURE sp_ListWarehouses()
BEGIN
    SELECT WareHouseID AS id, WareHouseName AS name FROM WareHouses ORDER BY IsMain DESC, WareHouseName;
END//

DROP PROCEDURE IF EXISTS sp_ListPaymentMethods//
CREATE PROCEDURE sp_ListPaymentMethods()
BEGIN
    SELECT MethodName AS name
    FROM PaymentMethods
    ORDER BY MethodName;
END//

DROP PROCEDURE IF EXISTS sp_ListProductVariants//
CREATE PROCEDURE sp_ListProductVariants(IN p_ProductID INT)
BEGIN
    SELECT
        VariantID AS id,
        VariantName AS name,
        AdditionalPrice AS additional_price
    FROM ProductVariants
    WHERE ProductID = p_ProductID
    ORDER BY VariantName;
END//

DROP PROCEDURE IF EXISTS sp_GetOnlineSalesChannel//
CREATE PROCEDURE sp_GetOnlineSalesChannel()
BEGIN
    SELECT SalesChannelID AS id
    FROM SalesChannels
    WHERE ChannelName = 'Online Store'
    LIMIT 1;
END//

DROP PROCEDURE IF EXISTS sp_FindWarehouseForProduct//
CREATE PROCEDURE sp_FindWarehouseForProduct(IN p_ProductID INT, IN p_Quantity INT)
BEGIN
    SELECT WareHouseID AS id
    FROM Inventory
    WHERE ProductID = p_ProductID AND Quantity >= p_Quantity
    ORDER BY Quantity DESC
    LIMIT 1;
END//

DROP PROCEDURE IF EXISTS sp_ListStock//
CREATE PROCEDURE sp_ListStock()
BEGIN
    SELECT
        i.InventoryID AS id,
        p.ProductID AS product_id,
        p.ProductName AS product_name,
        w.WareHouseID AS warehouse_id,
        w.WareHouseName AS warehouse_name,
        i.Quantity AS quantity,
        i.LastUpdated AS last_updated
    FROM Inventory i
    INNER JOIN Products p ON p.ProductID = i.ProductID
    INNER JOIN WareHouses w ON w.WareHouseID = i.WareHouseID
    ORDER BY i.Quantity ASC, p.ProductName;
END//

DROP PROCEDURE IF EXISTS sp_ListCustomers//
CREATE PROCEDURE sp_ListCustomers()
BEGIN
    SELECT
        c.CustomerID AS id,
        CONCAT(c.FirstName, ' ', c.LastName) AS full_name,
        c.FirstName AS first_name,
        c.LastName AS last_name,
        ce.Email AS email,
        cp.Phone AS phone,
        c.CreatedDate AS created_date,
        c.IsActive AS active,
        COUNT(DISTINCT o.OrderID) AS order_count,
        COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0) AS total_spent
    FROM Customers c
    LEFT JOIN CustomersEmails ce ON ce.CustomerID = c.CustomerID AND ce.IsPrimary = 1
    LEFT JOIN CustomerPhones cp ON cp.CustomerID = c.CustomerID AND cp.IsPrimary = 1
    LEFT JOIN Orders o ON o.CustomerID = c.CustomerID
    LEFT JOIN OrderItems oi ON oi.OrderID = o.OrderID
    GROUP BY c.CustomerID, c.FirstName, c.LastName, ce.Email, cp.Phone, c.CreatedDate, c.IsActive
    ORDER BY c.CreatedDate DESC;
END//

DROP PROCEDURE IF EXISTS sp_ListOrders//
CREATE PROCEDURE sp_ListOrders()
BEGIN
    SELECT
        o.OrderID AS id,
        o.OrderDate AS order_date,
        o.Status AS status,
        CONCAT(c.FirstName, ' ', c.LastName) AS customer_name,
        sc.ChannelName AS channel_name,
        COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0) AS total
    FROM Orders o
    INNER JOIN Customers c ON c.CustomerID = o.CustomerID
    INNER JOIN SalesChannels sc ON sc.SalesChannelID = o.SalesChannelID
    LEFT JOIN OrderItems oi ON oi.OrderID = o.OrderID
    GROUP BY o.OrderID, o.OrderDate, o.Status, c.FirstName, c.LastName, sc.ChannelName
    ORDER BY o.OrderDate DESC;
END//

DROP PROCEDURE IF EXISTS sp_GetOrder//
CREATE PROCEDURE sp_GetOrder(IN p_OrderID INT)
BEGIN
    SELECT
        o.OrderID AS id,
        o.CustomerID AS customer_id,
        o.OrderDate AS order_date,
        o.Status AS status,
        CONCAT(c.FirstName, ' ', c.LastName) AS customer_name,
        ce.Email AS customer_email,
        sc.ChannelName AS channel_name,
        s.TrackingNumber AS tracking_number,
        s.Status AS shipment_status,
        COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0) AS total
    FROM Orders o
    INNER JOIN Customers c ON c.CustomerID = o.CustomerID
    LEFT JOIN CustomersEmails ce ON ce.CustomerID = c.CustomerID AND ce.IsPrimary = 1
    INNER JOIN SalesChannels sc ON sc.SalesChannelID = o.SalesChannelID
    LEFT JOIN Shipments s ON s.OrderID = o.OrderID
    LEFT JOIN OrderItems oi ON oi.OrderID = o.OrderID
    WHERE o.OrderID = p_OrderID
    GROUP BY o.OrderID, o.CustomerID, o.OrderDate, o.Status, c.FirstName, c.LastName, ce.Email, sc.ChannelName, s.TrackingNumber, s.Status;
END//

DROP PROCEDURE IF EXISTS sp_GetOrderItems//
CREATE PROCEDURE sp_GetOrderItems(IN p_OrderID INT)
BEGIN
    SELECT
        oi.OrderItemID AS id,
        p.ProductName AS product_name,
        pv.VariantName AS variant_name,
        oi.Quantity AS quantity,
        oi.UnitPrice AS unit_price,
        oi.Quantity * oi.UnitPrice AS line_total
    FROM OrderItems oi
    INNER JOIN Products p ON p.ProductID = oi.ProductID
    LEFT JOIN ProductVariants pv ON pv.VariantID = oi.VariantID
    WHERE oi.OrderID = p_OrderID
    ORDER BY oi.OrderItemID;
END//

DROP PROCEDURE IF EXISTS sp_DashboardStats//
CREATE PROCEDURE sp_DashboardStats()
BEGIN
    SELECT
        (SELECT COUNT(*) FROM Orders) AS total_orders,
        (SELECT COUNT(*) FROM Customers WHERE IsActive = 1) AS active_customers,
        (SELECT COUNT(*) FROM Products WHERE IsActive = 1) AS active_products,
        (SELECT COUNT(*) FROM vw_LowStockAlert) AS low_stock_count,
        COALESCE((SELECT SUM(Quantity * UnitPrice) FROM OrderItems oi INNER JOIN Orders o ON o.OrderID = oi.OrderID WHERE o.Status <> 'Cancelled'), 0) AS total_revenue;
END//

DROP PROCEDURE IF EXISTS sp_DashboardLowStock//
CREATE PROCEDURE sp_DashboardLowStock()
BEGIN
    SELECT *
    FROM vw_LowStockAlert
    ORDER BY CurrentStock ASC
    LIMIT 6;
END//

DROP PROCEDURE IF EXISTS sp_DashboardDailySales//
CREATE PROCEDURE sp_DashboardDailySales()
BEGIN
    SELECT *
    FROM vw_DailySales_Summary
    ORDER BY SalesDate DESC
    LIMIT 6;
END//

DROP PROCEDURE IF EXISTS sp_ReportDailySales//
CREATE PROCEDURE sp_ReportDailySales()
BEGIN
    SELECT *
    FROM vw_DailySales_Summary
    ORDER BY SalesDate DESC;
END//

DROP PROCEDURE IF EXISTS sp_ReportLowStock//
CREATE PROCEDURE sp_ReportLowStock()
BEGIN
    SELECT *
    FROM vw_LowStockAlert
    ORDER BY CurrentStock ASC;
END//

DROP PROCEDURE IF EXISTS sp_ReportCustomerSpending//
CREATE PROCEDURE sp_ReportCustomerSpending()
BEGIN
    SELECT *
    FROM vw_CustomerSpendingCard
    ORDER BY TotalSpent DESC;
END//

DROP PROCEDURE IF EXISTS sp_CustomerOrders//
CREATE PROCEDURE sp_CustomerOrders(IN p_CustomerID INT)
BEGIN
    SELECT
        o.OrderID AS id,
        o.OrderDate AS order_date,
        o.Status AS status,
        s.TrackingNumber AS tracking_number,
        s.Status AS shipment_status,
        COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0) AS total
    FROM Orders o
    LEFT JOIN Shipments s ON s.OrderID = o.OrderID
    LEFT JOIN OrderItems oi ON oi.OrderID = o.OrderID
    WHERE o.CustomerID = p_CustomerID
    GROUP BY o.OrderID, o.OrderDate, o.Status, s.TrackingNumber, s.Status
    ORDER BY o.OrderDate DESC;
END//

DROP PROCEDURE IF EXISTS sp_GetCustomerProfile//
CREATE PROCEDURE sp_GetCustomerProfile(IN p_CustomerID INT)
BEGIN
    SELECT
        c.CustomerID AS id,
        c.FirstName AS first_name,
        c.LastName AS last_name,
        CONCAT(c.FirstName, ' ', c.LastName) AS full_name,
        ce.Email AS email,
        cp.Phone AS phone,
        ca.Address AS address
    FROM Customers c
    LEFT JOIN CustomersEmails ce ON ce.CustomerID = c.CustomerID AND ce.IsPrimary = 1
    LEFT JOIN CustomerPhones cp ON cp.CustomerID = c.CustomerID AND cp.IsPrimary = 1
    LEFT JOIN CustomerAddresses ca ON ca.CustomerID = c.CustomerID AND ca.IsPrimary = 1
    WHERE c.CustomerID = p_CustomerID;
END//

DROP PROCEDURE IF EXISTS sp_UpdateCustomerProfile//
CREATE PROCEDURE sp_UpdateCustomerProfile(
    IN p_CustomerID INT,
    IN p_FirstName VARCHAR(50),
    IN p_LastName VARCHAR(50),
    IN p_Phone VARCHAR(20),
    IN p_Address VARCHAR(200)
)
BEGIN
    DECLARE v_city_id INT;

    SELECT CityID INTO v_city_id FROM Cities WHERE CityName = 'Istanbul' LIMIT 1;

    UPDATE Customers
    SET FirstName = p_FirstName,
        LastName = p_LastName
    WHERE CustomerID = p_CustomerID;

    IF EXISTS (SELECT 1 FROM CustomerPhones WHERE CustomerID = p_CustomerID AND IsPrimary = 1) THEN
        UPDATE CustomerPhones SET Phone = p_Phone WHERE CustomerID = p_CustomerID AND IsPrimary = 1;
    ELSEIF p_Phone IS NOT NULL AND TRIM(p_Phone) <> '' THEN
        INSERT INTO CustomerPhones (CustomerID, Phone, IsPrimary) VALUES (p_CustomerID, p_Phone, 1);
    END IF;

    IF EXISTS (SELECT 1 FROM CustomerAddresses WHERE CustomerID = p_CustomerID AND IsPrimary = 1) THEN
        UPDATE CustomerAddresses SET Address = p_Address WHERE CustomerID = p_CustomerID AND IsPrimary = 1;
    ELSEIF p_Address IS NOT NULL AND TRIM(p_Address) <> '' THEN
        INSERT INTO CustomerAddresses (CustomerID, Address, CityID, IsPrimary) VALUES (p_CustomerID, p_Address, v_city_id, 1);
    END IF;
END//

DROP FUNCTION IF EXISTS fn_GetPriceWithTax//
CREATE FUNCTION fn_GetPriceWithTax(p_ProductID INT, p_TaxRate DECIMAL(5,2))
RETURNS DECIMAL(18,2)
READS SQL DATA
BEGIN
    DECLARE v_price DECIMAL(18,2);
    SELECT BasePrice INTO v_price FROM Products WHERE ProductID = p_ProductID;
    RETURN COALESCE(v_price, 0) * (1 + p_TaxRate / 100);
END//

DROP FUNCTION IF EXISTS fn_GetCustomerTotalSpend//
CREATE FUNCTION fn_GetCustomerTotalSpend(p_CustomerID INT)
RETURNS DECIMAL(18,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(18,2);
    SELECT SUM(oi.Quantity * oi.UnitPrice) INTO v_total
    FROM Orders o
    INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
    WHERE o.CustomerID = p_CustomerID AND o.Status <> 'Cancelled';
    RETURN COALESCE(v_total, 0);
END//

DROP FUNCTION IF EXISTS fn_GetCustomerLastOrderDate//
CREATE FUNCTION fn_GetCustomerLastOrderDate(p_CustomerID INT)
RETURNS DATETIME
READS SQL DATA
BEGIN
    DECLARE v_last_date DATETIME;
    SELECT MAX(OrderDate) INTO v_last_date FROM Orders WHERE CustomerID = p_CustomerID AND Status <> 'Cancelled';
    RETURN v_last_date;
END//

DROP FUNCTION IF EXISTS fn_GetFullName//
CREATE FUNCTION fn_GetFullName(p_FirstName VARCHAR(100), p_LastName VARCHAR(100))
RETURNS VARCHAR(205)
DETERMINISTIC
BEGIN
    RETURN UPPER(CONCAT(TRIM(p_FirstName), ' ', TRIM(p_LastName)));
END//

CREATE TRIGGER trg_Products_After_Insert
AFTER INSERT ON Products
FOR EACH ROW
BEGIN
    INSERT INTO Products_Backup (
        ProductID, BrandID, ProductName, BasePrice, Description,
        CreatedDate, UpdateDate, IsActive, BackupDate, BackupUser, IsDeleted
    )
    VALUES (
        NEW.ProductID, NEW.BrandID, NEW.ProductName, NEW.BasePrice, NEW.Description,
        NEW.CreatedDate, NEW.UpdateDate, NEW.IsActive, NOW(), CURRENT_USER(), 0
    );
END//

CREATE TRIGGER trg_Products_InsteadOfDelete
BEFORE DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO Products_Backup (
        ProductID, BrandID, ProductName, BasePrice, Description,
        CreatedDate, UpdateDate, IsActive, BackupDate, BackupUser, IsDeleted
    )
    VALUES (
        OLD.ProductID, OLD.BrandID, OLD.ProductName, OLD.BasePrice, OLD.Description,
        OLD.CreatedDate, NOW(), 0, NOW(), CURRENT_USER(), 1
    );
END//

CREATE TRIGGER trg_Products_AfterUpdate
AFTER UPDATE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO Products_Backup (
        ProductID, BrandID, ProductName, BasePrice, Description,
        CreatedDate, UpdateDate, IsActive, BackupDate, BackupUser, IsDeleted
    )
    VALUES (
        NEW.ProductID, NEW.BrandID, NEW.ProductName, NEW.BasePrice, NEW.Description,
        NEW.CreatedDate, NEW.UpdateDate, NEW.IsActive, NOW(), CURRENT_USER(), 0
    );
END//

DELIMITER ;
