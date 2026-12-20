-- عينة
SELECT product_key , product_name , brand , color , unit_cost_usd , unit_price_usd , subcategory_key , category
FROM bronze.products ORDER BY bronze_row_id LIMIT 4 ;

-- التكرار والفاضي
SELECT
	count(*)                                  AS total ,
	count(DISTINCT product_key)               AS distinct_keys ,
	count(*) FILTER (WHERE TRIM(product_key) = '') AS empty_keys ,
	count(*) FILTER (WHERE '' IN (product_name, brand, color, unit_cost_usd, unit_price_usd,
	                              subcategory_key, subcategory, category_key, category)) AS empty_cells
FROM bronze.products ;

-- المسافات الزيادة: في أنهي عمود؟
SELECT
	count(*) FILTER (WHERE product_name   <> TRIM(product_name))   AS product_name ,
	count(*) FILTER (WHERE brand          <> TRIM(brand))          AS brand ,
	count(*) FILTER (WHERE color          <> TRIM(color))          AS color ,
	count(*) FILTER (WHERE unit_cost_usd  <> TRIM(unit_cost_usd))  AS unit_cost_usd ,
	count(*) FILTER (WHERE unit_price_usd <> TRIM(unit_price_usd)) AS unit_price_usd
FROM bronze.products ;

-- أي سعر مش بصيغة $1,234.56؟ المتوقع: 0
SELECT count(*) AS bad_price_format
FROM bronze.products
WHERE unit_cost_usd  !~ '^\$[0-9,]+\.[0-9]{2}\s*$'
   OR unit_price_usd !~ '^\$[0-9,]+\.[0-9]{2}\s*$' ;

-- البراندات والألوان
SELECT brand , count(*) FROM bronze.products GROUP BY brand ORDER BY 2 DESC ;
SELECT color , count(*) FROM bronze.products GROUP BY color ORDER BY 2 DESC ;