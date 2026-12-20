-- عينة من الداتا
SELECT * FROM bronze.exchange_rates ORDER BY bronze_row_id LIMIT 3 ;

-- فحص شامل في استعلام واحد
SELECT
	count(*)                                                              AS total ,
	count(DISTINCT (exchange_date, currency))                             AS distinct_pairs ,
	count(*) FILTER (WHERE '' IN (exchange_date, currency, exchange))     AS empty_cells ,
	count(*) FILTER (WHERE exchange_date <> TRIM(exchange_date)
	                    OR currency      <> TRIM(currency)
	                    OR exchange      <> TRIM(exchange))               AS spaces ,
	count(*) FILTER (WHERE currency <> UPPER(currency))                   AS not_upper ,
	count(*) FILTER (WHERE exchange_date !~ '^\d{1,2}/\d{1,2}/\d{4}$')    AS bad_date ,
	count(*) FILTER (WHERE exchange !~ '^\d+(\.\d+)?$')                   AS bad_rate
FROM bronze.exchange_rates ;

-- العملات الموجودة
SELECT currency , count(*) FROM bronze.exchange_rates GROUP BY currency ORDER BY currency ;