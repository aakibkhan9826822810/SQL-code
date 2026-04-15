-- Creating a department table 
create table departments (
dept_ID int primary key,
Dept_name varchar(15) not null
);

-- inserting data into departments 
insert into departments values 
(101,'HR'),
(102,'Sales'),
(103,'marketing'),
(104,'IT');

-- creating a Employee table 
create table employees (
emp_ID int primary key,
emp_name varchar(50) not null,
emp_Email varchar(50) unique,
Dept_id int,
join_date date not null,
Salary int
);


-- inserting data into employees 
insert into employees values
(1001,'David Warner','David123@gmail.com',101, '2017-12-02' ,90000),
(1002,'Shane Watson','Shane.watson@gmail.com',102, '2018-11-20' ,70000),
(1003,'David Malan','DavidM568@gmail.com',102,'2018-09-25',65000),
(1004,'Jos Butler','Butler986@gmail.com',103,'2020-07-04',80000),
(1005,'Sam Curren','sam561@gmail.com',103,'2024-05-26',50000),
(1006,'Micheal Stark','Micheal852@gmail.com',103,'2021-08-23',65000),
(1007,'Pat Cummins','Pat.cummins52@gmail.com',104,'2019-06-15',75000),
(1008,'Jos Hazelwood','JosH567@gmail.com',104,'2022-10-18',60000);


-- Find the highest paid employee(s) in each department
 with jd as (
select max(salary) as Max_salary
from employees 
group by Dept_id  )

select e.emp_name, e.Salary, d.Dept_name 
from employees e
join departments d 
on d.dept_id = e.Dept_id
join jd 
on jd.max_salary = e.salary;

with wf as (
select e.Emp_name, e.salary, d.Dept_name ,
rank()over(partition by e.dept_id order by e.salary desc) as rn
from employees e
join departments d 
on d.dept_id = e.Dept_id
)
select emp_name, salary, dept_name
from wf
where rn = 1;

-- Show employees earning above the company average salary
with cte as ( 
select AVG(e.salary) as avg_salary, e.dept_id,d.Dept_name
from employees e 
join departments d 
on d.dept_id = e.Dept_id
group by e.dept_ID 
)
select e.emp_name,e.salary,a.avg_salary,a.dept_name 
from employees e 
join cte a
on a.dept_id = e.dept_id
where a.avg_salary < e.Salary;


-- List employees along with their department name and how long they have been working (in years)
select 
	e.emp_name,
	d.dept_name,
	e.join_date,
	year(CURRENT_DATE()) - year(Join_date) as exp
from employees e 
join departments d 
on d.dept_ID = e.Dept_id;


-- Find the average salary of employees who joined before 2020.
with Emp as (
	select emp_name,salary,Join_date
	from employees 
	where year(Join_date) < 2020
)
select avg(salary) from emp;





