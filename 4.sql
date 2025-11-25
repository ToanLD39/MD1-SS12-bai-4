-- 1. Tạo bảng products (nếu chưa có)
CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price NUMERIC(10,2)
);

-- 2. Tạo bảng orders
CREATE TABLE IF NOT EXISTS orders (
    order_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT,
    total_amount NUMERIC(10,2)
);

-- 3. Chèn dữ liệu mẫu vào bảng products
INSERT INTO products (name, price) VALUES
('Sách Java', 100000.00),
('Áo thun', 200000.00);

-- 4. Viết TRIGGER BEFORE INSERT để tự động tính total_amount
CREATE OR REPLACE FUNCTION calculate_total_amount()
RETURNS TRIGGER AS $$
DECLARE
    product_price NUMERIC;
BEGIN
    -- Lấy giá sản phẩm từ bảng products
    SELECT price INTO product_price
    FROM products
    WHERE product_id = NEW.product_id;

    -- Tính total_amount = quantity * price
    NEW.total_amount := NEW.quantity * product_price;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 5. Tạo trigger trg_calculate_total_amount
CREATE TRIGGER trg_calculate_total_amount
    BEFORE INSERT ON orders
    FOR EACH ROW
    EXECUTE FUNCTION calculate_total_amount();

-- 6. Thêm đơn hàng và kiểm tra kết quả
INSERT INTO orders (product_id, quantity) VALUES (1, 2); -- Tự động tính total_amount = 200000.00

-- Kiểm tra kết quả
SELECT * FROM orders;
