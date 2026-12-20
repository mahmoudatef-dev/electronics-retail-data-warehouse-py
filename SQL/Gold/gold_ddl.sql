DROP TABLE IF EXISTS gold.fact_sales ;
DROP TABLE IF EXISTS gold.dim_customers ;
DROP TABLE IF EXISTS gold.dim_products ;
DROP TABLE IF EXISTS gold.dim_stores ;
DROP TABLE IF EXISTS gold.dim_date ;

CREATE TABLE gold.dim_customers (

	customer_key		INTEGER PRIMARY KEY ,		-- surrogate key
	customer_id			INTEGER NOT NULL UNIQUE ,	-- original key
	customer_name		VARCHAR(100) ,
	gender				VARCHAR(10) ,
	birthday			DATE ,
	city				VARCHAR(100) ,
	state_code			VARCHAR(50) ,
	state				VARCHAR(100) ,
	zip_code			VARCHAR(20) ,
	country				VARCHAR(50) ,
	continent			VARCHAR(50)

) ;

CREATE TABLE gold.dim_products (

	product_key			INTEGER PRIMARY KEY ,		-- surrogate key
	product_id			INTEGER NOT NULL UNIQUE ,	-- original key
	product_name		VARCHAR(100) ,
	brand				VARCHAR(50) ,
	color				VARCHAR(50) ,
	category_id			INTEGER ,
	category			VARCHAR(50) ,
	subcategory_id		INTEGER ,
	subcategory			VARCHAR(50) ,
	unit_cost_usd		DECIMAL(10,2) ,
	unit_price_usd		DECIMAL(10,2)

) ;

CREATE TABLE gold.dim_stores (

	store_key			INTEGER PRIMARY KEY ,		-- surrogate key
	store_id			INTEGER NOT NULL UNIQUE ,	-- original key (0 = Online)
	store_type			VARCHAR(10) NOT NULL ,		-- 'Online' or 'Physical'
	country				VARCHAR(50) ,
	state				VARCHAR(100) ,
	square_meters		INTEGER ,
	open_date			DATE

) ;

CREATE TABLE gold.dim_date (

	date_key			INTEGER PRIMARY KEY ,		-- YYYYMMDD
	full_date			DATE NOT NULL UNIQUE ,
	year				INTEGER ,
	quarter				INTEGER ,
	month				INTEGER ,
	month_name			VARCHAR(20) ,
	day					INTEGER ,
	day_of_week			INTEGER ,					-- 1 = Monday
	day_name			VARCHAR(20) ,
	is_weekend			BOOLEAN

) ;

CREATE TABLE gold.fact_sales (

	order_number		INTEGER NOT NULL ,
	line_item			INTEGER NOT NULL ,
	order_date_key		INTEGER NOT NULL REFERENCES gold.dim_date (date_key) ,
	delivery_date_key	INTEGER REFERENCES gold.dim_date (date_key) ,
	customer_key		INTEGER REFERENCES gold.dim_customers (customer_key) ,
	product_key			INTEGER REFERENCES gold.dim_products (product_key) ,
	store_key			INTEGER REFERENCES gold.dim_stores (store_key) ,
	currency_code		VARCHAR(10) ,
	quantity			INTEGER ,
	unit_price_usd		DECIMAL(10,2) ,
	unit_cost_usd		DECIMAL(10,2) ,
	sales_amount_usd	DECIMAL(14,2) ,
	cost_amount_usd		DECIMAL(14,2) ,
	profit_usd			DECIMAL(14,2) ,
	exchange_rate		DECIMAL(10,4) ,
	sales_amount_local	DECIMAL(14,2) ,
	delivery_days		INTEGER ,
	PRIMARY KEY (order_number, line_item)

) ;

CREATE INDEX idx_fact_sales_order_date ON gold.fact_sales (order_date_key) ;
CREATE INDEX idx_fact_sales_customer   ON gold.fact_sales (customer_key) ;
CREATE INDEX idx_fact_sales_product    ON gold.fact_sales (product_key) ;
CREATE INDEX idx_fact_sales_store      ON gold.fact_sales (store_key) ;