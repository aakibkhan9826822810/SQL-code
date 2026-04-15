/* Program to create a sales table and update is using merge.
 * MySQL does not support the MERGE statement.
 * Instead, we use ON DUPLICATE KEY UPDATE to achieve similar result  */

-- creating a salses table 
 
create table sales (
	product_id int primary key,
	product_name varchar(50) not null,
	price decimal(10,2),
	quantity int 
	);
	
-- insert data into sales table 
	
insert into sales values
(101, 'Smartphone', 1500.54, 50),
(102, 'Laptop', 10000.80, 30),
(103, 'Bluetooth Headphones', 300.12, 100),
(104, 'Smartwatch', 750.65, 75),
(105, 'LED TV', 950.45, 20);

-- creating new sales table 
create table new_sales (
	product_id int primary key,
	product_name varchar(50) not null,
	price decimal(10,2),
	quantity int 
	);
	
-- insert data into new sales table
insert into new_sales values
(101, 'Smartphone', 1500.54, 10),
(102, 'Laptop', 10000.80, 5),
(106, 'PS5', 40000.75, 5),
(107, 'Iron', 500.00, 65),
(108, 'Microwave', 850.74, 30);

/* Different ways of using duplicate 
 * 1. With Manual data */

insert into sales (product_id,product_name,price,quantity) values
(101, 'Smartphone', 1500.54, 5)
on duplicate key update 
 quantity = quantity + values(quantity);


-- 2. With another table  

	INSERT INTO sales (product_id, product_name, price, quantity)
SELECT new.product_id, new.product_name, new.price, new.quantity
FROM new_sales
AS new
ON DUPLICATE KEY UPDATE
    quantity = sales.quantity + new.quantity;


	INSERT INTO sales 
SELECT new.product_id, new.product_name, new.price, new.quantity
FROM new_sales
AS new
ON DUPLICATE KEY UPDATE
    quantity = sales.quantity + new.quantity;
	
	
	INSERT INTO sales 
SELECT *
FROM new_sales
AS new
ON DUPLICATE KEY UPDATE
    quantity = sales.quantity + new.quantity;

	