INSERT INTO dw.fact_sales (
    order_id, product_id, customer_sk, product_sk,
    employee_sk, shipper_sk, order_date_sk, shipped_date_sk,
    unit_price, quantity, discount, gross_amount, net_amount,
    freight, ship_country
)
SELECT
    od.orderID,
    od.productID,
    dc.customer_sk,
    dp.product_sk,
    de.employee_sk,
    ds.shipper_sk,
    CAST(DATE_FORMAT(STR_TO_DATE(LEFT(o.orderDate, 10), '%Y-%m-%d'), '%Y%m%d') AS UNSIGNED) AS order_date_sk,
    CASE 
        WHEN o.shippedDate IS NOT NULL AND o.shippedDate != '' 
        THEN CAST(DATE_FORMAT(STR_TO_DATE(LEFT(o.shippedDate, 10), '%Y-%m-%d'), '%Y%m%d') AS UNSIGNED)
        ELSE NULL 
    END AS shipped_date_sk,
    od.unitPrice,
    od.quantity,
    od.discount,
    ROUND(od.unitPrice * od.quantity, 2) AS gross_amount,
    ROUND(od.unitPrice * od.quantity * (1 - od.discount), 2) AS net_amount,
    o.freight,
    o.shipCountry
FROM stg.order_details od
JOIN stg.orders o ON od.orderID = o.orderID
LEFT JOIN dw.dim_customer dc ON o.customerID = dc.customer_id
LEFT JOIN dw.dim_product dp ON od.productID = dp.product_id
LEFT JOIN dw.dim_employee de ON o.employeeID = de.employee_id
LEFT JOIN dw.dim_shipper ds ON o.shipVia = ds.shipper_id
ON DUPLICATE KEY UPDATE
    customer_sk = VALUES(customer_sk),
    product_sk = VALUES(product_sk),
    employee_sk = VALUES(employee_sk),
    shipper_sk = VALUES(shipper_sk),
    order_date_sk = VALUES(order_date_sk),
    shipped_date_sk = VALUES(shipped_date_sk),
    unit_price = VALUES(unit_price),
    quantity = VALUES(quantity),
    discount = VALUES(discount),
    gross_amount = VALUES(gross_amount),
    net_amount = VALUES(net_amount),
    freight = VALUES(freight),
    ship_country = VALUES(ship_country);
