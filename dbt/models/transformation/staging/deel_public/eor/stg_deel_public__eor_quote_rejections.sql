-- stg_deel_public__eor_quote_rejections.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'eor_quote_rejection_id',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as eor_quote_rejection_id,
        eor_contract_id,
        rejected_by as rejected_by_profile_id,

        -- Strings
        rejection_type,
        rejection_reason,
        rejection_message,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data

    from {{ source('deel_public_stream', 'eor_quote_rejections') }}
    where "_meta/op" != 'd'
)

select *
from final
