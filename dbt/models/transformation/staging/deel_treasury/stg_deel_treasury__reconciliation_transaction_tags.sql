-- stg_deel_treasury__reconciliation_transaction_tags.sql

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
        id as reconciliation_transaction_tag_id,
        tagid as tag_id,
        reconciliationid as reconciliation_id
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from {{ source('deel_treasury', 'reconciliation_transaction_tags') }}
    where
        _fivetran_deleted = false
)

select *
from final
