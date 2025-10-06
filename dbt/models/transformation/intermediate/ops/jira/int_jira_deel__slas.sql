-- int_jira_deel__slas.sql

{{ config(
    materialized = 'view',
    schema = 'ops',
    tags = ['jira']
) }}

with slas as (
    select *
    from {{ ref('base_jira_deel__slas') }}
),

final as (
    select

        -- IDs
        slas.issue_id,
        slas.sla_breach_assignee_id,

        -- Strings
        slas.sla_name,
        slas.sla_category,
        slas.sla_breach_assignee_name,

        -- Numerics
        slas.sla_goal_duration_hs,
        slas.sla_goal_duration_seconds,
        slas.sla_remaining_time_hs,
        slas.elapsed_time_business_hs_open,
        slas.elapsed_time_calendar_hs_open,
        slas.elapsed_time_business_seconds_open,
        slas.elapsed_time_calendar_seconds_open,
        slas.sla_occurrence_order_asc,
        slas.sla_occurrence_order_desc,

        -- Booleans
        slas.is_sla_breached,
        slas.is_sla_paused,
        slas.is_sla_first_occurrence,
        slas.is_sla_last_occurrence,
        slas.is_sla_to_be_filtered,

        -- Dates

        -- Timestamps
        slas.sla_start_time,
        slas.sla_stop_time,
        slas.sla_breached_at,
        slas.first_status_update_after_breach_at,
        slas.first_comment_after_breach_at

        -- Semi-structured data


    from
        slas
)

select *
from final
