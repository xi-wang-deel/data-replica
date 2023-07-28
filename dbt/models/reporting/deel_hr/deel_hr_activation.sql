-- deel_hr_activation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with pre_data as (
    select
        organization_id,
        snapshot_date,
        active_count,
        lag(active_count, 1, 0) over (partition by organization_id  order by snapshot_date asc) as last_active_count,
        case when last_active_count = 0 then null else active_count-last_active_count end as diff
    from {{ ref('deel_hr_usage') }}
),

setup_data as (
    select
        organization_id,
        snapshot_date,
        diff,
        row_number() over (partition by organization_id order by diff desc) as n
    from pre_data
    where diff is not null
    qualify n = 1
),

termination_data as (
    select
        organization_id,
        snapshot_date,
        diff,
        row_number() over (partition by organization_id order by diff asc) as n
    from pre_data
    where diff is not null
    qualify n = 1
),

time_off_data as (
    select
        organization_id,
        policy_created_at
    from {{ ref('time_off_policies') }}
    qualify row_number() over (partition by organization_id order by policy_created_at asc) = 1
),

time_off_request_data as (
    select
        organization_id,
        date_trunc(day, created_at) as request_created_date
    from {{ ref('time_off_requests') }}
    qualify row_number() over (partition by organization_id order by created_at asc) = 1
),

time_off_request_approved_data as (
         select organization_id,
                date_trunc(day, approved_at) as request_approved_date
         from {{ ref('time_off_requests') }}
         where status in ('USED','APPROVED')
         qualify row_number() over (partition by organization_id order by created_at asc) = 1
     ),

workflow_data as (
    select
        organization_id,
        created_at
    from {{ ref('deel_hr_workflows') }}
    QUALIFY row_number() over (partition by organization_id order by created_at asc) = 1
),

custom_field_data as (
    select
        organization_id,
        created_at
    from {{ ref('deel_hr_custom_field_usage') }}
    QUALIFY row_number() over (partition by organization_id order by created_at asc) = 1
),

current_workers as (
    select
        organization_id,
        active_count as current_active_workers
    from {{ ref('deel_hr_usage') }}
    where snapshot_date = current_date 
),

org_chart_transform as (
    select
        date_trunc(day, created_at) as date,
        hr.organization_id,
        dhu.ACTIVE_COUNT,
        count(distinct hr.hris_relationship_id) as count_relationships,
        sum(count_relationships) over (partition by hr.organization_id order by date asc rows between unbounded preceding and current row) as running_sum_relationships,
        case when active_count != 0 then running_sum_relationships/dhu.active_count else 0 end as ratio
    from
        {{ ref('int_deel_hr__hris_relationships') }} as hr
    left join {{ ref('deel_hr_usage') }} as dhu
        on hr.organization_id = dhu.organization_id
        and dhu.snapshot_date = date_trunc(day, hr.created_at)
    group by 1,2,3
    having count_relationships > 0
),

org_chart_data as (
    select
        organization_id,
        ratio,
        date as org_chart_threshold_reached_date
    from org_chart_transform
    where ratio > 0.85
    qualify row_number() over (partition by organization_id order by date asc) = 1
),

final as (
    select
        org.organization_id,
        org.company_size_segment,
        case when to_number(regexp_substr(org.company_size_segment, ' \\d+')) = 1 then 10 else to_number(regexp_substr(org.company_size_segment, ' \\d+')) end AS lower_bound_workers,
        to_number(regexp_substr(org.company_size_segment, '-(\\d+)'))*-1 AS upper_bound_workers,
        cw.current_active_workers,
        case when current_active_workers >= upper_bound_workers then 'Likely'
            when current_active_workers >= upper_bound_workers and current_active_workers >= lower_bound_workers then 'Likely'
            when lower_bound_workers = 2000 and current_active_workers > lower_bound_workers then 'Likely'
            when current_active_workers < lower_bound_workers then 'Unlikely'
            when current_active_workers >= lower_bound_workers and current_active_workers < upper_bound_workers then 'Maybe'
            when (lower_bound_workers is null and upper_bound_workers is null) or current_active_workers is null then 'No data' end as is_all_workforce_in_deel,
        date_trunc(day, org.deel_hr_access_status_changed_at) as dhr_enabled_date,
        case when is_all_workforce_in_deel in ('Maybe','Likely') then sd.snapshot_date else null end as setup_date,
        case when is_all_workforce_in_deel in ('Maybe','Likely') then sd.diff else null end as worker_diff_on_setup_date,
        td.diff as worker_diff_on_termination_date,
        case when is_all_workforce_in_deel in ('Maybe','Likely') then datediff(day, dhr_enabled_date, setup_date) else null end as days_between_enable_and_setup,
        td.snapshot_date as largest_termination_date,
        tod.policy_created_at as first_time_off_policy_date,
        tord.request_created_date as first_time_off_request_date,
        torad.request_approved_date as first_time_off_approval_date,
        wod.created_at as first_workflow_date,
        cfd.created_at as first_custom_field_date,
        ocd.org_chart_threshold_reached_date as org_chart_threshold_reached_date,
        ocd.ratio as relationships_to_active_ratio_on_threshold_reached_date,
        case when first_time_off_policy_date is not null then 1 else 0 end as has_timeoff_policy,
        case when first_time_off_request_date is not null then 1 else 0 end as has_created_timeoff_request,
        case when first_time_off_approval_date is not null then 1 else 0 end as has_approved_timeoff_request,
        case when first_workflow_date is not null then 1 else 0 end as has_used_workflow,
        case when first_custom_field_date is not null then 1 else 0 end as has_used_custom_fields,
        case when org_chart_threshold_reached_date is not null then 1 else 0 end as has_reached_org_chart_threshold

    from
        {{ ref('dim_organization') }} as org
        left join setup_data as sd on org.organization_id = sd.organization_id
        left join termination_data td on org.ORGANIZATION_ID = td.ORGANIZATION_ID
        left join time_off_data tod on org.ORGANIZATION_ID = tod.ORGANIZATION_ID
        left join time_off_request_data tord on org.ORGANIZATION_ID = tord.ORGANIZATION_ID
        left join time_off_request_approved_data torad on org.ORGANIZATION_ID = torad.ORGANIZATION_ID
        left join workflow_data wod on org.ORGANIZATION_ID = wod.ORGANIZATION_ID
        left join custom_field_data cfd on org.ORGANIZATION_ID = cfd.ORGANIZATION_ID
        left join org_chart_data ocd on org.ORGANIZATION_ID = ocd.ORGANIZATION_ID
        left join current_workers cw on org.ORGANIZATION_ID = cw.ORGANIZATION_ID
    where org.deel_hr_enabled
)

select *
from final
