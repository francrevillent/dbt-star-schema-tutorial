{{ config(
    materialized='incremental',
    unique_key='employee_id',
    incremental_strategy='delete+insert'
) }}


with datos_origen as (
    select
        abs(hashtext(
                coalesce(employee_id::text, '') || '-' ||
                coalesce(last_name, '') || '-' ||
                coalesce(first_name, '') || '-' ||
                coalesce(title, '') || '-' ||
                coalesce(reports_to::text, '') || '-' ||
                coalesce(address, '') || '-' ||
                coalesce(phone, '') || '-' ||
                coalesce(fax, '') || '-' ||
                coalesce(email, '')
            )) as sk_employee
        , now() as valid_from
        , '2099-12-31'::timestamptz as valid_to
        , true as is_current
        , *
    from {{ref("silver_dim_employee")}}
    order by employee_id asc 
)
{% 
    if is_incremental() 
%}
 , employees_para_actualizar as (
        select 
            A.employee_id
        from datos_origen A 
        where not exists ( 
                            select 
                                * 
                            from {{ this }} B 
                            where B.is_current = true 
                                and A.employee_id = B.employee_id
                                and A.sk_employee = B.sk_employee
                            )
    ), registros_borrar_insertar as (
        select -- Los registros de la dimension que se tienen borrar e insertar de nuevo
            A.sk_employee
            , A.valid_from 
            , now() as valid_to 
            , false as is_current
            , A.employee_id
            , A.last_name
            , A.first_name
            , A.title
            , A.reports_to
            , A.reports_to_last_name
            , A.reports_to_first_name
            , A.reports_to_title
            , A.birth_date
            , A.hire_date
            , A.address
            , A.city
            , A.state
            , A.country
            , A.postal_code
            , A.phone
            , A.fax
            , A.email
            , A.hierarchy_level
        from {{ this }} A 
        join datos_origen B on ( A.employee_id = B.employee_id )
        where A.sk_employee <> B.sk_employee
            and A.is_current = true 
            and exists ( select 1 from employees_para_actualizar Z where A.employee_id = Z.employee_id )
    ), registros_nuevos_insertar as ( 
        select -- Los registros nuevos para insertar
            B.sk_employee
            , now() as valid_from 
            , '2099-12-31'::timestamptz as valid_to
            , true as is_current
            , B.employee_id
            , B.last_name
            , B.first_name
            , B.title
            , B.reports_to
            , B.reports_to_last_name
            , B.reports_to_first_name
            , B.reports_to_title
            , B.birth_date
            , B.hire_date
            , B.address
            , B.city
            , B.state
            , B.country
            , B.postal_code
            , B.phone
            , B.fax
            , B.email
            , B.hierarchy_level
        from {{ this }} A 
        right join datos_origen B on ( A.employee_id = B.employee_id and A.sk_employee <> B.sk_employee )
        where exists ( select 1 from employees_para_actualizar Z where B.employee_id = Z.employee_id )
    ), historico_desactivados as (
        -- Son registros ya desactivados pero que necesitamos extraer para no perder el histórico
        select 
            A.sk_employee
            , A.valid_from 
            , A.valid_to 
            , A.is_current
            , A.employee_id
            , A.last_name
            , A.first_name
            , A.title
            , A.reports_to
            , A.reports_to_last_name
            , A.reports_to_first_name
            , A.reports_to_title
            , A.birth_date
            , A.hire_date
            , A.address
            , A.city
            , A.state
            , A.country
            , A.postal_code
            , A.phone
            , A.fax
            , A.email
            , A.hierarchy_level
        from {{ this }} A 
        join datos_origen B on ( A.employee_id = B.employee_id )
        where A.sk_employee <> B.sk_employee
            and A.is_current = false 
            and not exists ( 
                            select 
                                1 
                            from registros_borrar_insertar C 
                            where A.sk_employee = C.sk_employee
                        )
            and exists ( select 1 from employees_para_actualizar Z where A.employee_id = Z.employee_id )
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
        A.sk_employee
        , A.valid_from 
        , A.valid_to 
        , A.is_current
        , A.employee_id
        , A.last_name
        , A.first_name
        , A.title
        , A.reports_to
        , A.reports_to_last_name
        , A.reports_to_first_name
        , A.reports_to_title
        , A.birth_date
        , A.hire_date
        , A.address
        , A.city
        , A.state
        , A.country
        , A.postal_code
        , A.phone
        , A.fax
        , A.email
        , A.hierarchy_level
    from datos_origen A 

{% endif %}



