TRUNCATE TABLE gold.dim_products CASCADE ;

INSERT INTO gold.dim_products (

	product_key ,
	product_id ,
	product_name ,
	brand ,
	color ,
	category_id ,
	category ,
	subcategory_id ,
	subcategory ,
	unit_cost_usd ,
	unit_price_usd

)
SELECT
	ROW_NUMBER() OVER ( ORDER BY p.product_key ) :: INTEGER AS product_key ,
	p.product_key AS product_id ,
	p.product_name ,
	p.brand ,
	p.color ,
	p.category_key AS category_id ,
	p.category ,
	p.subcategory_key AS subcategory_id ,
	p.subcategory ,
	p.unit_cost_usd ,
	p.unit_price_usd
FROM silver.products p ;