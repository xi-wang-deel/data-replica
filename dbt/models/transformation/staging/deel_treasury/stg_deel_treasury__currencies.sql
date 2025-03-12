-- stg_deel_treasury__currencies.sql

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
        id as currency_id,
        -- Strings
        code,
        comment as name,
        type,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at,
        deletedat as deleted_at,
        _fivetran_synced
        -- semi-structured data
    from {{ source('deel_treasury', 'currencies') }}
    where
        not _fivetran_deleted
        and deletedat is null
)

select *
from final
