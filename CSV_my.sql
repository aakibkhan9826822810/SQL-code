create table customers(
cus_id int primary key,
name varchar(100),
Email varchar(100),
city varchar(100)
);

load data local infile 'E:/IMPFile/customers.csv'
into table customers 
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(cus_id, name, email, city); 

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;



