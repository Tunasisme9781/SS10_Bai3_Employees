-- BÀI 3: QUẢN LÝ AUDIT TRAIL NHÂN VIÊN BẰNG TRIGGER

-- tạo schema
CREATE SCHEMA ss10_bai3;

-- tạo bảng employees
CREATE TABLE ss10_bai3.employees (
                                     id SERIAL PRIMARY KEY,
                                     name VARCHAR(100) NOT NULL,
                                     position VARCHAR(100),
                                     salary NUMERIC(12,2)
);

-- tạo bảng employees_log
CREATE TABLE ss10_bai3.employees_log (
                                         log_id SERIAL PRIMARY KEY,
                                         employee_id INT,
                                         operation VARCHAR(10),
                                         old_data TEXT,
                                         new_data TEXT,
                                         change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- thêm dữ liệu mẫu employees
INSERT INTO ss10_bai3.employees(name, position, salary)
VALUES
    ('Nguyen Van A', 'Developer', 15000000),
    ('Tran Thi B', 'Tester', 12000000),
    ('Le Van C', 'Manager', 25000000),
    ('Pham Thi D', 'Designer', 14000000),
    ('Hoang Van E', 'BA', 18000000);

SELECT * FROM ss10_bai3.employees;

-- tạo function ghi log insert
CREATE OR REPLACE FUNCTION fn_after_insert_employee()
    RETURNS TRIGGER AS
$$
BEGIN

    INSERT INTO ss10_bai3.employees_log(
        employee_id,
        operation,
        old_data,
        new_data
    )
    VALUES(
              NEW.id,
              'INSERT',
              NULL,

              'Name: ' || NEW.name ||
              ', Position: ' || NEW.position ||
              ', Salary: ' || NEW.salary
          );

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

-- tạo trigger insert
CREATE OR REPLACE TRIGGER trg_after_insert_employee
    AFTER INSERT
    ON ss10_bai3.employees
    FOR EACH ROW
EXECUTE FUNCTION fn_after_insert_employee();

-- test insert
INSERT INTO ss10_bai3.employees(name, position, salary)
VALUES('Nguyen Van F', 'DevOps', 17000000);

SELECT * FROM ss10_bai3.employees_log;

-- tạo function ghi log update
CREATE OR REPLACE FUNCTION fn_after_update_employee()
    RETURNS TRIGGER AS
$$
BEGIN

    INSERT INTO ss10_bai3.employees_log(
        employee_id,
        operation,
        old_data,
        new_data
    )
    VALUES(
              NEW.id,
              'UPDATE',

              'Name: ' || OLD.name ||
              ', Position: ' || OLD.position ||
              ', Salary: ' || OLD.salary,

              'Name: ' || NEW.name ||
              ', Position: ' || NEW.position ||
              ', Salary: ' || NEW.salary
          );

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

-- tạo trigger update
CREATE OR REPLACE TRIGGER trg_after_update_employee
    AFTER UPDATE
    ON ss10_bai3.employees
    FOR EACH ROW
EXECUTE FUNCTION fn_after_update_employee();

-- test update
UPDATE ss10_bai3.employees
SET salary = 20000000
WHERE id = 2;

SELECT * FROM ss10_bai3.employees_log;

-- tạo function ghi log delete
CREATE OR REPLACE FUNCTION fn_after_delete_employee()
    RETURNS TRIGGER AS
$$
BEGIN

    INSERT INTO ss10_bai3.employees_log(
        employee_id,
        operation,
        old_data,
        new_data
    )
    VALUES(
              OLD.id,
              'DELETE',

              'Name: ' || OLD.name ||
              ', Position: ' || OLD.position ||
              ', Salary: ' || OLD.salary,

              NULL
          );

    RETURN OLD;

END;
$$ LANGUAGE plpgsql;

-- tạo trigger delete
CREATE OR REPLACE TRIGGER trg_after_delete_employee
    AFTER DELETE
    ON ss10_bai3.employees
    FOR EACH ROW
EXECUTE FUNCTION fn_after_delete_employee();

-- test delete
DELETE FROM ss10_bai3.employees
WHERE id = 3;

SELECT * FROM ss10_bai3.employees_log;

-- kiểm tra dữ liệu cuối
SELECT * FROM ss10_bai3.employees;

SELECT * FROM ss10_bai3.employees_log;

