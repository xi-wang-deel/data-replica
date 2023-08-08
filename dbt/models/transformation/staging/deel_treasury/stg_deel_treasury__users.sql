-- stg_deel_treasury__users.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as user_id,
        -- Strings
        email,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at,
        deletedat as deleted_at,
        _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_treasury', 'users') }}
    where not _fivetran_deleted
)

select *
from final
