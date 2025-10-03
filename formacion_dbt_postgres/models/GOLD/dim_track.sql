
{#
    Esta dimensión no queremos que sea SCD2, en su lugar, cuando detecte un cambio en un registro, queremos que se reemplace el registro viejo por el nuevo y añadir los nuevos registros
#}

{{ config(
    materialized='incremental',
    unique_key='track_id',
    incremental_strategy='delete+insert'
) }}

with origen as (
    select 
        abs(hashtext((   
            coalesce(track_id::text, '') || '-' ||
            coalesce(album_id::text, '') || '-' ||
            coalesce(artist_id::text, '') || '-' ||
            coalesce(genre_id::text, '') || '-' ||
            coalesce(media_type_id::text, '') || '-' ||
            coalesce(name, '') 
        ))) as sk_track
        , * 
    from {{ref("silver_dim_track_full")}} A
)

select 
    * 
from origen A 

{% if  is_incremental() %}
    -- Esto se ejecuta a partir de la segunda ejecución y sirve para seleccionar los registros que vienen de SILVER que no estan en la dimensión.
    -- Comprobará siempre para cada track_id si la sk ya existe en el origen, en caso de no existir, el select devolverá el registro
    -- DBT eliminará el viejo e insertará el nuevo

    where sk_track not in ( select sk_track from {{ this }} Z where A.track_id = Z.track_id )

    

{% else %}
    union 
    select  -- Añadir el registro No disponible sola,ente cuando es la primera ejecución
        -1, -1, -1, -1, -1, -1, 'N/A', 'N/A', -1, -1, -1, 'N/A', 'N/A', 'N/A', 'N/A'

{% endif %}







