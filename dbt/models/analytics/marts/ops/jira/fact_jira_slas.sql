-- fact_jira_slas.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with final as (
    select

        -- IDs
        _slas.issue_id,

        -- Strings
        _slas.sla_name,

        -- Numerics
        _slas.sla_goal_duration_hs,
        _slas.sla_remaining_time_hs,
        _slas.elapsed_time_business_hs_open,
        _slas.elapsed_time_calendar_hs_open,
        _slas.sla_occurrence_order_asc,
        _slas.sla_occurrence_order_desc,

        -- Booleans
        _slas.is_sla_breached,
        _slas.is_sla_paused,
        _slas.is_sla_first_occurrence,
        _slas.is_sla_last_occurrence,

        -- Dates

        -- Timestamps
        _slas.sla_start_time,
        _slas.sla_stop_time,
        _slas.sla_breached_at,
        _slas.first_status_update_after_breach_at,
        _slas.first_comment_after_breach_at

        -- Semi-structured data


    from
        {{ ref('int_jira_deel__slas') }} as _slas
)

select * from final
