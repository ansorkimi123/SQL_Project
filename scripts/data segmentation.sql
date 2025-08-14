--data segmentation
--task 1

with product_segment as 
(
select
	product_key,
	product_name,
	cost, 
	case when cost < 100 then 'below 100'
		when cost between 100 and 500 then '100-500'
		when cost between 500 and 1000 then '500-1000'
		else 'above 1000'
	end as cost_range
from [gold.dim_products]
)

select
	cost_range,
	count(product_key) as total_products
from product_segment
group by cost_range;

------------------------------------------------------------
------------------------------------------------------------
--task 2

with customer_spending as 
(
select 
	c.customer_key,
	sum(s.sales_amount) as total_spending,
	min(order_date) as first_order,
	max(order_date) as last_order,
	datediff(month, min(order_date) ,max(order_date)) as lifespan
from [gold.fact_sales] as s
left join [gold.dim_customers] as c
on s.customer_key = c.customer_key
group by c.customer_key
)

select
	customer_segment,
	count(customer_key) as total_customer
from (
	select 
	customer_key,
	total_spending,
	lifespan,
	case when lifespan >= 12 and total_spending > 5000 then 'VIP'
		when lifespan >= 12 and total_spending <= 5000 then 'Regular'
		else 'New'
	end as customer_segment
from customer_spending
) t
group by customer_segment
order by total_customer desc