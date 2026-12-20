-- عينة
SELECT * FROM bronze.stores ORDER BY bronze_row_id LIMIT 4 ;

-- فحص شامل
SELECT
	count(*)                                          AS total ,
	count(DISTINCT store_key)                         AS distinct_keys ,
	count(*) FILTER (WHERE store_key = '')            AS empty_keys ,
	count(*) FILTER (WHERE open_date !~ '^\d{1,2}/\d{1,2}/\d{4}$') AS bad_date ,
	count(*) FILTER (WHERE square_meters = '')        AS empty_sqm ,
	count(*) FILTER (WHERE square_meters <> '' AND square_meters !~ '^\d+$') AS bad_sqm ,
	count(*) FILTER (WHERE country = '' OR state = '' OR open_date = '')     AS other_empty
FROM bronze.stores ;

-- الصف اللي مساحته فاضية
SELECT * FROM bronze.stores WHERE square_meters = '' ;

-- الدول
SELECT country , count(*) FROM bronze.stores GROUP BY country ORDER BY 2 DESC ;