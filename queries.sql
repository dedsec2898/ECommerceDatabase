-- E-Commerce Database Queries
-- Developer: Jatin Kumar

USE ecommerce_db;

-- =============================================
-- 1. BASIC QUERIES
-- =============================================

-- All products with category name (JOIN)
SELECT p.product_id, p.name, p.price, p.stock, c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id;

-- All users list
SELECT user_id, name, email, role FROM users;

-- =============================================
-- 2. SELF-REFERENCING CATEGORY QUERY
-- =============================================

-- Show parent and child categories
SELECT 
    c.category_name AS SubCategory,
    p.category_name AS ParentCategory
FROM categories c
LEFT JOIN categories p ON c.parent_id = p.category_id;

-- =============================================
-- 3. STORED PROCEDURE - Place Order
-- =============================================

DELIMITER //
CREATE PROCEDURE PlaceOrder(
    IN p_user_id INT,
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_order_id INT;

    -- Get product price
    SELECT price INTO v_price 
    FROM products WHERE product_id = p_product_id;

    -- Calculate total
    SET v_total = v_price * p_quantity;

    -- Create order
    INSERT INTO orders (user_id, total_amount) 
    VALUES (p_user_id, v_total);

    SET v_order_id = LAST_INSERT_ID();

    -- Add order item
    INSERT INTO order_items (order_id, product_id, quantity, price)
    VALUES (v_order_id, p_product_id, p_quantity, v_price);

    -- Reduce stock
    UPDATE products SET stock = stock - p_quantity
    WHERE product_id = p_product_id;

    SELECT v_order_id AS OrderID, v_total AS TotalAmount;
END //
DELIMITER ;

-- =============================================
-- 4. TRIGGER - Auto update inventory
-- =============================================

DELIMITER //
CREATE TRIGGER after_product_insert
AFTER INSERT ON products
FOR EACH ROW
BEGIN
    INSERT INTO inventory (product_id, quantity)
    VALUES (NEW.product_id, NEW.stock);
END //
DELIMITER ;

-- =============================================
-- 5. REVENUE ANALYTICS QUERY
-- =============================================

-- Total revenue per category
SELECT 
    c.category_name,
    COUNT(o.order_id) AS TotalOrders,
    SUM(o.total_amount) AS TotalRevenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY TotalRevenue DESC;

-- =============================================
-- 6. TEST - Place a sample order
-- =============================================

-- Place order: User 2 buys 1 iPhone 15
CALL PlaceOrder(2, 1, 1);

-- Check orders
SELECT * FROM orders;
SELECT * FROM order_items;