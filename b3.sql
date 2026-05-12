CREATE DATABASE clinic_management;
USE clinic_management;

CREATE TABLE medicines (
    medicine_id INT PRIMARY KEY,
    medicine_name VARCHAR(100),
    stock_quantity INT,
    unit_price DECIMAL(10,2)
);

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    total_debt DECIMAL(12,2) DEFAULT 0
);

INSERT INTO medicines
VALUES
(1, 'Paracetamol', 5, 10000),
(2, 'Vitamin C', 20, 5000);

INSERT INTO patients
VALUES
(101, 'Nguyen Van A', 0),
(102, 'Tran Thi B', 0);

DELIMITER //
CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN ROLLBACK;
	SET p_message = 'Lỗi hệ thống khi cấp phát thuốc';
    END;

    START TRANSACTION;
    SELECT stock_quantity, unit_price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF v_stock < p_quantity THEN ROLLBACK;
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';
    ELSE
        UPDATE Medicines
        SET stock_quantity = stock_quantity - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE Patients
        SET total_debt = total_debt + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;
        COMMIT;
        SET p_message = 'Đã cấp phát thành công';
    END IF;

END //
DELIMITER ;