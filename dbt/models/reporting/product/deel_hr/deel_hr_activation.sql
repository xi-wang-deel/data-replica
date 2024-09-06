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
        date_trunc(day, snapshot_date) as snapshot_date,
        active_count,
        lag(active_count, 1, 0) over (partition by organization_id order by snapshot_date asc) as last_active_count,
        case when last_active_count = 0 then null else active_count - last_active_count end as diff
    from {{ ref('deel_hr_usage') }}
),

setup_data as (
    select
        organization_id,
        date_trunc(day, snapshot_date) as snapshot_date,
        diff,
        row_number() over (partition by organization_id order by diff desc) as n
    from pre_data
    where diff is not null
    qualify n = 1
),

termination_data as (
    select
        organization_id,
        date_trunc(day, snapshot_date) as snapshot_date,
        diff,
        row_number() over (partition by organization_id order by diff asc) as n
    from pre_data
    where diff is not null
    qualify n = 1
),

time_off_data as (
    select
        organization_id,
        date_trunc(day, policy_created_at) as policy_created_at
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
    select
        tor.organization_id,
        date_trunc(day, tor.approved_at) as request_approved_date
    from {{ ref('time_off_requests') }} as tor
        inner join setup_data as sd on tor.organization_id = sd.organization_id
    where
        tor.status in ('USED', 'APPROVED')
        and tor.approved_at >= sd.snapshot_date
    qualify row_number() over (partition by tor.organization_id order by tor.created_at asc) = 1
),

workflow_data as (
    select
        organization_id,
        date_trunc(day, created_at) as created_at
    from {{ ref('deel_hr_workflows') }}
    qualify row_number() over (partition by organization_id order by created_at asc) = 1
),

custom_field_data as (
    select
        organization_id,
        date_trunc(day, created_at) as created_at
    from {{ ref('deel_hr_custom_field_usage') }}
    qualify row_number() over (partition by organization_id order by created_at asc) = 1
),

current_workers as (
    select
        organization_id,
        active_count as current_active_workers
    from {{ ref('deel_hr_usage') }}
    qualify row_number() over (partition by organization_id order by snapshot_date desc) = 1
),

pre_habit as (
    select
        organization_id,
        reporting_date,
        sum(
            count_time_offs + count_custom_data_reports
            + count_custom_fields + count_dashboards + count_direct_employees_offboarded + count_direct_employees_onboarded
            + count_mass_edits + count_org_chart + count_workflows_used
        ) over (partition by organization_id order by reporting_date rows between 30 preceding and current row) as rolling_30_day_count
    from {{ ref('int_organization_deelhr_daily') }}
    where
        business_unit = 'hris_people_software'
        and organization_id != 'no_organization_attributed'
        and reporting_date >= '2023-01-01'
),

habit_moment as (
    select
        ph.organization_id,
        min(ph.reporting_date) as habit_date
    from pre_habit as ph
        inner join time_off_request_approved_data as torad
            on ph.organization_id = torad.organization_id
    where
        ph.rolling_30_day_count >= 5
        and ph.reporting_date >= torad.request_approved_date
    group by 1
),

org_chart_transform as (
    select
        date_trunc(day, hr.created_at) as date,
        hr.organization_id,
        dhu.active_count,
        count(distinct hr.hris_relationship_id) as count_relationships,
        sum(count_relationships)
            over (partition by hr.organization_id order by date asc rows between unbounded preceding and current row)
            as running_sum_relationships,
        case when dhu.active_count != 0 then running_sum_relationships / dhu.active_count else 0 end as ratio
    from
        {{ ref('int_deel_hr__hris_relationships') }} as hr
        left join {{ ref('deel_hr_usage') }} as dhu
            on
                hr.organization_id = dhu.organization_id
                and dhu.snapshot_date = date_trunc(day, hr.created_at)
    group by 1, 2, 3
    having count_relationships > 0
),

org_chart_data as (
    select
        organization_id,
        ratio,
        date_trunc(day, date) as org_chart_threshold_reached_date
    from org_chart_transform
    where ratio > 0.85
    qualify row_number() over (partition by organization_id order by date asc) = 1
),

mass_upload_data as (
    select
        organization_id,
        date_trunc(day, created_at) as first_mass_upload_date
    from {{ ref('int_contracts') }}
    where was_in_mass_upload
    qualify row_number() over (partition by organization_id order by first_mass_upload_date asc) = 1
),

new_existing_client_flag as (
    select
        aca.organization_id,
        min(case when aca.contract_type_group != 'hris' then aca.activated_at end) as first_activated_contracts_non_hr_direct_employee
    from {{ ref('int_all_contracts_activity') }} as aca
    where aca.is_active_on_date = true
    group by 1
),

final as (
    select
        org.organization_id,
        case
            when flag.first_activated_contracts_non_hr_direct_employee is null then 'New Company'
            when org.deel_hr_access_status_changed_at < flag.first_activated_contracts_non_hr_direct_employee then 'New Company'
            else 'Existing Company'
        end as new_existing_client_flag,
        org.company_size_segment,
        case
            when to_number(regexp_substr(org.company_size_segment, ' \\d+')) = 1 then 10 else
                to_number(regexp_substr(org.company_size_segment, ' \\d+'))
        end as lower_bound_workers,
        to_number(regexp_substr(org.company_size_segment, '-(\\d+)')) * -1 as upper_bound_workers,
        cw.current_active_workers,
        case
            when org.total_workforce is not null
                then
                    case
                        when cw.current_active_workers >= org.total_workforce then 'Likely'
                        when cw.current_active_workers < org.total_workforce then 'Unlikely'
                    end
            when cw.current_active_workers >= upper_bound_workers then 'Likely'
            when cw.current_active_workers >= upper_bound_workers and cw.current_active_workers >= lower_bound_workers then 'Likely'
            when lower_bound_workers = 2000 and cw.current_active_workers > lower_bound_workers then 'Likely'
            when cw.current_active_workers < lower_bound_workers then 'Unlikely'
            when cw.current_active_workers >= lower_bound_workers and cw.current_active_workers < upper_bound_workers then 'Maybe'
            when (lower_bound_workers is null and upper_bound_workers is null) or cw.current_active_workers is null then 'No data'
        end as is_all_workforce_in_deel,
        to_date(org.deel_hr_access_status_changed_at) as dhr_enabled_date,
        case when is_all_workforce_in_deel in ('Maybe', 'Likely') then to_date(sd.snapshot_date) end as setup_date,
        case when setup_date is not null then to_date(torad.request_approved_date) end as aha_date,
        case when aha_date is not null then hm.habit_date end as habit_date,
        case when is_all_workforce_in_deel in ('Maybe', 'Likely') then sd.diff end as worker_diff_on_setup_date,
        td.diff as worker_diff_on_termination_date,
        case when is_all_workforce_in_deel in ('Maybe', 'Likely') then datediff(day, dhr_enabled_date, setup_date) end
            as days_between_enable_and_setup,
        to_date(td.snapshot_date) as largest_termination_date,
        to_date(tod.policy_created_at) as first_time_off_policy_date,
        to_date(tord.request_created_date) as first_time_off_request_date,
        to_date(torad.request_approved_date) as first_time_off_approval_date,
        to_date(wod.created_at) as first_workflow_date,
        to_date(cfd.created_at) as first_custom_field_date,
        to_date(ocd.org_chart_threshold_reached_date) as org_chart_threshold_reached_date,
        to_date(mud.first_mass_upload_date) as first_mass_upload_date,
        ocd.ratio as relationships_to_active_ratio_on_threshold_reached_date,
        case when first_time_off_policy_date is not null then 1 else 0 end as has_timeoff_policy,
        case when first_time_off_request_date is not null then 1 else 0 end as has_created_timeoff_request,
        case when first_time_off_approval_date is not null then 1 else 0 end as has_approved_timeoff_request,
        case when first_workflow_date is not null then 1 else 0 end as has_used_workflow,
        case when first_custom_field_date is not null then 1 else 0 end as has_used_custom_fields,
        case when org_chart_threshold_reached_date is not null then 1 else 0 end as has_reached_org_chart_threshold,
        case when first_mass_upload_date is not null then 1 else 0 end as has_used_mass_upload,
        has_timeoff_policy
        + has_created_timeoff_request
        + has_approved_timeoff_request
        + has_used_workflow
        + has_used_custom_fields
        + has_reached_org_chart_threshold
        + has_used_mass_upload as count_features_used

    from
        {{ ref('dim_organization') }} as org
        left join setup_data as sd
            on org.organization_id = sd.organization_id
        left join termination_data as td
            on org.organization_id = td.organization_id
        left join time_off_data as tod
            on org.organization_id = tod.organization_id
        left join time_off_request_data as tord
            on org.organization_id = tord.organization_id
        left join time_off_request_approved_data as torad
            on org.organization_id = torad.organization_id
        left join workflow_data as wod
            on org.organization_id = wod.organization_id
        left join custom_field_data as cfd
            on org.organization_id = cfd.organization_id
        left join org_chart_data as ocd
            on org.organization_id = ocd.organization_id
        left join current_workers as cw
            on org.organization_id = cw.organization_id
        left join mass_upload_data as mud
            on org.organization_id = mud.organization_id
        left join new_existing_client_flag as flag
            on org.organization_id = flag.organization_id
        left join habit_moment as hm
            on org.organization_id = hm.organization_id
    where org.deel_hr_enabled
)

select *
from final
