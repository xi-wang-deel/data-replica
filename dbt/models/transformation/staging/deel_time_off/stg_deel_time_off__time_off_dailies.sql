-- stg_deel_time_off__time_off_dailies

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs
        uid,
        organization_id,
        time_off_id,

        -- Strings
        type,
        description,

        -- Numerics
        amount,

        -- Booleans
        _fivetran_deleted,

        -- Dates
        date,

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at,
        deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_time_off', 'time_off_dailies') }}
    where _fivetran_deleted = false
      and deleted_at is null
)

select *
from final
