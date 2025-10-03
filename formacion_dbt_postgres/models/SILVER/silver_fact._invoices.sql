{#
    Por la cantidad de registros que hay en estas tablas, lo mas óptimo es persistir los datos en una tabla y no consultar una vista en BBDD
#}

{{ config(
    materialized='table'
) }}


select 
	-- Datos de la cabecera de la factura. Totales e informacion de factura
	invoice_id
	, customer_id
	, invoice_date::date 
	, billing_address
	, billing_city
	, billing_country
	, total
	-- Campos a nulo porque se aplana la factura junto a las lineas de facturas
	, -1 as invoice_line_id
	, -1 track_id
	, null unit_price
	, null quantity
	, null as total_invoice
from  {{ref("base_bronze_invoice")}}
union
SELECT 
	-- Datos de la cabecera de la factura. Totales e informacion de factura.
	-- Se duplican los datos, facilidad para poder filtrar después o enlazar con dimensiones etc...
	B.invoice_id
	, B.customer_id
	, B.invoice_date::date 
	, B.billing_address
	, B.billing_city
	, B.billing_country
	, null as total
	-- Los datos de cada linea
	, A.invoice_line_id
	, A.track_id
	, A.unit_price
	, A.quantity
	-- Añado al final el total de la factura que se repite en cada linea, de esta forma, se puede hacer un % del precio de la linea respecto al total de la factura sin tener que hacer un group by
	, B.total as total_invoice
FROM {{ref("base_bronze_invoice_line")}} A
join {{ref("base_bronze_invoice")}} B on ( A.invoice_id = B.invoice_id )
order by invoice_id