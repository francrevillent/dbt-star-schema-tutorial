


select 
  * 
from {{ source('bronze', 'artist') }}
    