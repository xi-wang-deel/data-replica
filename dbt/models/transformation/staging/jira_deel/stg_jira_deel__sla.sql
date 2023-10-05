-- stg_jira_deel__sla.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        sla.issue_id,
        sla.sla_id,

        -- Strings


        -- Numerics
        sla.goal_duration,
        sla.elapsed_time,
        round((sla.goal_duration / 3600000),2) as sla_goal_duration_hs,
        round((sla.remaining_time / 3600000),2) as sla_remaining_time_hs,
        round((sla.elapsed_time / 3600000),2) as elapsed_time_business_hs_open,
        case
            when sla.stop_time is null then datediff(hour, current_date(), sla.start_time)
            else datediff(hour, sla.start_time, sla.stop_time)
        end as elapsed_time_calendar_hs_open,

        -- Booleans
        sla.breached as is_sla_breached,
        sla.paused as is_sla_paused,
        sla.within_calendar_hours as is_within_calendar_hours,
        sla.is_ongoing_cycle,

        -- Dates

        -- Timestamps
        sla.start_time as sla_start_time,
        sla.stop_time as sla_stop_time,
        sla._fivetran_synced

        -- Semi-structured data

    from
        {{ source('jira', 'sla') }} as sla
)

select *
from final