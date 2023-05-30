{{ config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
) }}

select distinct
    ji.id as issue_id,
    fd.name as sla_name,
    sla.start_time as sla_start_time,
    sla.stop_time as sla_stop_time,
    sla.breached as is_sla_breached,
    round((sla.goal_duration / 3600000),2) as sla_goal_duration_hs,
    round((sla.remaining_time / 3600000),2) as sla_remaining_time_hs,
    round((sla.elapsed_time / 3600000),2) as elapsed_time_business_hs_open,
    iff(sla.breached = true, dateadd(hour, sla_goal_duration_hs, sla_start_time), null) as sla_breached_at,
    case
        when sla.stop_time is null
            then datediff(hour,current_date(),sla.start_time)
        else datediff(hour,sla.start_time,sla.stop_time)
    end as elapsed_time_calendar_hs_open,
    sla.paused as is_sla_paused
from -- noqa: PRS
    {{ source('jira','issue') }} as ji -- noqa: PRS
    left join {{ source('jira','sla') }} as sla -- noqa: PRS
        on ji.id = sla.issue_id
    left join {{ source('jira','issue_field_history') }} as ifh
        on ifh.value::string = sla.sla_id::string
    left join {{ source('jira','field') }} as fd
        on fd.id = ifh.field_id
where ji._fivetran_deleted = false