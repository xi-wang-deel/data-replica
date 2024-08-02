-- stg_zendesk_support_deel__sla_policy_history.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        id as sla_policy_id,
        {{ dbt_utils.generate_surrogate_key(['id', 'updated_at']) }} as unique_key,

        -- Strings
        title,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'sla_policy_history') }}
)

select *
from final
