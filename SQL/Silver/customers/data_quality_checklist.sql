-- عدد الصفوف والمفاتيح المتكررة:
SELECT
	count(*)                                          AS total_rows ,
	count(DISTINCT customer_key)                      AS distinct_keys ,
	count(*) FILTER (WHERE TRIM(customer_key) = '')   AS empty_keys
FROM bronze.customers ;

SELECT customer_key , count(*)
FROM bronze.customers
GROUP BY customer_key
HAVING count(*) > 1 ;

-- مسافات زيادة في أول أو آخر أي عمود:
SELECT
	count(*) FILTER (WHERE customer_key  <> TRIM(customer_key))  AS customer_key ,
	count(*) FILTER (WHERE gender        <> TRIM(gender))        AS gender ,
	count(*) FILTER (WHERE customer_name <> TRIM(customer_name)) AS customer_name ,
	count(*) FILTER (WHERE city          <> TRIM(city))          AS city ,
	count(*) FILTER (WHERE state         <> TRIM(state))         AS state ,
	count(*) FILTER (WHERE zip_code      <> TRIM(zip_code))      AS zip_code ,
	count(*) FILTER (WHERE country       <> TRIM(country))       AS country ,
	count(*) FILTER (WHERE continent     <> TRIM(continent))     AS continent ,
	count(*) FILTER (WHERE birthday      <> TRIM(birthday))      AS birthday
FROM bronze.customers ;

-- القيم المميزة في الأعمدة اللي ليها قايمة محدودة:
SELECT gender    , count(*) FROM bronze.customers GROUP BY gender    ORDER BY 2 DESC ;
SELECT continent , count(*) FROM bronze.customers GROUP BY continent ORDER BY 2 DESC ;

-- الخلايا الفاضية وصيغة التاريخ:
SELECT count(*) AS empty_cells
FROM bronze.customers
WHERE '' IN (gender, customer_name, city, state_code, state, zip_code, country, continent, birthday) ;

SELECT count(*) AS bad_birthday_format
FROM bronze.customers
WHERE birthday !~ '^\d{1,2}/\d{1,2}/\d{4}$' ;

SELECT birthday FROM bronze.customers LIMIT 3 ;

-- حالة الأحرف: 
SELECT count(*) AS all_caps_city
FROM bronze.customers
WHERE city = UPPER(city) AND city ~ '[A-Z]{3,}' ;

SELECT count(*) AS gender_not_initcap
FROM bronze.customers
WHERE gender <> INITCAP(gender) ;