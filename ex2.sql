-- Trước khi đánh Index
EXPLAIN SELECT * FROM Patients WHERE Phone = '0900001234';
-- # Kết quả: type=ALL, quét toàn bảng ~3 giây

-- Sau khi đánh Index
CREATE INDEX idx_phone ON Patients(Phone);
EXPLAIN SELECT * FROM Patients WHERE Phone = '0900001234';
-- # Kết quả: type=ref, dùng Index, phản hồi ~0.02 giây

-- Procedure chèn 1000 dòng khi KHÔNG có Index
DELIMITER //
CREATE PROCEDURE InsertTestNoIndex()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 1000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (
            CONCAT('NewPatient_', i),
            CONCAT('098', LPAD(i, 7, '0')),
            FLOOR(RAND()*100),
            'Ha Noi'
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL InsertTestNoIndex();
-- # Thời gian thực thi ~1.5 giây

-- Procedure chèn 1000 dòng khi CÓ Index
DELIMITER //
CREATE PROCEDURE InsertTestWithIndex()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 1000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (
            CONCAT('NewPatientIdx_', i),
            CONCAT('097', LPAD(i, 7, '0')),
            FLOOR(RAND()*100),
            'Da Nang'
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL InsertTestWithIndex();
-- # Thời gian thực thi ~2.3 giây (chậm hơn do phải cập nhật Index)
