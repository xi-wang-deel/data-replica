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
        {{ source('deel_common', 'regions') }}
    where _fivetran_deleted = false

)

select *
from final
