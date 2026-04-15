-- A. ROW_NUMBER — unique row per partition

-- 1.	Assign a row number to each sale ordered by date for every customer.
select c.name,s.sale_id,row_number()over(partition by s.customer_id order by s.sale_date) as rn 
from customers c
join sales s
on c.customer_id = s.customer_id;

-- 2.	Retrieve the latest sale per customer using ROW_NUMBER() = 1.
with last_sale as(select c.name,s.sale_id,row_number()over(partition by s.customer_id order by s.sale_date desc) as rn 
from customers c
join sales s
on c.customer_id = s.customer_id)
select name,sale_id 
from last_sale
where rn = 1;

-- 3.	Get the first 3 sales of every customer (by date).
with last_sale as
	(select c.name,s.sale_id,s.sale_date,s.price,
		row_number()over(partition by s.customer_id order by s.sale_date asc) as rn 
	from customers c
	join sales s
	on c.customer_id = s.customer_id)
select name,sale_id,sale_date,price
from last_sale
where rn < 4
order by name asc;

-- 4.	List the most recent sale for each store.
with d as (
	select s.sale_id,s.sale_date,s.store_id,row_number()over(partition by s.store_id order by s.sale_date desc) as rn 
	from sales s
		)
select sale_id,sale_date,store_id
from d 
where rn =1
order by store_id asc;

-- 5.	Find the top 5 most expensive products sold per category.
with d as (
	select p.product_id,p.product_name,s.price,p.category,
		row_number()over(partition by p.category  order by s.price desc) as rn 
	from sales s
	join products p
	on s.product_id = p.product_id 
		)
select category,product_id,product_name,price
from d 
where rn <6
order by category  asc;

-- 6.	For each customer, show their second purchase using ROW_NUMBER.
with second_sale as(
	select c.name,s.sale_id,s.sale_date,row_number()over(partition by s.customer_id order by s.sale_date asc) as rn 
from customers c
join sales s
on c.customer_id = s.customer_id)
select name,sale_id,sale_date
from second_sale
where rn = 2;

-- 7.	Find each customer's earliest sale in each month.
with second_sale as(
	select c.name,s.sale_id,month(s.sale_date) as month ,
		row_number()over(partition by month(s.sale_date),s.customer_id order by s.sale_date asc) as rn 
	from customers c
	join sales s
	on c.customer_id = s.customer_id
	)
select name,sale_id,month
from second_sale
where rn = 1
order by name asc, month asc;

-- 8.	Select the most recent 10 sales overall (no LIMIT, use window).
with rec as (
	select sale_id,customer_id,product_id,quantity*price as amount,sale_date,
		row_number()over(order by sale_date desc) as rn
	from sales
		)
select sale_id,customer_id,product_id, amount,sale_date
from rec
where rn <11
order by sale_date desc;

-- 9.	For each store, identify the top 2 performing products by revenue.
with top as (
	select store_id,product_id,Sum(quantity*price) as amount,
		row_number()over(partition by store_id order by Sum(quantity*price) desc ) as rn
	from sales
	group by store_id,product_id
		)
select store_id,product_id, amount
from top
where rn <3
order by store_id;

-- 10.	Show the most recent order for each city.
with recent as (
	select c.city,s.sale_id,c.name,s.product_id,s.quantity*s.price as amount,
		row_number()over(partition by c.city order by sale_date desc) as rn,sale_date
	from sales s 
	join customers c 
	on s.customer_id = c.customer_id
		)
select r.city,r.sale_id,r.name,p.product_name,r.amount,r.sale_date 
from recent r
join products p 
on p.product_id = r.product_id 
where rn = 1;

-- B. RANK / DENSE_RANK — handling ties

-- 11.	Rank customers by total revenue in descending order.
with cust as 
	(select c.name,sum(s.quantity * s.price) as total_revanue,c.customer_id
	from customers c
	join sales s
	on c.customer_id = s.customer_id
	group by c.customer_id,c.name )
select *,rank()over(order by total_revanue desc) as rk
from cust ;

-- 12.	Rank products by total quantity sold.
with pro as (
	select product_id,sum(quantity ) as total_sale
	from sales
	group by product_id 
		)
select p.product_id,p2.product_name,p.total_sale,
	rank()over(order by p.total_sale desc) as rnk
from pro p
join products p2 
on p.product_id = p2.product_id;

-- 13.	For each store, rank products by sales count.
with dot as (
	select s.store_id,p.product_name,p.product_id,sum(s.quantity) as sales_count
	from sales s 
	join products p 
	on s.product_id = p.product_id 
	group by s.store_id,p.product_name,p.product_id
		)
select *,rank()over(partition by store_id order by sales_count desc) as rnk
from dot;

-- 14.	Find customers who share the same top revenue rank.
with dot as (
	select s.customer_id ,SUM(s.quantity * s.price ) as revenue,
		rank()over(order by SUM(s.quantity * s.price ) desc) as rnk
	from sales s
	group by s.customer_id 
		)
select r1.customer_id,r1.revenue,r1.rnk 
from dot r1 
join dot r2
on r1.rnk = r2.rnk  and r1.customer_id <> r2.customer_id; 

-- 15.	Compare results of RANK() vs DENSE_RANK() for tied values.
	select s.customer_id ,SUM(s.quantity * s.price ) as revenue,
		rank()over(order by SUM(s.quantity * s.price ) desc) as rnk,
		dense_rank()over(order by SUM(s.quantity * s.price ) desc) as den_rnk
	from sales s
	group by s.customer_id; 

-- 16.	Rank each city’s customers by total purchase amount.
select c.city, s.customer_id,sum(s.quantity * s.price ) as purchase_amount,
	rank()over(partition by c.city order by sum(s.quantity * s.price ) desc) as rnk
from sales s
join customers c
on c.customer_id = s.customer_id 
group by c.city, s.customer_id;

-- 17.	Rank each region’s stores by monthly sales total.
with MS as (
	select store_id,DATE_FORMAT(sale_date, '%M') as month,sum(quantity) as total_sales,month(sale_date) as num
	from sales
	group by store_id,DATE_FORMAT(sale_date, '%M'),month(sale_date)
		)
select s.region, m.store_id,m.month,m.total_sales,
	rank()over(partition by s.region order by m.total_sales desc) as rnk
from ms m
join stores s
on m.store_id = s.store_id 
order by s.region asc,m.num asc;

-- 18.	Identify top 3 ranked stores by yearly sales.
with top as (
	select date_format(sale_date,'%Y')as year, store_id, sum(quantity)as total_sale,
		rank()over(partition by date_format(sale_date,'%Y') order by sum(quantity) desc) as rnk
	from sales
	group by store_id,year )
select * from top where rnk <= 3 order by year asc;

-- 19.	Find the most sold product per category (rank = 1).
with top as (
	select p.category,p.product_name,sum(s.quantity)as total_sale,
		rank()over(partition by p.category order by sum(s.quantity) desc ) as rnk
	from sales s
	join products p 
	on s.product_id = p.product_id 
	group by p.category,p.product_name
		)
select category,product_name,total_sale 
from top 
where rnk = 1;

-- 20.	Rank products within each brand by average sale price.
select p.brand, p.product_id,round(avg(price),2) as avg_price,
	rank()over(partition by p.brand order by avg(price) desc) as rnk
from sales s 
join products p 
on s.product_id = p.product_id 
group by p.brand,p.product_id ;

-- C. Aggregates with OVER() — Running totals, moving averages, etc.

-- 21.	Compute cumulative revenue per customer ordered by sale date.
select s.customer_id, c.name,s.sale_date, s.quantity*s.price as amount,
	sum(s.quantity*s.price)over(partition by s.customer_id order by sale_date) as revenue
from sales s 
join customers c 
on s.customer_id = c.customer_id;

-- 22.	Calculate running total quantity sold per product.
select p.product_id,p.product_name,s.quantity,s.sale_date,
	sum(s.quantity)over(partition by product_id order by sale_date) as total
from products p
join sales s 
on s.product_id = p.product_id;

-- 23.	Show total sales to date for each store.
select store_id, sale_date,
	sum(quantity * price)over(partition by store_id order by sale_date asc) as total
from sales;

-- 24.	Compute monthly running total revenue per region.
with total as (
	select MONTHname(s.sale_date) as month,sum(s.quantity * s.price)as revene,month(s.sale_date )as num, t.region
	from  sales s
	join stores  t
	on s.store_id = t.store_id 
	group by MONTHname(sale_date),num,t.region)
select region,month,revene,
	sum(revene)over(partition by region  order by num asc) as running_revenue
from total 

-- 25.	Calculate cumulative count of customers joined by month.
with total as (
	select 
		DATE_FORMAT(join_date,'%m-%Y') as month,
		count(customer_id )as Count_cust
	from  customers 
	group by month)
select month,Count_cust,
	sum(Count_cust)over(order by month asc) as running_count
from total 

-- 26.	Find running total sales by city ordered by date.
with run as (
	select c.city, s.sale_date, sum(s.quantity) as total_sale
	from customers c 
	join sales s 
	on c.customer_id = s.customer_id 
	group by c.city,s.sale_date
		)
select *,sum(total_sale)over(partition by city order by sale_date asc) as running_total_sale
from run
order by city;

-- 27.	Compute total sales per category and show along each product.
with run as (
	select p.city, s.sale_date, sum(s.quantity) as total_sale
	from products p 
	join sales s 
	on c.customer_id = s.customer_id 
	group by c.city,s.sale_date
		)
select *,sum(total_sale)over(partition by city order by sale_date asc) as running_total_sale
from run
order by city;

-- D. LAG — compare with previous value

-- 31.	Compare each sale amount with the previous sale of the same customer.
select c.name,s.sale_id,s.sale_date,s.price,
		lag(price)over(partition by s.customer_id order by s.sale_date  asc) as Pre_price
	from customers c
	join sales s
	on c.customer_id = s.customer_id;
	
-- 32.	Find difference between current and previous order amounts.
select c.name,s.sale_id,s.sale_date,s.price,
		lag(price)over(partition by s.customer_id order by s.sale_date  asc) as Pre_price,
		s.price - lag(price)over(partition by s.customer_id order by s.sale_date  asc) as diff__price
	from customers c
	join sales s
	on c.customer_id = s.customer_id;

-- 33.	Find customers whose sales decreased from last order.
with cust as (select c.name,s.sale_id,s.sale_date,s.price,
		lag(price)over(partition by s.customer_id order by s.sale_date  asc) as Pre_price
	from customers c
	join sales s
	on c.customer_id = s.customer_id)
select  *
from cust
where pre_price > price;

-- 34.	Calculate days gap between consecutive purchases per customer.
with days as (
	select c.customer_id,c.name,s.sale_date,
		lag(s.sale_date)over(partition by s.customer_id order by s.sale_date asc) as pre_date
	from sales s
	join customers c 
	on c.customer_id = s.customer_id )
select customer_id,name,sale_date,pre_date,
	coalesce(DATEDIFF(sale_date,pre_date ),0) as diff_in_days
from days

-- 35.	Show each store’s daily revenue difference compared to previous day.
with reve as (
	Select store_id, sale_date, sum(quantity * price) as revenue
	from sales s
	group by store_id,sale_date	)
select store_id,sale_date,revenue,lag(revenue)over(partition by store_id order by sale_date asc) as pre_revenue,
	revenue - lag(revenue)over(partition by store_id order by sale_date asc) as diff_revenue
from reve
order by store_id asc;

-- 



SELECT user, host FROM mysql.user; 
SHOW PROCESSLIST;


create user 'cola'@'localhost' IDENTIFIED by '8520';
FLUSH privileges;


GRANT insert  ON db.* TO 'cola'@'localhost';
FLUSH PRIVILEGES;

revoke ALL PRIVILEGES ON db.* from 'cola'@'localhost';

drop user 'cola'@'localhost';


 select name,city from customers where city ='Pune' limit 20;
 
 
 
 
 
 
 select count(distinct s.sale_id)
 from sales s 
 
 
 
 
