{{
    config(materialized='table', schema='silver')
}}

select 
	-- business key
	t.track_id
	, t.album_id 
	--, a.album_id  
	, a.artist_id 
	--, a2.artist_id 
	, t.genre_id 
	--, g.genre_id 
	, t.media_type_id 
	--, mt.media_type_id 
	-- descripciones de la dimension aplanada
	-- track 
	, t."name" 
	, t.composer 
	, t.milliseconds 
	, t.unit_price 
	, t.bytes 
	-- album 
	, a.title as album_tittle 
	, a2."name" as artist_name 
	, g."name" as genre_name 
	, mt."name" as media_type 
from {{ref("base_bronze_track")}} t
left join {{ref("base_bronze_album")}} a on ( t.album_id = a.album_id  )
left join {{ref("base_bronze_artist")}} a2 on ( a.artist_id = a2.artist_id  )
left join {{ref("base_bronze_genre")}} g on ( t.genre_id = g.genre_id  )
left join {{ref("base_bronze_media_type")}} mt on ( t.media_type_id = mt.media_type_id  )




