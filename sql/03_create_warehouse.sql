CREATE TABLE IF NOT EXISTS dw.dim_date (
    date_sk INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    year INT NOT NULL,
    quarter INT NOT NULL,
    quarter_name VARCHAR(5) NOT NULL,
    month_number INT NOT NULL,
    month_name VARCHAR(15) NOT NULL,
    month_short VARCHAR(5) NOT NULL,
    week_of_year INT NOT NULL,
    day_of_month INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(15) NOT NULL,
    is_weekend TINYINT(1) NOT NULL,
    fiscal_year INT NOT NULL
);

CREATE TABLE IF NOT EXISTS dw.dim_customer (
    customer_sk INT AUTO_INCREMENT PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL UNIQUE,
    company_name VARCHAR(100),
    contact_name VARCHAR(100),
    contact_title VARCHAR(100),
    city VARCHAR(50),
    region VARCHAR(50),
    postal_code VARCHAR(20),
    country VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS dw.dim_product (
    product_sk INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,
    product_name VARCHAR(100),
    category_name VARCHAR(50),
    supplier_name VARCHAR(100),
    quantity_per_unit VARCHAR(50),
    unit_price DECIMAL(10, 2),
    units_in_stock INT,
    discontinued TINYINT(1)
);

CREATE TABLE IF NOT EXISTS dw.dim_employee (
    employee_sk INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL UNIQUE,
    full_name VARCHAR(100),
    title VARCHAR(100),
    city VARCHAR(50),
    country VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS dw.dim_shipper (
    shipper_sk INT AUTO_INCREMENT PRIMARY KEY,
    shipper_id INT NOT NULL UNIQUE,
    company_name VARCHAR(100),
    phone VARCHAR(30)
);

CREATE TABLE IF NOT EXISTS dw.fact_sales (
    sales_sk BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    customer_sk INT,
    product_sk INT,
    employee_sk INT,
    shipper_sk INT,
    order_date_sk INT,
    shipped_date_sk INT,
    unit_price DECIMAL(10, 2),
    quantity INT,
    discount DECIMAL(5, 4),
    gross_amount DECIMAL(12, 2),
    net_amount DECIMAL(12, 2),
    freight DECIMAL(10, 2),
    ship_country VARCHAR(50),
    UNIQUE KEY uq_order_product (order_id, product_id),
    FOREIGN KEY (customer_sk) REFERENCES dw.dim_customer(customer_sk),
    FOREIGN KEY (product_sk) REFERENCES dw.dim_product(product_sk),
    FOREIGN KEY (employee_sk) REFERENCES dw.dim_employee(employee_sk),
    FOREIGN KEY (shipper_sk) REFERENCES dw.dim_shipper(shipper_sk),
    FOREIGN KEY (order_date_sk) REFERENCES dw.dim_date(date_sk)
);

INSERT IGNORE INTO dw.dim_date (
    date_sk, full_date, year, quarter, quarter_name,
    month_number, month_name, month_short, week_of_year,
    day_of_month, day_of_week, day_name, is_weekend, fiscal_year
)
SELECT
    CAST(DATE_FORMAT(d, '%Y%m%d') AS UNSIGNED) AS date_sk,
    d AS full_date,
    YEAR(d) AS year,
    QUARTER(d) AS quarter,
    CONCAT('Q', QUARTER(d)) AS quarter_name,
    MONTH(d) AS month_number,
    MONTHNAME(d) AS month_name,
    DATE_FORMAT(d, '%b') AS month_short,
    WEEKOFYEAR(d) AS week_of_year,
    DAY(d) AS day_of_month,
    DAYOFWEEK(d) AS day_of_week,
    DAYNAME(d) AS day_name,
    CASE WHEN DAYOFWEEK(d) IN (1, 7) THEN 1 ELSE 0 END AS is_weekend,
    CASE WHEN MONTH(d) >= 10 THEN YEAR(d) + 1 ELSE YEAR(d) END AS fiscal_year
FROM (
    SELECT DATE_ADD('1990-01-01', INTERVAL (
        d1.n + d2.n*10 + d3.n*100 + d4.n*1000 + d5.n*10000 + d6.n*100000 + d7.n*1000000
    ) DAY) AS d
    FROM
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d1,
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d2,
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d3,
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d4,
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d5,
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d6,
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2) d7
) dates
WHERE d <= '9999-12-31';
