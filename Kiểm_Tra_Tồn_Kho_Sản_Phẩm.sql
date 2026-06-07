-- 1. Tạo schema bai2 (nếu chưa có)
CREATE SCHEMA IF NOT EXISTS bai2;

-- 2. Tạo bảng inventory nằm trong schema bai2
CREATE TABLE bai2.inventory (
                                product_id SERIAL PRIMARY KEY,
                                product_name VARCHAR(100),
                                quantity INT
);
/*
 Yêu cầu:

Viết một Procedure có tên check_stock(p_id INT, p_qty INT) để:
Kiểm tra xem sản phẩm có đủ hàng không
Nếu quantity < p_qty, in ra thông báo lỗi bằng RAISE EXCEPTION ‘Không đủ hàng trong kho’
Gọi Procedure với các trường hợp:
Một sản phẩm có đủ hàng
Một sản phẩm không đủ hàng
 */
CREATE OR REPLACE PROCEDURE bai2.check_stock(
    p_id INT,
    p_qty INT
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_current_qty INT; -- Biến tạm để lưu số lượng hàng hiện tại trong kho
BEGIN
    -- 1. Lấy ra số lượng tồn kho của sản phẩm truyền vào
    SELECT quantity INTO v_current_qty
    FROM bai2.inventory
    WHERE product_id = p_id;

    -- Kiểm tra nếu sản phẩm không tồn tại trong kho
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Sản phẩm có ID % không tồn tại trong kho!', p_id;
    END IF;

    -- 2. Kiểm tra điều kiện: Nếu số lượng tồn kho nhỏ hơn số lượng cần mua (p_qty)
    IF v_current_qty < p_qty THEN
        -- Phát ra lỗi hệ thống và dừng Procedure ngay lập tức
        RAISE EXCEPTION 'Không đủ hàng trong kho (Hiện còn: %, Cần mua: %)', v_current_qty, p_qty;
    ELSE
        -- Nếu đủ hàng, in thông báo xác nhận thành công
        RAISE NOTICE '✅ Hợp lệ! Sản phẩm ID % đủ hàng để xuất kho (Hiện còn: %, Yêu cầu: %)',
            p_id, v_current_qty, p_qty;
    END IF;
END;
$$;
-- Thêm dữ liệu mẫu (Sản phẩm ID 1, số lượng tồn kho = 10)
INSERT INTO bai2.inventory (product_name, quantity)
VALUES ('Điện thoại iPhone 15', 10);
-- Thử mua 5 chiếc (Nhỏ hơn 10 chiếc hiện có)
CALL bai2.check_stock(1, 5);
-- Thử mua 15 chiếc (Vượt quá 10 chiếc hiện có)
CALL bai2.check_stock(1, 15);