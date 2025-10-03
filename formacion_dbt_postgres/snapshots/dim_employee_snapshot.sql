{% snapshot dim_employee_snapshot %}

{{
    config(
      target_schema= target.schema ~ '_' ~ var("gold_schema"),
      unique_key='employee_id',
      strategy='check',
      check_cols=['sk_employee']
    )
}}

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
        , *
    from {{ref("silver_dim_employee")}}
    order by employee_id asc 
)

select 
    * 
from datos_origen

{% endsnapshot %}





