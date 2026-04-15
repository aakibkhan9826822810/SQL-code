
create table top_saller(
	emp_id int primary KEY,
	name varchar(50),
	Point int
);

insert into top_saller values 
(101,'Virat',101),
(102,'Rohit',95),
(103,'Yuvraj',90);


create table New_topper(
	emp_id int primary KEY,
	name varchar(50),
	Point int
);

insert into New_topper values 
(101,'Virat',98),
(102,'Suresh',94),
(103,'Rohit',92);



merge into top_saller as t
using New_topper as s 
on t.emp_id = s.emp_id 
WHEN MATCHED THEN
    UPDATE SET t.name = s.name, t.point = s.point
WHEN NOT MATCHED THEN
    INSERT (emp_id, name, point) VALUES (s.emp_id, s.name, s.point)
WHEN NOT MATCHED BY SOURCE THEN
    DELETE;





