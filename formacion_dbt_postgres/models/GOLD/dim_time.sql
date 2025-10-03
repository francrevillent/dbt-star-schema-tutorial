{# 
    Esta dimensión es muy simple.  Tal cual viene de la capa silver se carga en la dimensión de forma incremental pero solo añadir registros nuevos
    Como clave única tiene el campo date que es del tipo yyyymmdd. 
    Cuando se detecta un dia nuevo en la capa silver que no está en la dimensión, entonces se añade
#}

{{ config(
    materialized='incremental',
    unique_key='date',
    incremental_strategy='append'
) }}

select 
    date 
    , date_day 
    , year 
    , quarter 
    , month 
    , month_name 
    , week 
    , day 
    , day_of_week
    , day_name 
    , is_weekend 
from {{ref("silver_dim_time")}} A 

{% if is_incremental() %}
    where not exists ( select 1 from {{ this }} Z where A.date = Z.date )

{% endif %}




