TRUNCATE TABLE gold.dim_stores CASCADE ;

INSERT INTO gold.dim_stores (

	store_key ,
	store_id ,
	store_type ,
	country ,
	state ,
	square_meters ,
	open_date

)
SELECT
	ROW_NUMBER() OVER ( ORDER BY s.store_key ) :: INTEGER AS store_key ,
	s.store_key AS store_id ,
	CASE
		WHEN s.store_key = 0 THEN 'Online'
		ELSE 'Physical'
	END AS store_type ,
	s.country ,
	s.state ,
	s.square_meters ,
	s.open_date
FROM silver.stores s ;