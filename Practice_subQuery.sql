--  Practice exists any and alll  
 
select emp_name
 from employees 
 where EXISTS (
 select dept_id 
 from departments d 
 where d.dept_id = 1
 );
 
 
 select emp_name
 from employees 
 where salary > any(
 select  avg(e2.salary)
 from employees e2
 group by e2.dept_id
 );
 
 
  select emp_name
 from employees 
 where salary > all(
 select  avg(e2.salary)
 from employees e2
 group by e2.dept_id
 );
  
  
  
  
 select emp_name
 from employees
 where salary > ( select avg(salary)
 from employees )
 
 
 
  select emp_name
 from employees
 where salary > all ( 
 	select avg(e2.salary)
	 from employees e2
	 group by e2.dept_id
	 )
	 
	 
 select emp_name
 from employees
 where salary > any ( 
 	select avg(e2.salary)
	 from employees e2
	 group by e2.dept_id
	 )
	 
	 
 select emp_name,salary
 from employees
 where salary in ( 
 	select avg(e2.salary)
	 from employees e2
	 group by e2.dept_id
	 )
	 
	 
/* List the names of employees and their salaries, but also include the average salary 
  for their respective departments in a new column. */

select e.emp_name,
	e.salary, 
	( select avg(e.salary) 
	from employees e 
	) as avg_salary
from employees e 
join departments d 
on d.dept_id = e.dept_id 
group by  e.emp_name, e.salary


select avg(e.salary),d.dept_name, d.dept_id 
from employees e 
join departments d 
on d.dept_id = e.dept_id 
group by d.dept_id 


 select e.emp_name,e.salary, t.dept_name , t.dept_avg 
 from employees e
join (select avg(e.salary) as DEPT_AVG,
 d.dept_name, d.dept_id
from employees e 
join departments d 
on d.dept_id = e.dept_id 
group by d.dept_id ) as t
on t.dept_id = e.dept_id 
order by dept_name asc;

 