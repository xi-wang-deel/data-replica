-- stg_deel_public__timeoffs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id,
        contractid as contract_id,
        -- Strings
        status,
        reason,
        -- Numerics

        -- Booleans
        ispaid as is_paid,
        -- Dates

        -- Timestamps
        "FROM" as start_at,
        "TO" as end_at,
        updatedat as updated_at,
        createdat as created_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'timeoffs') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
