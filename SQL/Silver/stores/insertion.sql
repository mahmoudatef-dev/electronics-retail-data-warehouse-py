TRUNCATE TABLE silver.stores ;

INSERT INTO silver.stores (

	store_key ,
	country ,
	state ,
	square_meters ,
	open_date

)
SELECT
	TRIM(store_key) :: INTEGER AS store_key ,
	TRIM(country) :: VARCHAR(50) AS country ,
	TRIM(state) :: VARCHAR(100) AS state ,
	NULLIF(TRIM(square_meters), '') :: INTEGER AS square_meters ,
	TO_DATE(TRIM(open_date), 'MM/DD/YYYY') AS open_date
FROM bronze.stores ;