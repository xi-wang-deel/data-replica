--zendesk_support_deel__slas.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

with int_slas as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
    where metric_granularity = 'ticket'
),

final as (
    select

        -- IDs
        unique_key,
        ticket_id,
        instance_id,
        root_ticket_id,
        sla_breach_assignee_id,
        metric_fulfilled_assignee_id,

        -- Strings
        metric,
        sla_name,
        sla_breach_assignee_name,
        metric_fulfilled_assignee_name,
        metric_source,
        sla_source,
        metric_granularity,

        -- Numerics
        sla_target_in_minutes,
        calendar_seconds_used_to_fulfill_sla,
        business_seconds_used_to_fulfill_sla,
        calendar_minutes_used_to_fulfill_sla,
        business_minutes_used_to_fulfill_sla,

        -- Booleans
        is_sla_breached,
        is_metric_fulfilled,
        has_sla_target,
        is_target_in_business_hours,

        -- Dates


        -- Timestamps
        metric_activated_at,
        metric_fulfilled_at,
        sla_breached_at

    -- Semi-structured data


    from
        int_slas
)

select *
from final
