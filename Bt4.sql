DROP DATABASE IF EXISTS baitap04;
CREATE DATABASE baitap04;
USE baitap04;

-- Bảng bệnh nhân
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL
);
-- Bảng ví điện tử
CREATE TABLE Wallets (
    wallet_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT UNIQUE,
    balance DECIMAL(15,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- Bảng công nợ viện phí
CREATE TABLE Debts (
    debt_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT UNIQUE,
    debt_amount DECIMAL(15,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

INSERT INTO Patients
VALUES
(1, 'Nguyen Van A'),
(2, 'Nguyan Van B');

INSERT INTO Wallets(patient_id, balance)
VALUES
(1, 500000),
(2, 100000);

INSERT INTO Debts(patient_id, debt_amount)
VALUES
(1, 300000),
(2, 200000);


DELIMITER //

CREATE PROCEDURE ProcessPayment(
    IN p_patient_id INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_balance DECIMAL(15,2);
    DECLARE v_debt DECIMAL(15,2);
    -- BẮT LỖI HỆ THỐNG
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Giao dịch thất bại - Dữ liệu đã được hoàn tác' AS message;
    END;
    -- KIỂM TRA SỐ TIỀN HỢP LỆ

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Số tiền thanh toán phải lớn hơn 0';
    END IF;

    -- KHỞI TẠO TRANSACTION
    START TRANSACTION;

    -- LẤY SỐ DƯ VÍ

    SELECT balance
    INTO v_balance
    FROM Wallets
    WHERE patient_id = p_patient_id;

    -- LẤY KHOẢN NỢ

    SELECT debt_amount
    INTO v_debt
    FROM Debts
    WHERE patient_id = p_patient_id;

    -- KIỂM TRA SỐ DƯ

    IF v_balance < p_amount THEN
        ROLLBACK;
        SELECT 'Thanh toán thất bại - Số dư ví không đủ' AS message;
    ELSE
        -- TRỪ TIỀN TRONG VÍ
        UPDATE Wallets
        SET balance = balance - p_amount
        WHERE patient_id = p_patient_id;

        -- GIẢM CÔNG NỢ

        UPDATE Debts
        SET debt_amount = debt_amount - p_amount
        WHERE patient_id = p_patient_id;

        -- XÁC NHẬN GIAO DỊCH
        COMMIT;
        SELECT 'Thanh toán thành công' AS message;
    END IF;
END //

DELIMITER ;
-- 5. KIỂM THỬ TRƯỜNG HỢP HỢP LỆ
CALL ProcessPayment(1, 100000);
-- Kiểm tra dữ liệu sau thanh toán
SELECT * FROM Wallets;
SELECT * FROM Debts;
-- 6. KIỂM THỬ KHÔNG ĐỦ SỐ DƯ
CALL ProcessPayment(2, 500000);
-- 7. KIỂM THỬ SỐ TIỀN ÂM
CALL ProcessPayment(1, -50000);