-- stg_zendesk_support_deel__sla_policy_history.sql

{{ config(
    materialized = 'table',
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
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        policy_metrics

    from {{ source('zendesk_support_stream', 'sla_policies') }}
    qualify row_number() over (partition by sla_policy_id, updated_at order by flow_published_at desc) = 1 -- Filter out duplicated transactions or when updated date is not updated
)

select *
from final
