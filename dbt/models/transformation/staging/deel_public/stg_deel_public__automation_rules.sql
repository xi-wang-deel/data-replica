-- stg_deel_public__automation_rules.sql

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
        id as automation_rule_id,

        -- Strings
        rulename as name,
        type,

        -- Numerics

        -- Booleans
        active as is_active

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ source('deel_public_stream', 'automationrules') }}
    where "_meta/op" != 'd'
)

select *
from final
