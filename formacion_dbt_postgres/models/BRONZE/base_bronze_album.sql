

select 
  * 
from {{ source('bronze', 'album') }}
    