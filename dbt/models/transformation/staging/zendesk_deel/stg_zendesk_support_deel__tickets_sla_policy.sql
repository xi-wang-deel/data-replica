-- stg_zendesk_support_deel__tickets_sla_policy.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'sla_policy_id', 'policy_applied_at']) }} as unique_key,
        ticket_id,
        sla_policy_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        policy_applied_at::timestamp_tz as policy_applied_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_sla_policy') }}
)

select *
from final
