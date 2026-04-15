/* Working with API and mimic datapipe line */

-- Create a table for data extraction 

CREATE TABLE ex_salesData (
	transaction_id INTEGER primary key,
	customer_id INTEGER NULL,
	customer_name VARCHAR(50) NULL,
	email VARCHAR(50) NULL,
	purchase_date VARCHAR(50) NULL,
	product_id INTEGER NULL,
	category VARCHAR(50) NULL,
	price REAL NULL,
	quantity INTEGER NULL,
	total_amount REAL NULL
);


-- Create a table for importing data

CREATE TABLE Im_salesData (
	transaction_id INT primary key,
	customer_id INT,
	customer_name VARCHAR(50),
	email VARCHAR(50) not null ,
	purchase_date date not null,
	product_id int,
	category VARCHAR(50),
	price decimal(10,2) ,
	quantity int,
	total_amount decimal(10,2),
	IMP_time datetime default CURRENT_TIMESTAMP()
);



truncate table im_salesData;






