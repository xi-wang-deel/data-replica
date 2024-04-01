-- stg_deel_mobility__quote_status_updates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as quote_status_update_id,
        quote_id,


        -- Strings
        status,
        note,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'quote_status_updates') }}
    where
        _fivetran_deleted = false
)

select *
from final
