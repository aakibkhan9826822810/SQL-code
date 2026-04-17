-- check schema of the table 
describe dirty_cafe_sales;

-- create a copy of a table 
CREATE TABLE clean_cafe_sales (
   transaction_id varchar(50),
  item varchar(50),
  quantity varchar(50),
  price_per_unit varchar(50),
  total_spent varchar(50),
  payment_method varchar(50),
  Location varchar(50),
  transaction_date varchar(50)
)

insert into clean_cafe_sales
select * from dirty_cafe_sales ;

-- print sample data
select * from dirty_cafe_sales dcs 
limit 10;

-- check null count 
select 
sum(case when transaction_id is null then 1 else 0 end) as trans_count,
sum(case when item is null or item ="" then 1 else 0 end) as item_count,
sum(case when quantity is null or quantity ="" then 1 else 0 end) as quantity_count,
sum(case when price_per_unit is null or price_per_unit ="" then 1 else 0 end) as price_count,
sum(case when total_spent is null or total_spent ="" then 1 else 0 end) as spent_count,
sum(case when payment_method is null  or payment_method =""then 1 else 0 end) as payment_count,
sum(case when location is null or location ="" then 1 else 0 end) as location_count,
sum(case when transaction_date is null or transaction_date ="" then 1 else 0 end) as date_count
from clean_cafe_sales;

-- check duplicate
with dup as (
select count(d.transaction_id) as count, d.transaction_id
from clean_cafe_sales d
group by d.transaction_id  )
select * from dup
where count > 1;


-- correct the date type
-- first change wrong and blank value in NUll
-- for price
UPDATE clean_cafe_sales
SET price_per_unit = NULL
WHERE price_per_unit IN ('UNKNOWN', 'ERROR', '');

-- for quantity
UPDATE clean_cafe_sales
SET Quantity = NULL
WHERE Quantity IN ('UNKNOWN', 'ERROR', '');

-- for quantity
UPDATE clean_cafe_sales
SET total_spent = NULL
WHERE total_spent IN ('UNKNOWN', 'ERROR', '');

-- check updates were done or not 
select * from clean_cafe_sales
where quantity in ('UNKNOWN', 'ERROR','') or
	price_per_unit in ('UNKNOWN', 'ERROR','') or
	total_spent in ('UNKNOWN', 'ERROR','');


-- check consistency in items and handle missing or wrong values
select distinct item from clean_cafe_sales;

-- check with value has wrong value has what data 
select * from clean_cafe_sales c
where item in ('UNKNOWN', 'ERROR','',null)

-- due to limited menu with price fill item name 
update 
set item = 'Coffee'
where price

 