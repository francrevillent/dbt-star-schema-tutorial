

/* Para ejecutar esto antes se ha de haber ejecutado dbt run*/
select 
    *
from {{ref("base_bronze_album")}}

/* Esto se puede ejecutar sin hacer dbt run */
select * from {{ source('bronze', 'album') }}


select * from {{ source('bronze', 'employee') }}

select * from {{ source('bronze', 'playlist') }}





