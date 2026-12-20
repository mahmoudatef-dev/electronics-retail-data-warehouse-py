TRUNCATE TABLE gold.dim_customers CASCADE ;

INSERT INTO gold.dim_customers (

	customer_key ,
	customer_id ,
	customer_name ,
	gender ,
	birthday ,
	city ,
	state_code ,
	state ,
	zip_code ,
	country ,
	continent

)
SELECT
	ROW_NUMBER() OVER ( ORDER BY c.customer_key ) :: INTEGER AS customer_key ,
	c.customer_key AS customer_id ,
	c.customer_name ,
	c.gender ,
	c.birthday ,
	c.city ,
	c.state_code ,
	c.state ,
	c.zip_code ,
	c.country ,
	c.continent
FROM silver.customers c ;