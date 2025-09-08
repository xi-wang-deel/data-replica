-- stg_deel_payments__assignment_rules.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as assignment_rules_id,
        assignee_id,
        legal_entity_id,
        -- Strings
        country,
        payout_type,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data

    from {{ source('deel_payments_stream', 'assignment_rules') }}
    where
        "_meta/op" != 'd'
)

select *
from final
