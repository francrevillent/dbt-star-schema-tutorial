
{{ config(
    materialized='incremental',
    unique_key='sk_invoices',
    incremental_strategy='delete+insert'
) }}

{# Estos parámetros son opcionales. Si se reciben, entonces se aplica la fecha, si no, entonces por defecto coge 7 dias antes a hoy hasta hoy #}
{% set fecha_desde = var("fecha_desde", (modules.datetime.date.today() - modules.datetime.timedelta(days=7)).isoformat()) %}
{% set fecha_hasta = var("fecha_hasta", "2099-01-01") %}

with origen as (
    select 
        *
    from {{ref("fact_invoices_ephemeral")}}
)

{% if is_incremental() %}

    , fecha_actualizacion_facturas as (
        -- Filtro para cargas parametrizadas. 
        select 
            '{{ fecha_desde }}'::date as fecha_desde 
            , '{{ fecha_hasta }}'::date as fecha_hasta

    ), invoices_list_para_actualizar as (
        -- Listado de registros que se van a actualizar
        select
            sk_invoices
        from origen A, fecha_actualizacion_facturas Z 
        where A.invoice_date >= Z.fecha_desde and A.invoice_date <= Z.fecha_hasta
    ), invoces_para_actualizar as (
        -- Facturas que ya existen, actualizamos los valores y el campo updated_at y respetamos el created_at 
        select 
            -- Campos a actualizar
            B.sk_invoices
            , B.invoice_id
            , B.sk_customer
            , B.sk_customer_short
            , B.sk_employee
            , B.invoice_date
            , B.billing_address
            , B.billing_city
            , B.billing_country
            , B.total
            , B.invoice_line_id
            , B.sk_track
            , B.unit_price
            , B.quantity
            , B.total_invoice
            -- Campos de control
            , A.created_at 
            , now() as updated_at   -- actualizar el campo updated_at
        from {{ this }} A
        join origen B on ( A.sk_invoices = B.sk_invoices )
        where B.sk_invoices in ( select sk_invoices from invoices_list_para_actualizar Z )
    ), invoices_para_insertar as (
        -- Registros nuevos que no están en la tabla
        select 
            A.sk_invoices
            , A.invoice_id
            , A.sk_customer
            , A.sk_customer_short
            , A.sk_employee
            , A.invoice_date
            , A.billing_address
            , A.billing_city
            , A.billing_country
            , A.total
            , A.invoice_line_id
            , A.sk_track
            , A.unit_price
            , A.quantity
            , A.total_invoice
            -- Campos de control
            , A.created_at 
            , A.updated_at 
        from origen A
        where 1 = 1 
            and A.sk_invoices in ( select sk_invoices from invoices_list_para_actualizar Z )    -- Esta condicion es para traerse facturas posteriores a hace 7 dias o la ultima fecha de factura conocida
            and A.sk_invoices not in ( select sk_invoices from {{ this }} Z ) 
    ) 

    select 
        * 
    from invoces_para_actualizar 
    union
    select 
        * 
    from invoices_para_insertar

{% else %}

    select 
        A.sk_invoices
        , A.invoice_id
        , A.sk_customer
        , A.sk_customer_short
        , A.sk_employee
        , A.invoice_date
        , A.billing_address
        , A.billing_city
        , A.billing_country
        , A.total
        , A.invoice_line_id
        , A.sk_track
        , A.unit_price
        , A.quantity
        , A.total_invoice
        -- Campos de control
        , A.created_at 
        , A.updated_at
    from origen A 

{% endif %}







