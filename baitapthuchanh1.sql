DROP DATABASE IF EXISTS BankDB;
CREATE DATABASE BankDB;
USE BankDB;

CREATE TABLE account (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    balance DECIMAL(10,2) NOT NULL
);

INSERT INTO account(full_name, balance)
VALUES
('Nguyễn Văn A', 1000),
('Phạm Thị B', 800);

START TRANSACTION;

INSERT INTO account(full_name, balance)
VALUES
('Lê Văn C', 500),
('Trần Thị D', 300);

ROLLBACK;

SELECT * FROM account;


DELIMITER //

CREATE PROCEDURE sp_transfer_money(
    IN p_sender_id INT,
    IN p_receiver_id INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN

    DECLARE v_balance DECIMAL(10,2);

    START TRANSACTION;

    UPDATE account
    SET balance = balance + p_amount
    WHERE account_id = p_receiver_id;

    UPDATE account
    SET balance = balance - p_amount
    WHERE account_id = p_sender_id;
    
    SELECT balance
    INTO v_balance
    FROM account
    WHERE account_id = p_sender_id;

    IF v_balance < 50 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Giao dich that bai: So du toi thieu phai con 50!';

    ELSE
        COMMIT;
    END IF;
END //
DELIMITER ;

CALL sp_transfer_money(1, 2, 200);

CALL sp_transfer_money(1, 2, 760);

SELECT * FROM account;
