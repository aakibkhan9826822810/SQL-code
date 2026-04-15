-- creating a student table

create table Students_info(
StudentID int not null,
firstname varchar(50) not null,
lastname varchar(50),
gender varchar(6),
age int,
Date_of_birth date,
admission_date date,
mobile_number varchar(15)
);

-- inserting values 
INSERT INTO Students_info 
(StudentID, firstname, lastname, gender, age, Date_of_birth, admission_date, mobile_number) 
VALUES
(1, 'Aakib', 'Khan', 'Male', 18, '2005-01-15', '2023-06-01', '9876500001'),
(2, 'Sara', 'Ali', 'Female', 17, '2006-03-22', '2023-06-02', '9876500002'),
(3, 'Riya', 'Sharma', 'Female', 16, '2007-05-10', '2023-06-03', '9876500003'),
(4, 'Rohit', 'Sharma', 'Male', 18, '2005-09-12', '2023-06-04', '9876500004'),
(5, 'Zara', 'Khan', 'Female', 17, '2006-07-18', '2023-06-05', '9876500005'),
(6, 'Sikander', 'Raza', 'Male', 17, '2006-11-20', '2023-06-06', '9876500006'),
(1, 'Aakib', 'Khan', 'Male', 18, '2005-01-15', '2023-06-01', '9876500001'), 
(2, 'Sara', 'Ali', 'Female', 17, '2006-03-22', '2023-06-02', '9876500002'),
(9, 'Kajal', NULL, 'Female', 16, '2007-05-10', '2023-06-03', '9876500003'),    
(10, 'Virat', 'Kohli', NULL, 18, '2005-09-12', '2023-06-04', '9876500004'),  
(11, 'Sana', 'Khan', 'Female', NULL, NULL, '2023-06-05', '9876500005'),      
(12, 'Shikhar', 'Dhawan', 'Male', 17, '2006-11-20', NULL, '9876500006'),     
(13, 'Ranjeet', 'Kaur', 'Female', 16, '2007-02-28', '2023-06-07', '9876500007'),
(14, 'Axer', 'Patel', 'Male', 18, '2005-08-15', '2023-06-08', '9876500008'),
(15, 'Neha', 'Verma', 'Female', 17, '2006-09-12', '2023-06-09', '9876500009'),
(16, 'Amit', 'Gupta', 'Male', 18, '2005-12-20', '2023-06-10', '9876500010'),
(14, 'Axer', 'Patel', 'Male', 18, '2005-08-15', '2023-06-08', '9876500008'), 
(18, 'Sana', 'Khan', NULL, 17, '2006-06-30', '2023-06-11', '9876500011'),  
(19, 'Vikram', 'Singh', 'Male', 18, '2005-03-25', '2023-06-12', '9876500012'),
(15, 'Neha', 'Verma', 'Female', 17, '2006-09-12', '2023-06-09', '9876500009');

-- finding duplicates --------------------
-- -- With row number 

with temp as (select *,
row_number() over (partition by studentID) as rn
from students_info 
)
	select * from temp
	where rn > 1;

-- With group by checking how many duplicates are in table 
 
select StudentID, count(*) as num_dup
from students_info
group by StudentID 
having num_dup > 1;

-- with sub_query

select s1.*
from students_info s1
where s1.StudentID in (
	select s2.StudentID 
	from students_info s2
	group by StudentID 
	having count(*) > 1 )
order by s1.StudentID asc;

-- finding null values 

select * from students_info
where lastname is null; 


---- findind null with case 



