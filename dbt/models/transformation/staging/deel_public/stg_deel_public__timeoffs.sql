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
        "from"::timestamp_tz as start_at,
        "to"::timestamp_tz as end_at,
        updatedat::timestamp_tz as updated_at,
        createdat::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'timeoffs') }}
    where
        "_meta/op" != 'd'
        and deletedat is null
)

select *
from final
