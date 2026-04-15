-- Create procedure
CREATE PROCEDURE EMP_info
    @cus_id INT
AS
BEGIN
    SELECT e.emp_name, d.dept_name
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
    WHERE e.emp_id = @cus_id;
END






call emp_info(1)




DELIMITER //
CREATE PROCEDURE EMP_info(IN cus_id INT)
BEGIN
    SELECT e.emp_name, d.dept_name
    FROM employees e
    JOIN departments d 
      ON e.dept_id = d.dept_id
    WHERE e.emp_id = cus_id;
END //
DELIMITER ;

-- Call the procedure
CALL EMP_info(1);
