-- stg_deel_common__regions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as region_id,

        -- Strings
        country_code,
        region_code,
        region_name

    from
        {{ source('deel_common_stream', 'regions') }}
    where "_meta/op" != 'd'

)

select *
from final
