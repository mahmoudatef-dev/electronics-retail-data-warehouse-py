-- عينة
SELECT * FROM bronze.sales ORDER BY bronze_row_id LIMIT 3 ;

-- فحص شامل
SELECT
	count(*)                                           AS total ,
	count(DISTINCT (order_number, line_item))          AS distinct_lines ,
	count(DISTINCT order_number)                       AS distinct_orders ,
	count(*) FILTER (WHERE '' IN (order_number, line_item, order_date, customer_key,
	                              store_key, product_key, quantity, currency_code)) AS empty_required ,
	count(*) FILTER (WHERE delivery_date = '')         AS empty_delivery ,
	count(*) FILTER (WHERE order_date !~ '^\d{1,2}/\d{1,2}/\d{4}$')                         AS bad_order_date ,
	count(*) FILTER (WHERE delivery_date <> '' AND delivery_date !~ '^\d{1,2}/\d{1,2}/\d{4}$') AS bad_delivery_date ,
	count(*) FILTER (WHERE quantity !~ '^\d+$')        AS bad_qty ,
	count(*) FILTER (WHERE currency_code <> UPPER(currency_code)) AS not_upper
FROM bronze.sales ;

-- العملات والكميات
SELECT currency_code , count(*) FROM bronze.sales GROUP BY currency_code ORDER BY 2 DESC ;
SELECT MIN(quantity :: INTEGER) , MAX(quantity :: INTEGER) FROM bronze.sales ;

-- مبيعات الأونلاين
SELECT count(*) AS online_lines FROM bronze.sales WHERE store_key = '0' ;

-- مفاتيح يتيمة (مبيعات مرتبطة بعميل أو منتج أو متجر مش موجود)
SELECT
	(SELECT count(*) FROM bronze.sales s WHERE NOT EXISTS
		(SELECT 1 FROM bronze.customers c WHERE c.customer_key = s.customer_key)) AS orphan_customers ,
	(SELECT count(*) FROM bronze.sales s WHERE NOT EXISTS
		(SELECT 1 FROM bronze.products p  WHERE p.product_key  = s.product_key))  AS orphan_products ,
	(SELECT count(*) FROM bronze.sales s WHERE NOT EXISTS
		(SELECT 1 FROM bronze.stores st   WHERE st.store_key   = s.store_key))    AS orphan_stores ;

-- التسليم قبل الطلب؟ المتوقع: 0
SELECT count(*) FROM bronze.sales
WHERE delivery_date <> '' AND TO_DATE(delivery_date, 'MM/DD/YYYY') < TO_DATE(order_date, 'MM/DD/YYYY') ;