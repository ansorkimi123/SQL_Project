--perforrmance analysis

select
	year(order_date) as year_order,
	sum(sales_amount) as total_sales,
	avg(sales_amount) as avg_sales,
	sum(sales_amount) - avg(sales_amount) as sales_performance
from [gold.fact_sales]
where order_date is not null
group by year(order_date)
order by year(order_date) asc

----------------------------------------------
/* Analyze the yearly performance of products by comparing their sales
to both the average sales performance of the product and the previous year's sales*/

with yearly_product_sales as
(
select 
	year(s.order_date) as year_order,
	p.product_name,
	sum(s.sales_amount) as current_sales
from [gold.fact_sales] as s
left join [gold.dim_products] as p
on p.product_key = s.product_key
where s.order_date is not null
group by 
	year(s.order_date), 
	p.product_name
)

select 
	year_order,
	product_name,
	current_sales,
	avg(current_sales) over (partition by product_name) as avg_sales,
	current_sales - avg(current_sales) over (partition by product_name) as diff_avg,
	case when current_sales - avg(current_sales) over (partition by product_name) > 0 then 'above avg'
		when current_sales - avg(current_sales) over (partition by product_name) < 0 then 'below avg'
		else 'avg'
	end avg_change,
	lag(current_sales) over (partition by product_name order by year_order) as past_year_sales,
	current_sales - lag(current_sales) over (partition by product_name order by year_order) as diff_py,
	case when current_sales - lag(current_sales) over (partition by product_name order by year_order) > 0 then 'increase'
		when current_sales - lag(current_sales) over (partition by product_name order by year_order) < 0 then 'decrease'
		else 'same'
	end py_change
from yearly_product_sales
order by product_name, year_order

----------------------------------------------------
