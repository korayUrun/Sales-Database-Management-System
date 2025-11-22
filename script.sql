USE superstoredata;

-- Filtering Section

-- 1. Get customers who are NOT from "California" or "Texas" AND whose segment is "Home Office"
SELECT *
FROM Customers
WHERE NOT (state = 'California' OR state = 'Texas') 
  AND segment = 'Home Office';

-- 2. Get sales prices that are greater than 500 and less than 1000
SELECT *
FROM OrderDetails
WHERE sales > 500 AND sales < 1000;


-- Sorting & Limiting Section

-- 1. Get the top 5 orders with the highest total sales amount
SELECT Orders_order_id, SUM(sales) AS total_sales
FROM OrderDetails
GROUP BY Orders_order_id
ORDER BY total_sales DESC
LIMIT 5;

-- 2. Get the 10 earliest orders based on order date
SELECT * 
FROM Orders
ORDER BY order_date ASC
LIMIT 10;


-- Aggregation & Grouping Section

-- 1. Get total sales grouped by region
SELECT c.region, SUM(od.sales) AS total_sales
FROM Customers c
JOIN Orders o ON c.customer_id = o.Customers_customer_id
JOIN OrderDetails od ON o.order_id = od.Orders_order_id
GROUP BY c.region;

-- 2. Get average sales per product category, only show categories with average sales > 300
SELECT p.category, AVG(od.sales) AS avg_sales
FROM Products p
JOIN OrderDetails od ON p.product_id = od.Products_product_id
GROUP BY p.category
HAVING avg_sales > 300;


-- Join Operations Section

-- 1. Show order ID, customer name, and order date using INNER JOIN
SELECT o.order_id, c.customer_name, o.order_date
FROM Orders o
INNER JOIN Customers c ON o.Customers_customer_id = c.customer_id;

-- 2. Show product name and its related sales using LEFT JOIN
SELECT p.product_name, od.sales
FROM Products p
LEFT JOIN OrderDetails od ON p.product_id = od.Products_product_id;


-- Views


-- View 1: Total Sales Per Customer
-- Purpose: To see the total sales amount for each customer over time.
-- Usefulness: Helps identify top-spending customers, analyze customer value, or perform personalized marketing.
CREATE VIEW view_customer_total_sales AS
SELECT
    c.customer_id,
    c.customer_name,
    SUM(od.sales) AS total_customer_sales
FROM Customers c
JOIN Orders o ON c.customer_id = o.Customers_customer_id 
JOIN OrderDetails od ON o.order_id = od.Orders_order_id 
GROUP BY c.customer_id, c.customer_name 
ORDER BY total_customer_sales DESC; 


-- View 2: High Sales Product Details
-- Purpose: To list details of products with individual sales amounts above a certain threshold (e.g., 500 units).
-- Usefulness: Helps analyze which products generate high sales in a single transaction, identify high-value transactions or products.
CREATE VIEW view_high_sales_product_details AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    od.sales,
    o.order_date
FROM Products p
JOIN OrderDetails od ON p.product_id = od.Products_product_id 
JOIN Orders o ON od.Orders_order_id = o.order_id 
WHERE od.sales > 500; 



-- Procedures

-- 1. Stored Procedure: Count Total Orders for a Customer
-- Purpose: To count the total number of orders placed by a specific customer and return the count.
-- Usefulness: Useful for customer segmentation based on order frequency, performance metrics, or loyalty programs.

DELIMITER // 
CREATE PROCEDURE CountCustomerOrders(
    IN cust_id VARCHAR(20),       
    OUT total_orders INT          
)
BEGIN
    SELECT COUNT(order_id)
    INTO total_orders              
    FROM Orders
    WHERE Customers_customer_id = cust_id; 
END //

DELIMITER ; 




-- 2. Stored Procedure: Count Customers in a Specific Segment
-- Purpose: To count the number of customers belonging to a specified segment and return the count.
-- Usefulness: Useful for analyzing segment size, tracking segment growth, or planning segment-specific marketing efforts.

DELIMITER // 
CREATE PROCEDURE CountCustomersInSegment(
    IN segment_name VARCHAR(50),    
    OUT customer_count INT          
)
BEGIN
    SELECT COUNT(customer_id)
    INTO customer_count             
    FROM Customers
    WHERE segment = segment_name;   
END //

DELIMITER ;