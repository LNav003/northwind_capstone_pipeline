-- 1:1 raw staging tables: original source column names, no transformations.
-- Re-created on every run so staging always mirrors the source CSVs.

DROP TABLE IF EXISTS stg.order_details;
DROP TABLE IF EXISTS stg.orders;
DROP TABLE IF EXISTS stg.products;
DROP TABLE IF EXISTS stg.customers;
DROP TABLE IF EXISTS stg.categories;
DROP TABLE IF EXISTS stg.suppliers;
DROP TABLE IF EXISTS stg.employees;
DROP TABLE IF EXISTS stg.shippers;
DROP TABLE IF EXISTS stg.regions;
DROP TABLE IF EXISTS stg.territories;
DROP TABLE IF EXISTS stg.employee_territories;

CREATE TABLE stg.categories (
    categoryID INT,
    categoryName VARCHAR(50),
    description TEXT,
    picture MEDIUMTEXT
);

CREATE TABLE stg.customers (
    customerID VARCHAR(10),
    companyName VARCHAR(100),
    contactName VARCHAR(100),
    contactTitle VARCHAR(100),
    address VARCHAR(150),
    city VARCHAR(50),
    region VARCHAR(50),
    postalCode VARCHAR(20),
    country VARCHAR(50),
    phone VARCHAR(30),
    fax VARCHAR(30)
);

CREATE TABLE stg.employee_territories (
    employeeID INT,
    territoryID INT
);

CREATE TABLE stg.employees (
    employeeID INT,
    lastName VARCHAR(50),
    firstName VARCHAR(50),
    title VARCHAR(100),
    titleOfCourtesy VARCHAR(25),
    birthDate VARCHAR(30),
    hireDate VARCHAR(30),
    address VARCHAR(150),
    city VARCHAR(50),
    region VARCHAR(50),
    postalCode VARCHAR(20),
    country VARCHAR(50),
    homePhone VARCHAR(30),
    extension INT,
    photo MEDIUMTEXT,
    notes TEXT,
    reportsTo INT,
    photoPath VARCHAR(255)
);

CREATE TABLE stg.order_details (
    orderID INT,
    productID INT,
    unitPrice DECIMAL(10, 4),
    quantity INT,
    discount DECIMAL(5, 4)
);

CREATE TABLE stg.orders (
    orderID INT,
    customerID VARCHAR(10),
    employeeID INT,
    orderDate VARCHAR(30),
    requiredDate VARCHAR(30),
    shippedDate VARCHAR(30),
    shipVia INT,
    freight DECIMAL(10, 4),
    shipName VARCHAR(100),
    shipAddress VARCHAR(150),
    shipCity VARCHAR(50),
    shipRegion VARCHAR(50),
    shipPostalCode VARCHAR(20),
    shipCountry VARCHAR(50)
);

CREATE TABLE stg.products (
    productID INT,
    productName VARCHAR(100),
    supplierID INT,
    categoryID INT,
    quantityPerUnit VARCHAR(50),
    unitPrice DECIMAL(10, 4),
    unitsInStock INT,
    unitsOnOrder INT,
    reorderLevel INT,
    discontinued INT
);

CREATE TABLE stg.regions (
    regionID INT,
    regionDescription VARCHAR(50)
);

CREATE TABLE stg.shippers (
    shipperID INT,
    companyName VARCHAR(100),
    phone VARCHAR(30)
);

CREATE TABLE stg.suppliers (
    supplierID INT,
    companyName VARCHAR(100),
    contactName VARCHAR(100),
    contactTitle VARCHAR(100),
    address VARCHAR(150),
    city VARCHAR(50),
    region VARCHAR(50),
    postalCode VARCHAR(20),
    country VARCHAR(50),
    phone VARCHAR(30),
    fax VARCHAR(30),
    homePage TEXT
);

CREATE TABLE stg.territories (
    territoryID INT,
    territoryDescription VARCHAR(50),
    regionID INT
);
