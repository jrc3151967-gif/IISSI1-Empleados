DELIMITER //

CREATE OR REPLACE PROCEDURE p_end_contract(p_employee_id INT, p_end_date DATE)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_end_date DATE;
    DECLARE v_manager_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN  
        ROLLBACK;
        RESIGNAL;
END;

    SELECT COUNT(*) INTO v_exists
    FROM employees
    WHERE employee_id = p_employee_id;

    IF v_exists =0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El empleado no existe';
    END IF;

    SELECT end_date, manager_id INTO p_end_date, v_manager_id
    FROM employees
    WHERE employee_id=p_employee_id;

    IF v_end_date IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT= 'El empleado ha terminado su contrato'

    START TRANSACTION;

    UPDATE employees
    SET manager_id=v_manager_id
    WHERE manager_id=p_employee_id
        AND end_date IS NULL;

    UPDATE employees
    SET end_date = p_end_date
    WHERE employee_id = p_employee_id;
    COMMIT;

END //
DELIMITER ;

DELIMITER // 

CREATE OR REPLACE FUNCTION f_num_subordinates(p_employee_id INT) RETURNS INT

BEGIN

    DECLARE v_total INT DEFAULT 0;

    SELECT COUNT(*) INTO v_total
    FROM employees
    WHERE manager_id= p_employee_id
        AND end_date IS NULL;

    RETURN v_total;
END//
DELIMITER;




-- 2

DELIMITER //
CREATE OR REPLACE PROCEDURE p_raise_department_salaries(p_department_id INT, p_percentage DOUBLE)

BEGIN   
    DECLARE v_active_employees INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN 
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_percentage IS NULL OR p_percentage <=0 OR p_percentage >10 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El porcentaje debe ser mayor que 0 y como mucho 10';
    END IF;