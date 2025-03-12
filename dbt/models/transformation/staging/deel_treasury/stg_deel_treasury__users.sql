-- stg_deel_treasury__users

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
        -- semi-structured data
    from {{ source('deelquicksync_treasury', 'users') }}
    where
        not _fivetran_deleted
        and deletedat is null
)

select *
from final
