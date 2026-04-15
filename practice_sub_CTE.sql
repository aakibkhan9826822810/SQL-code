-- Employees Table
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    dept_id INT,
    salary float,
    manager_id INT,
    hire_date DATE
);

-- Departments Table
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

-- Insert sample departments
INSERT INTO departments VALUES
(1, 'HR'),
(2, 'IT'),
(3, 'Finance'),
(4, 'Marketing');

-- Insert sample employees
INSERT INTO employees VALUES
(101, 'Alice', 1, 50000, NULL, '2015-01-10'),
(102, 'Bob', 2, 60000, 101, '2016-03-15'),
(103, 'Charlie', 2, 70000, 102, '2017-06-20'),
(104, 'David', 3, 80000, 101, '2018-09-25'),
(105, 'Eva', 3, 75000, 104, '2019-12-01'),
(106, 'Frank', 4, 55000, 101, '2020-05-10'),
(107, 'Grace', 2, 90000, 102, '2021-07-14'),
(108, 'Hank', 4, 40000, 106, '2022-02-18');


-- Show all employees with their department names.
select e.emp_name, d.dept_name 
from employees e 
join departments d 
on d.dept_id = e.dept_id; 

-- 2.	Find employees hired after 2018.
select emp_name, hire_date 
from employees 
where year(hire_date ) > 2018;

-- 3.	Get the highest salary in each department
select d.dept_name,  max(e.salary) as highst_salary
from employees e
join departments d
on d.dept_id = e.dept_id 
group by (d.dept_name );

-- 4.	Count employees in each department.
select d.dept_name,  count(e.emp_name) as total_members
from employees e
join departments d
on d.dept_id = e.dept_id 
group by d.dept_name, d.dept_id ;

-- 5.	Show employees whose salary is above the company average.
select emp_name, salary
from employees e
where salary > ( select AVG(salary) from employees);

-- ----------------------- Subquery Practice ------------------------------------------------------------------------------
-- 1.	Find employees earning more than Bob.
select emp_name, salary
from employees e
where salary > ( select salary from employees where emp_name = "Bob");

-- 2.	Find employees working in the same department as Charlie.
select emp_name
from employees e
where dept_id = ( select dept_id from employees where emp_name = "Charlie");

-- 3.	Find employees whose salary is above their department’s average salary.
select e.emp_name, d.dept_name
from employees e
join departments d
on d.dept_id = e.dept_id 
where e.salary > (
	select avg(e.salary)
	from employees e
	group by e.dept_id
	);

-- 4.	Find the department with the maximum number of employees.
SELECT d.dept_name
FROM departments d
JOIN (
    SELECT dept_id, COUNT(*) AS emp_count
    FROM employees
    GROUP BY dept_id
) t ON d.dept_id = t.dept_id
WHERE t.emp_count = (
    SELECT MAX(emp_count)
    FROM (
        SELECT COUNT(*) AS emp_count
        FROM employees
        GROUP BY dept_id
    ) x
);

-- 5.	Get employees whose salary is in the top of the company.
select emp_name 
from employees 
order by salary desc 
limit 3;

select emp_name, salary
from employees
where salary in (
    select salary 
    from (
        select distinct salary 
        from employees
        order by salary desc
        limit 3
    ) as t
);


------- window function ---------------------------------------

-- 1.	Show each employee’s salary along with the average salary of their department.
select e.emp_name,d.dept_name, e.salary,
round(avg(e.salary) over(partition by d.dept_id ),2) as avg_dept_salary
from employees e 
join departments d 
on d.dept_id = e.dept_id ;


-- 2.	Rank employees by salary within each department.
select e.emp_name,d.dept_name, e.salary,
rank() over(partition by d.dept_id order by salary asc) as rn
from employees e 
join departments d 
on d.dept_id = e.dept_id;

-- 3.	Find the cumulative salary of employees ordered by hire_date.
select emp_name, salary,
sum(salary) over(order by hire_date ) as sum,
hire_date
from employees;

-- 4.	Get the difference between an employee’s salary and the average salary of their department.
select e.emp_name,d.dept_name, e.salary,
round(avg(e.salary) over(partition by d.dept_id ),2) as avg_dept_salary,
round(avg(e.salary) over(partition by d.dept_id ),2) - e.salary as diff
from employees e 
join departments d 
on d.dept_id = e.dept_id;

-- 5.	For each department, find the highest-paid employee using ROW_NUMBER().
select e.emp_name,d.dept_name, e.salary,
row_number() over(partition by d.dept_id order by salary desc) as rn
from employees e 
join departments d 
on d.dept_id = e.dept_id