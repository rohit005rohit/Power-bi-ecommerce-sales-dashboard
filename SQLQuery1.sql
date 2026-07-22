-- Profiling report 
exec sp_help ecommerce_sales_data
select * from ecommerce_sales_data

select count(*) as total_rows,
	   count (distinct customer_id) as unique_cust ,
	   count (distinct product_id) as total_product,
	   min(order_date) as earliest_order_date,
	   max(order_date) as latest_order_date
from ecommerce_sales_data

--100000  15268	1197	100000	2022-01-01	2025-12-31

--count of each order status
select 
	 count (order_id) as total_orders ,
	order_status
from ecommerce_sales_data
group by order_status

--count of each payment method

select 
	 count (payment_method) as total_payment ,
	payment_method
from ecommerce_sales_data
group by payment_method	  

--count of each sales channel
select 
	 count (sales_channel) as sales_channel  ,
	sales_channel
from ecommerce_sales_data
group by sales_channel	 

--total category
select 
	 count (distinct category) as total_category	
from ecommerce_sales_data

select * from ecommerce_sales_data

--best kind of profiling 

  select 
	count(*) as total_rows,
	count(distinct order_id)as total_orders,
	count(distinct customer_id)as total_customers,
	count(distinct product_id)as total_products,
	count(distinct category)as total_category,

	min(order_date) as earliest_order,
	max(order_date) as latest_order,

	min(quantity) as min_qty,
	max(quantity) as max_qty,
	avg(quantity) as avg_qty,

	min(unit_price) as min_price,
	max(unit_price) as max_price,
	avg(unit_price) as avg_price,

	min(profit) as min_profit,
	max(profit) as max_profit,
	avg(profit) as avg_profit,

	min(discount_percent) as min_discount,
	max (discount_percent) as max_discount,

	min(gross_sales) as min_grosssale,
	max(gross_sales) as max_gross_sales,
	avg(gross_sales) as avg_gross_sales,
	
	min(shipping_cost) as min_shipping_cost,
	max(shipping_cost) as max_shipping_cost

from ecommerce_sales_data


-- data quality profiling 
--duplicate order_id 

select order_id ,
 count(order_id) as total_orders
from ecommerce_sales_data
group by order_id
having count( order_id) > 1 

-- issue is one order_id is alloted to diffent custommers this is not good for the quality data.

select*from ecommerce_sales_data
where order_id ='ORD144470'

-- finding nulls

select count(*) as total_rows,
sum(case when order_id is null then 1 else 0 end) as null_order_id,
sum(case when order_date is null then 1 else 0 end) as null_order_date,
sum(case when customer_id is null then 1 else 0 end) as null_customer_id,
sum(case when customer_name is null then 1 else 0 end) as null_customer_name,
sum(case when email is null then 1 else 0 end) as null_email,
sum(case when gender is null then 1 else 0 end) as null_gender,
sum(case when age is null then 1 else 0 end) as null_age,
sum(case when country is null then 1 else 0 end) as null_country,
sum(case when city is null then 1 else 0 end) as null_city,
sum(case when customer_segment is null then 1 else 0 end) as null_cistomer_segment,
sum(case when product_id is null then 1 else 0 end) as null_product_id,
sum(case when product_name is null then 1 else 0 end) as null_product_name,
sum(case when category is null then 1 else 0 end) as null_category,
sum(case when quantity is null then 1 else 0 end) as null_qyantity,
sum(case when sub_category is null then 1 else 0 end) as null_sub_category,
sum(case when brand is null then 1 else 0 end) as null_brand,
sum(case when discount_percent is null then 1 else 0 end) as null_discount_pct,
sum(case when discount_amount is null then 1 else 0 end) as null_discount_amt,
sum(case when gross_sales is null then 1 else 0 end) as null_gross_sale,
sum(case when shipping_cost is null then 1 else 0 end) as null_shipping_cost,
sum(case when profit is null then 1 else 0 end) as null_profit,
sum(case when payment_method is null then 1 else 0 end) as null_payment_method,
sum(case when sales_channel is null then 1 else 0 end) as null_sales_channel,
sum(case when shipping_mode is null then 1 else 0 end) as null_shipping_mode,
sum(case when order_status is null then 1 else 0 end) as null_order_status,
sum(case when ship_date is null then 1 else 0 end) as null_ship_date,
sum(case when delivery_date is null then 1 else 0 end) as null_delivery_date


from ecommerce_sales_data

select order_status, count(*) from ecommerce_sales_data
where ship_date is null
group by order_status


select order_status, count(*) from ecommerce_sales_data
where delivery_date is null
group by order_status

-- this will let you know how much days it is between shipped but not delivered
select order_id,ship_date,
		datediff(day,ship_date,getdate()) as since_shipped
		from ecommerce_sales_data
		where order_status ='shipped'
		and delivery_date is null

--check the data quality 

--negative value check 

select * from ecommerce_sales_data
where 
	quantity <0 or
	unit_price <0or
	discount_percent<0or
	gross_sales<0or
	net_sales<0or
	profit<0 
-- only profit column has - 
--checking if unusual discount is available 
select * from ecommerce_sales_data
where discount_percent <0 or discount_percent >100

select * into ecommerce_clean from ecommerce_sales_data

--duplicates 

select order_id ,count(*) as total_orders from ecommerce_clean
group by order_id 
having count(*) >1

select * from ecommerce_clean
where order_id ='ORD144635'

select * from ecommerce_clean

select * into ecommerce_sales from ecommerce_sales_data

exec sp_rename 'ecommerce_sales' ,'ecommerce_clean'

select count (email) as total_email ,email from ecommerce_clean
 group by email
 having count(email)>1

 update t1
set t1.city = t2.city
from ecommerce_clean t1
join ecommerce_clean t2
    on t1.customer_id = t2.customer_id
    and t2.city is not null
where t1.city is null;


update t1 
set t1.city = t2.city 
from ecommerce_clean t1 join ecommerce_clean t2 on 
t1.customer_id =t2.customer_id 
where t2.city is not null and t1. city is null

select * from ecommerce_clean

-- business kpi 
--executive section

select round (sum(net_sales),2) as revenue ,
	   round(sum(profit),2) as total_profit ,
       count(distinct order_id) as total_orders,
	   count(distinct customer_id) as total_customerss,
	   round (sum(net_sales)/count(distinct order_id),2) as Aov
from ecommerce_clean

-- monthly trends 

select year(order_date) as year,
		month(order_date) as month ,
		count(*) as total_orders,
		round(sum(net_sales),2) as total_revenue,
		round(sum(profit),2) as total_profit
		from ecommerce_clean
		group by year(order_date), 
		month(order_date) 
		order by year, month 

-- top 10 customers by revenue 

select top 10
		customer_id,
		customer_name,
		round(sum(net_sales),2) as total_revenue,
		count(distinct order_id) as total_orders
		from ecommerce_clean
		group by customer_id, customer_name
		order by total_revenue desc

-- top 10 products by revenue

select top 10
		product_id,
		product_name,
		category,
		round(sum(net_sales),2) as revenue_by_product,
		sum(quantity) as qty_sold
		from ecommerce_clean
		group by product_id,product_name,category
		order by revenue_by_product desc

-- top 10 cities by revenue 

	select top 10 
			city,
			round(sum(net_sales),2) as revenue_by_city,
			count(distinct order_id) as total_orders

		from ecommerce_clean
		group by city
		order by revenue_by_city desc
-- category by revenue 

select category ,
		round(sum(net_sales),2) as total_revenue,
		count(distinct order_id) as total_orders
		from ecommerce_clean
		group by category
		order by total_revenue desc

-- monthly  trends

select 
		year(order_date) as year,
		month(order_date) as month,
		round(sum(net_sales),2) as total_revenue,
		count(distinct order_id) as total_orders
		from ecommerce_clean
		group by year(order_date),month(order_date)
		order by year,month

-- momth over moth revenue growth

 with total_revenue as (      select 
		year(order_date) as year,
		month(order_date) as month,
		round(sum(net_sales),2) as total_revenue
		from ecommerce_clean
		group by year(order_date),month(order_date)
		)
		 select year,
		 month,
		 total_revenue,
		 lag(total_revenue) over(order by year, month) as previous_month,

		round ( (total_revenue -  lag(total_revenue) over(order by year, month)) *100 / lag(total_revenue) over(order by year, month),2) as growth_percentage
		 from total_revenue
		 order by year,month 

-- month with the biggest decline 

with total_revenue as (      select 
		year(order_date) as year,
		month(order_date) as month,
		round(sum(net_sales),2) as total_revenue
		from ecommerce_clean
		group by year(order_date),month(order_date)
		)
		 select year,
		 month,
		 total_revenue,
		 lag(total_revenue) over(order by year, month) as previous_month,

		round ( (total_revenue -  lag(total_revenue) over(order by year, month)) *100 / lag(total_revenue) over(order by year, month),2) as growth_percentage
		 from total_revenue
		 order by growth_percentage 

-- cmparing why the decline is increasing this month comparing with previous month 

	select year(order_date) as year,
	month(order_date) as month ,
	sum(net_sales) as revenue,
	sum(profit) as total_profit,
	count(distinct order_id) as total_orders,
	sum(net_sales)/count(distinct order_id) as Aov
	from ecommerce_clean
	where year(order_date) =2023 and
	 month(order_date) = 12
	 or 
	 year(order_date) =2024 and
	 month(order_date) = 1
	 group by year(order_date),month(order_date)

-- comparing jan 2024 revenue by dec 2023 categorywise
select  year(order_date),
	month(order_date) as month ,
	 category,
	 sum(net_sales) as total_revenue
	  from ecommerce_clean
	  where year(order_date) =2023 and
	 month(order_date) = 12
	 or 
	 year(order_date) =2024 and
	 month(order_date) = 1
	 group by category,  month(order_date),year(order_date)
	 order by category , month 

-- comparing jan 2024 revenue by dec 2023 categorywise (this is in short format)

select 
    category,
    sum(case when year(order_date)=2023 and month(order_date)=12 then net_sales else 0 end) as dec_2023,
    sum(case when year(order_date)=2024 and month(order_date)=1 then net_sales else 0 end) as jan_2024,
    round(
        (sum(case when year(order_date)=2024 and month(order_date)=1 then net_sales else 0 end)
        - sum(case when year(order_date)=2023 and month(order_date)=12 then net_sales else 0 end))
        / sum(case when year(order_date)=2023 and month(order_date)=12 then net_sales else 0 end) * 100
    , 2) as pct_change
from ecommerce_clean
where (year(order_date)=2023 and month(order_date)=12)
   or (year(order_date)=2024 and month(order_date)=1)
group by category
order by category;

-- compare city revenue
	select  year(order_date),
	month(order_date) as month ,
	 city,
	 sum(net_sales) as total_revenue
	  from ecommerce_clean
	  where year(order_date) =2023 and
	 month(order_date) = 12
	 or 
	 year(order_date) =2024 and
	 month(order_date) = 1
	 group by city,  month(order_date),year(order_date)
	 order by city , month 
-- short format
select 
    city,
    sum(case when year(order_date)=2023 and month(order_date)=12 then net_sales else 0 end) as dec_2023,
    sum(case when year(order_date)=2024 and month(order_date)=1 then net_sales else 0 end) as jan_2024,
        (sum(case when year(order_date)=2024 and month(order_date)=1 then net_sales else 0 end)
        - sum(case when year(order_date)=2023 and month(order_date)=12 then net_sales else 0 end)) as
        pct_change
from ecommerce_clean
where (year(order_date)=2023 and month(order_date)=12)
   or (year(order_date)=2024 and month(order_date)=1)
group by city
order by pct_change ;


--compare product revenue 

select  year(order_date),
	month(order_date) as month ,
	 product_name,
	 sum(net_sales) as total_revenue
	  from ecommerce_clean
	  where year(order_date) =2023 and
	 month(order_date) = 12
	 or 
	 year(order_date) =2024 and
	 month(order_date) = 1
	 group by product_name,  month(order_date),year(order_date)
	 order by product_name , month 

	 -- short  

	 select 
    product_name,
    sum(case when year(order_date)=2023 and month(order_date)=12 then net_sales else 0 end) as dec_2023,
    sum(case when year(order_date)=2024 and month(order_date)=1 then net_sales else 0 end) as jan_2024,
        (sum(case when year(order_date)=2024 and month(order_date)=1 then net_sales else 0 end)
        - sum(case when year(order_date)=2023 and month(order_date)=12 then net_sales else 0 end)) as
        pct_change
from ecommerce_clean
where (year(order_date)=2023 and month(order_date)=12)
   or (year(order_date)=2024 and month(order_date)=1)
group by product_name
order by pct_change ;


select customer_id ,customer_name,
		max(order_date) as last_order,
		datediff(day,max(order_date),(select max(order_date) from ecommerce_clean)) as days_ago,
	   count(order_id) as total_orders,
	   round(sum(net_sales),2) as amount_spent
	   from ecommerce_clean
	   group by customer_id,customer_name
	   order by amount_spent desc

-- customer segmentation on the basis o total spent,total order and last order

WITH rfm AS
(
    SELECT
        customer_id,
        DATEDIFF(DAY, MAX(order_date),
                 (SELECT MAX(order_date) FROM ecommerce_clean)) AS days_ago,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(net_sales) AS amount_spent
    FROM ecommerce_clean
    GROUP BY customer_id
),
rfm_score AS
(
    SELECT *,
        NTILE(5) OVER(ORDER BY days_ago ASC) AS r_score,
        NTILE(5) OVER(ORDER BY total_orders DESC) AS f_score,
        NTILE(5) OVER(ORDER BY amount_spent DESC) AS m_score
    FROM rfm
)

SELECT *,
CASE
    WHEN r_score = 5 AND f_score >= 4 AND m_score >= 4 THEN 'Champion'
    WHEN r_score >= 4 AND f_score >= 3 THEN 'Loyal Customer'
    WHEN r_score >= 3 AND f_score >= 3 THEN 'Potential Loyalist'
    WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
    ELSE 'Lost Customer'
END AS customer_segment
FROM rfm_score;

-- do the 20% of customers contribute to the 80% of  total revenue  

with cust_rev as (select customer_id,
		sum(net_sales) as revenue 
		from ecommerce_clean
		group by customer_id),

pareto as	(select customer_id,revenue,
	sum(revenue) over(order by revenue desc) as cummulative_revenue,
	sum(revenue) over() as total_revenue  ,
	round(sum(revenue) over(order by revenue desc) *100 /sum(revenue) over(),2) as cumulative_percentage,
	case when 	round(sum(revenue) over(order by revenue desc) *100 /sum(revenue) over(),2) <= 80
		then 'top 80% (vital few)'
		else 'bottom 20% (trivial many)'
		end as pareto_group 
	from cust_rev )

	select count(*) as total_customer,
	sum(case when cumulative_percentage <=80 then 1 else 0 end ) as vital_few,
	round(sum(case when cumulative_percentage <=80 then 1 else 0 end ) *100 /count(*),2) as percentage_driving_80


	from pareto 


-- 26 % customers are driving 80% of total revenue
 
 -- discount analysis 
 select 
 category,
 round (avg(discount_amount),2) as avg_discount,
 round (sum(net_sales),2) as revenue,
 round(sum(profit),2) as profit 
 from ecommerce_clean
 group by category
 order by avg_discount

 -- what % of orders were delivered 
 
 with cte as ( 

	 select order_status, 
	 count(order_id) as total_orders,
	 round(sum(net_sales),2) as revenue
	 from ecommerce_clean
	 group by order_status )

	select  
		*,
	 total_orders *100/round( sum(total_orders) over(),2) as percentage_status
	 
	 from cte 
	 order by percentage_status




