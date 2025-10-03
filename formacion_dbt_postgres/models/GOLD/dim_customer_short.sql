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
    select
        abs(hashtext(
                coalesce(customer_id::text, '') || '-' ||
                coalesce(first_name, '') || '-' ||
                coalesce(last_name, '') || '-' ||
                coalesce(email, '')
            )) as sk_customer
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
            , A.valid_from 
            , now() as valid_to 
            , false as is_current
            , A.customer_id 
            , A.first_name 
            , A.last_name 
            , A.email
        from {{ this }} A 
        join datos_origen B on ( A.customer_id = B.customer_id )
        where A.sk_customer <> B.sk_customer
            and A.is_current = true 
            and exists ( select 1 from customers_para_actualizar Z where A.customer_id = Z.customer_id )
    ), registros_nuevos_insertar as ( 
        select -- Los registros nuevos para insertar
            B.sk_customer
            , now() as valid_from 
            , '2099-12-31'::timestamptz as valid_to
            , true as is_current
            , B.customer_id 
            , B.first_name 
            , B.last_name 
            , B.email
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
            , A.customer_id 
            , A.first_name 
            , A.last_name 
            , A.email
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
        sk_customer
        , valid_from 
        , valid_to
        , is_current
        , customer_id 
        , first_name 
        , last_name 
        , email
    from datos_origen
{% endif %}



