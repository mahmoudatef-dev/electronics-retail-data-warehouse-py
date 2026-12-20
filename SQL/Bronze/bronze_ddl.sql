DROP TABLE IF EXISTS bronze.customers ;

CREATE TABLE bronze.customers (

	customer_key		TEXT ,
	gender				TEXT ,
	customer_name		TEXT ,
	city				TEXT ,
	state_code			TEXT ,
	state				TEXT ,
	zip_code			TEXT ,
	country				TEXT ,
	continent			TEXT ,
	birthday			TEXT ,
	bronze_row_id		BIGINT GENERATED ALWAYS AS IDENTITY ,
	dwh_load_date		TIMESTAMP DEFAULT CURRENT_TIMESTAMP

) ;

DROP TABLE IF EXISTS bronze.exchange_rates ;

CREATE TABLE bronze.exchange_rates (

	exchange_date		TEXT ,
	currency			TEXT ,
	exchange			TEXT ,
	bronze_row_id		BIGINT GENERATED ALWAYS AS IDENTITY ,
	dwh_load_date		TIMESTAMP DEFAULT CURRENT_TIMESTAMP

) ;

DROP TABLE IF EXISTS bronze.products ;

CREATE TABLE bronze.products (

	product_key			TEXT ,
	product_name		TEXT ,
	brand				TEXT ,
	color				TEXT ,
	unit_cost_usd		TEXT ,
	unit_price_usd		TEXT ,
	subcategory_key		TEXT ,
	subcategory			TEXT ,
	category_key		TEXT ,
	category			TEXT ,
	bronze_row_id		BIGINT GENERATED ALWAYS AS IDENTITY ,
	dwh_load_date		TIMESTAMP DEFAULT CURRENT_TIMESTAMP

) ;

DROP TABLE IF EXISTS bronze.sales ;

CREATE TABLE bronze.sales (

	order_number		TEXT ,
	line_item			TEXT ,
	order_date			TEXT ,
	delivery_date		TEXT ,
	customer_key		TEXT ,
	store_key			TEXT ,
	product_key			TEXT ,
	quantity			TEXT ,
	currency_code		TEXT ,
	bronze_row_id		BIGINT GENERATED ALWAYS AS IDENTITY ,
	dwh_load_date		TIMESTAMP DEFAULT CURRENT_TIMESTAMP

) ;

DROP TABLE IF EXISTS bronze.stores ;

CREATE TABLE bronze.stores (

	store_key			TEXT ,
	country				TEXT ,
	state				TEXT ,
	square_meters		TEXT ,
	open_date			TEXT ,
	bronze_row_id		BIGINT GENERATED ALWAYS AS IDENTITY ,
	dwh_load_date		TIMESTAMP DEFAULT CURRENT_TIMESTAMP

) ;