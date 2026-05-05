create database hospital;
use hospital;

create table patients (
    full_name varchar(100),
    phone varchar(15),
    age int,
    address varchar(255)
);

DELIMITER //
CREATE PROCEDURE SeedPatients()
BEGIN
	DECLARE i INT DEFAULT 1;
    WHILE i <= 500000 DO 
		INSERT INTO patients (full_name, phone, age, address)
		VALUES (CONCAT('patient ', i), CONCAT('090', i), FLOOR(RAND()*100), 'Ho Chi Minh City');
        SET i = i + 1;
	END WHILE;
END //
DELIMITER ;
CALL SeedPatients();

explain select phone from patients where phone like '090%';
-- possible_keys, key là NULL, extra hiển thị using where

create index idx_patient on patients(phone);
-- possible_keys và key thành idx_patient, extra hiển thị using where và using index 


-- script INSERT 1000 dòng
DELIMITER //
CREATE PROCEDURE BenchmarkInsert(IN table_name VARCHAR(50))
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE start_time DATETIME(6);
    DECLARE end_time DATETIME(6);
    SET start_time = NOW(6);
    START TRANSACTION;
    WHILE i <= 1000 DO
        SET @sql = CONCAT(
            'INSERT INTO ', table_name, ' (full_name, phone, age, address) VALUES (',
            QUOTE(CONCAT('patient ', i)), ',',
            QUOTE(CONCAT('090', i)), ',',
            FLOOR(RAND()*100), ',',
            QUOTE('Ho Chi Minh City'),
            ')'
        );
        PREPARE stmt FROM @sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
        SET i = i + 1;
    END WHILE;
    COMMIT;
    SET end_time = NOW(6);
    SELECT table_name AS table_tested,
           TIMESTAMPDIFF(MICROSECOND, start_time, end_time)/1000 AS duration_ms;
END //
DELIMITER ;

-- Không có INDEX => nhanh hơn
-- có index => chậm hợn do: phải cập nhập B-tree mỗi lần index, có thể gây page split.