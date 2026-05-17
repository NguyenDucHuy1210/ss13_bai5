CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Services (
    service_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL
);

CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Service_Usages (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    service_id INT NOT NULL,
    actual_price DECIMAL(18,2) DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (service_id) REFERENCES Services(service_id)
);

INSERT INTO Patients VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO Services VALUES
(1, 'Sieu am o bung', 200000),
(2, 'Xet nghiem mau', 150000),
(3, 'Chup X-Quang', 250000);

INSERT INTO Wallets VALUES
(1, 500000, 'Active'),
(2, 50000, 'Active'),
(3, 1000000, 'Inactive');

DELIMITER //

CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN

    DECLARE v_service_price DECIMAL(18,2);
    DECLARE v_wallet_balance DECIMAL(18,2);
    DECLARE v_wallet_status VARCHAR(20);

    SELECT price
    INTO v_service_price
    FROM Services
    WHERE service_id = NEW.service_id;

    SELECT balance, status
    INTO v_wallet_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = NEW.patient_id;

    IF v_wallet_status = 'Inactive' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: Vi tra truoc dang bi khoa';

    ELSEIF v_wallet_balance < v_service_price THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: So du vi khong du de thanh toan';
    ELSE
        SET NEW.actual_price = v_service_price;
        UPDATE Wallets
        SET balance = balance - v_service_price
        WHERE patient_id = NEW.patient_id;
    END IF;
END //
DELIMITER ;

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    1,
    2
);

SELECT *
FROM Wallets
WHERE patient_id = 1;
SELECT *
FROM Service_Usages;
INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    3,
    1
);

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    2,
    1
);