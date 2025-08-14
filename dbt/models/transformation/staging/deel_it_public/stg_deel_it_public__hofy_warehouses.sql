-- stg_deel_it_public__hofy_warehouses

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        type as hofy_warehouse_type,
        strtok_to_array(countries, '{},') as countries_array,
        coalesce(type = 'main' and array_size(countries_array) > 0, false) as is_main_hofy_warehouse
    from {{ source('deelit_public_stream', 'hofy_warehouses') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
