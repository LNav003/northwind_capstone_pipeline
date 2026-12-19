INSERT INTO dw.dim_customer (
    customer_id, company_name, contact_name, contact_title,
    city, region, postal_code, country
)
SELECT
    customerID,
    companyName,
    contactName,
    contactTitle,
    city,
    COALESCE(region, 'Unknown'),
    postalCode,
    country
FROM stg.customers
ON DUPLICATE KEY UPDATE
    company_name = VALUES(company_name),
    contact_name = VALUES(contact_name),
    contact_title = VALUES(contact_title),
    city = VALUES(city),
    region = VALUES(region),
    postal_code = VALUES(postal_code),
    country = VALUES(country);

INSERT INTO dw.dim_product (
    product_id, product_name, category_name, supplier_name,
    quantity_per_unit, unit_price, units_in_stock, discontinued
)
SELECT
    p.productID,
    p.productName,
    c.categoryName,
    s.companyName,
    p.quantityPerUnit,
    p.unitPrice,
    p.unitsInStock,
    p.discontinued
FROM stg.products p
LEFT JOIN stg.categories c ON p.categoryID = c.categoryID
LEFT JOIN stg.suppliers s ON p.supplierID = s.supplierID
ON DUPLICATE KEY UPDATE
    product_name = VALUES(product_name),
    category_name = VALUES(category_name),
    supplier_name = VALUES(supplier_name),
    quantity_per_unit = VALUES(quantity_per_unit),
    unit_price = VALUES(unit_price),
    units_in_stock = VALUES(units_in_stock),
    discontinued = VALUES(discontinued);

INSERT INTO dw.dim_employee (
    employee_id, full_name, title, city, country
)
SELECT
    employeeID,
    CONCAT(firstName, ' ', lastName),
    title,
    city,
    country
FROM stg.employees
ON DUPLICATE KEY UPDATE
    full_name = VALUES(full_name),
    title = VALUES(title),
    city = VALUES(city),
    country = VALUES(country);

INSERT INTO dw.dim_shipper (
    shipper_id, company_name, phone
)
SELECT
    shipperID,
    companyName,
    phone
FROM stg.shippers
ON DUPLICATE KEY UPDATE
    company_name = VALUES(company_name),
    phone = VALUES(phone);
