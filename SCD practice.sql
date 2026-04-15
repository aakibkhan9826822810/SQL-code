-- create a source table 
create table customers (
customer_id varchar(5) primary key,
name varchar(10) not null,
phone_number varchar(10) check (LENGTH(phone_number) = 10),
Email varchar(30) check (email like '%@%'),
city varchar(30)
);


-- insert data in table 
INSERT INTO customers (customer_id, name, phone_number, email, city) VALUES
('C001', 'Aakib', '9876543210', 'aakib562@gmail.com', 'Bhopal'),
('C002', 'Aatif', '8765432109', 'aatif586@gmail.com', 'Indore'),
('C003', 'javed', '9123456789', 'javed.khan895@gmail.com', 'Ranchi'),
('C004', 'anas', '7890123456', 'Sanas@outlook.com', 'Mumbai'),
('C005', 'faizan', '6987654321', 'faiz856@outlook.com', 'Pune');

select * from customers;

-- create a type 0 & type 1 dimention table 
create table customers_dim (
customer_id varchar(5) primary key,
name varchar(10) not null,
phone_number varchar(10) check (LENGTH(phone_number) = 10),
Email varchar(30) check (email like '%@%'),
city varchar(30)
);



-- in type 1 we add new records and update old records without keeping history
insert into customers_dim (customer_id, name, phone_number, email, city)
select customer_id, name, phone_number, email, city
from customers as c
on DUPLICATE key update
    email = c.email,
    city = c.city;

select * from customers_dim;



-- insert new record in customer table and update javed faizan records
INSERT INTO customers (customer_id, name, phone_number, email, city) VALUES
('C006', 'Abdullah', '9876543210', 'Adb986@gmail.com', 'Chennai'),
('C007', 'Ubesh', '8765432109', 'ubesh86@gmail.com', 'Indore');

update customers c 
set city = 'West Bangal'
where c.customer_id = 'C003';

update customers c 
set email = 'faiz856@gmail.com'
where c.customer_id = 'C005';


-- create type 2 dimention table 
create table customers_dim_2 (
id int auto_increment primary key,
customer_id varchar(5),
name varchar(10) not null,
phone_number varchar(10) check (LENGTH(phone_number) = 10),
Email varchar(30) check (email like '%@%'),
city varchar(30) not null,
start_date datetime default CURRENT_TIMESTAMP(),
end_date datetime default null,
is_active boolean default True
);

-- insert value in type 2 
insert into customers_dim_2 (customer_id, name, phone_number, email, city)
select customer_id, name, phone_number, email, city
from customers; 

-- update old records
update customers_dim_2 d
join customers c
on c.customer_id = d.customer_id 
set d.end_date = current_timestamp(), is_active = false
where is_active = True and d.phone_number != c.phone_number 

-- insert new records 
insert into customers_dim_2 (customer_id, name, phone_number, email, city,start_date, end_date, is_active)
select c.customer_id, c.name, c.phone_number, c.email, c.city,CURRENT_TIMESTAMP, null, true
from customers_dim_2 d 
right join customers c
on c.customer_id = d.customer_id and is_active = True
where d.customer_id is null or d.phone_number != c.phone_number;

-- update table
update customers c 
set phone_number = '8876553210'
where c.customer_id = 'C003';


select * from customers_dim_2;

