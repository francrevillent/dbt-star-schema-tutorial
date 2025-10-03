{{ config(
    materialized='table'
) }}

/*
    Esta dimensión se calcula generando fechas desde la fecha del primer pedido hasta la del útlimo pedido
*/
with generate_dates as (
	select generate_series(
	    (select min(invoice_date) from {{ref("base_bronze_invoice")}} ) ,  -- fecha inicio
	    (select max(invoice_date) from {{ref("base_bronze_invoice")}} ) ,  -- fecha fin
	    interval '1 day'    -- paso
	) as date_day
) 
select
    to_char(date_day, 'YYYYMMDD')::int as date, 
   	date_day::date,
    extract(year from date_day)::int as year,
    extract(quarter from date_day)::int as quarter,
    extract(month from date_day)::int as month,
    to_char(date_day, 'Month') as month_name,
    extract(week from date_day)::int as week,
    extract(day from date_day)::int as day,
    extract(dow from date_day)::int as day_of_week,
    to_char(date_day, 'Day') as day_name,
    case when extract(isodow from date_day) in (6,7) then 1 else 0 end as is_weekend
from generate_dates d



