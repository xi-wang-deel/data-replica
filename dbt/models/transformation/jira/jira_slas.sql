{{ config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
) }}

with original_query as (
select distinct
    ji.id as issue_id,
    fd.name as sla_name,
    sla.start_time as sla_start_time,
    sla.stop_time as sla_stop_time,
    sla.breached as is_sla_breached,
    round((sla.goal_duration / 3600000),2) as sla_goal_duration_hs,
    round((sla.remaining_time / 3600000),2) as sla_remaining_time_hs,
    round((sla.elapsed_time / 3600000),2) as elapsed_time_business_hs_open,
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
and ifh.field_id not in ('customfield_13811') -- to fix customfields using sla_ids as values , raised the issue to CXAA
),

sla_initial_product_review as (
    select
        *,
        row_number() over (partition by issue_id,sla_name order by sla_start_time desc) as row_number -- to get the latest record as 1
        from original_query
    where sla_name = 'Initial product review'
),

sla_initial_product_review_last_record as (
    select
        issue_id,
        sla_name,
        sla_start_time,
        sla_stop_time,
        is_sla_breached,
        sla_goal_duration_hs,
        sla_remaining_time_hs,
        elapsed_time_business_hs_open,
        elapsed_time_calendar_hs_open,
        is_sla_paused
    from sla_initial_product_review
    where row_number = 1
),

union_all as (
    select *
    from original_query
    where sla_name != 'Initial product review'
        or sla_name is null
    union all
    select *
    from sla_initial_product_review_last_record
)

select *
from union_all