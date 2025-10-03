
{{ config(
    materialized='incremental',
    unique_key='sk_invoices',
    incremental_strategy='delete+insert'
) }}

with origen as (
    select 
        *
    from {{ref("fact_invoices_ephemeral")}}
)

{% if is_incremental() %}

    , fecha_actualizacion_facturas as (
        -- Obtengo el valor mas pequeño entre la fecha de hace 7 dias y la ultima factura que hay cargada en la tabla de hechos
        -- El objetivo es borrar siempre las facturas de los ultimos 7 dias en adelante para volver a insertar, o, las facturas de hace mas dias en adelante si dbt no se haya ejecutado en varios dias
        select 
            LEAST( (current_date - 7) 
                , ( select coalesce(max(invoice_date), '1900-01-01'::date) from {{ this }} )  
            ) as fecha_carga_invoices
    ), invoices_list_para_actualizar as (
        -- Listado de registros que se van a actualizar
        select
            sk_invoices
        from origen A, fecha_actualizacion_facturas Z 
        where A.invoice_date >= Z.fecha_carga_invoices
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







