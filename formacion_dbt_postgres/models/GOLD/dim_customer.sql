{#
    Esta dimensión de ejemplo es un ejemplo de como utilizar las dimensiones lentamente cambiante con DBT.

    La logica es la siguiente:
    1. Obtener los registros que son nuevos, los que aun no existen en la tabla 
    2. Con ese listado, obtener los registros que hay que desactivar de la tabla 
    3. Con el listado 1, obtener los registros de origen que hay que insertar 
    4. Con el listado 1, obtener el histórico de registros de la tabla 
    5. Combinar todos los registros como si fuera una única tabla porque DBT y la política "delete+insert" lo que va a hacer es eliminar 
        todos los registros que coinciden con customer_id para luego insertar.
    
    En resumen, obtenemos el nuevo registro, obtenemos el registro a actualizar y lo actualizamos
    , obtenemos el historial, DBT elimina todo el historial e inserta los datos que acabamos de generar 
#}

{{ config(
    materialized='incremental',
    unique_key='customer_id',
    incremental_strategy='delete+insert'
) }}

with datos_origen as (
    /*
        El campo hash es el hash de una combinación de varias columnas
        , son las columnas por las que queremos detectar si ha habido cambio de valor en los datos 
        y además, utilizaremos el hash como clave primaria del registro (clave subrogada)
    */
    select
        abs(hashtext(
                coalesce(customer_id::text, '') || '-' ||
                coalesce(first_name, '') || '-' ||
                coalesce(last_name, '') || '-' ||
                coalesce(company, '') || '-' ||
                coalesce(address, '') || '-' ||
                coalesce(city, '') || '-' ||
                coalesce(state, '') || '-' ||
                coalesce(country, '') || '-' ||
                coalesce(phone, '') || '-' ||
                coalesce(email, '') || '-' ||
                coalesce(support_rep_id::text, '') || '-' ||
                coalesce(support_reports_to_id::text, '')
            )) as sk_customer
        -- Campos de control para activar/desactivar los registros de la dimensión SCD2
        , now() as valid_from
        , '2099-12-31'::timestamptz as valid_to
        , true as is_current
        , *
    from {{ ref("silver_dim_customer") }}
    order by customer_id asc 
)
{% 
    if is_incremental() 
%}
{# Este código se ejecutará a partir de la segunda vez que se cree el modelo. En la primera ejecución cargará el else #}
    , customers_para_actualizar as (
        select 
            A.customer_id
        from datos_origen A 
        where not exists ( 
                            select 
                                * 
                            from {{ this }} B 
                            where B.is_current = true 
                                and A.customer_id = B.customer_id
                                and A.sk_customer = B.sk_customer
                            )
    ), registros_borrar_insertar as (
        select -- Los registros de la dimension que se tienen borrar e insertar de nuevo
            A.sk_customer
            -- Desactivar los registros con los campos de control
            , A.valid_from 
            , now() as valid_to 
            , false as is_current
            -- 
            , A.customer_id
            , A.first_name
            , A.last_name
            , A.company
            , A.address
            , A.city
            , A.state
            , A.country
            , A.postal_code
            , A.phone
            , A.fax
            , A.email
            , A.support_rep_id
            , A.support_first_name
            , A.support_last_name
            , A.support_tittle
            , A.support_reports_to_id
            , A.support_reports_to_last_name
            , A.support_reports_to_first_name
            , A.support_reports_to_title
        from {{ this }} A 
        join datos_origen B on ( A.customer_id = B.customer_id )
        where A.sk_customer <> B.sk_customer
            and A.is_current = true 
            and exists ( select 1 from customers_para_actualizar Z where A.customer_id = Z.customer_id )
    ), registros_nuevos_insertar as ( 
        select -- Los registros nuevos para insertar
            B.sk_customer
            -- Registro nuevo y activado
            , now() as valid_from 
            , '2099-12-31'::timestamptz as valid_to
            , true as is_current
            -- 
            , B.customer_id
            , B.first_name
            , B.last_name
            , B.company
            , B.address
            , B.city
            , B.state
            , B.country
            , B.postal_code
            , B.phone
            , B.fax
            , B.email
            , B.support_rep_id
            , B.support_first_name
            , B.support_last_name
            , B.support_tittle
            , B.support_reports_to_id
            , B.support_reports_to_last_name
            , B.support_reports_to_first_name
            , B.support_reports_to_title
        from {{ this }} A 
        right join datos_origen B on ( A.customer_id = B.customer_id and A.sk_customer <> B.sk_customer )
        where exists ( select 1 from customers_para_actualizar Z where B.customer_id = Z.customer_id )
    ), historico_desactivados as (
        -- Son registros ya desactivados pero que necesitamos extraer para no perder el histórico
        select 
            A.sk_customer
            , A.valid_from 
            , A.valid_to 
            , A.is_current
            -- 
            , A.customer_id
            , A.first_name
            , A.last_name
            , A.company
            , A.address
            , A.city
            , A.state
            , A.country
            , A.postal_code
            , A.phone
            , A.fax
            , A.email
            , A.support_rep_id
            , A.support_first_name
            , A.support_last_name
            , A.support_tittle
            , A.support_reports_to_id
            , A.support_reports_to_last_name
            , A.support_reports_to_first_name
            , A.support_reports_to_title
        from {{ this }} A 
        join datos_origen B on ( A.customer_id = B.customer_id )
        where A.sk_customer <> B.sk_customer
            and A.is_current = false 
            and not exists ( 
                            select 
                                1 
                            from registros_borrar_insertar C 
                            where A.sk_customer = C.sk_customer
                        )
            and exists ( select 1 from customers_para_actualizar Z where A.customer_id = Z.customer_id )
    ) 
    
    select 
        * 
    from registros_nuevos_insertar
    union 
    select 
        * 
    from registros_borrar_insertar
    union 
    select 
        * 
    from historico_desactivados

{% else %}
    -- Esto solo se ejecuta en la primera carga
    select 
        *
    from datos_origen
{% endif %}



