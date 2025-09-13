-- deel_hr_activation

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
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

habit_moments as ( -- This CTE is used to find the earliest setup, aha, and habit moments for each organization.
    select
        organization_id,
        min(case when has_setup_moment_on_date then reporting_date end) as setup_date,
        min(case when has_aha_moment_on_date then reporting_date end) as aha_date,
        min(case when has_habit_moment_on_date then reporting_date end) as habit_date,
        max_by(sum_habit_features_adopted_30d, reporting_date) as sum_habit_features_adopted_30d,
        max_by(active_count, reporting_date) as current_active_workers,
        max_by(total_workforce, reporting_date) as current_total_workforce,
        max_by(workforce_source, reporting_date) as current_workforce_source,
        max_by(percentage_workers_on_deel, reporting_date) as percentage_workers_on_deel,
        max_by(setup_reached_reason, reporting_date) as setup_reached_reason,
        max_by(workforce_source_on_setup_date, reporting_date) as workforce_source_on_setup_date,
        max_by(is_percentage_workers_on_deel_above_threshold, reporting_date) as is_percentage_workers_on_deel_above_threshold,
        max_by(is_num_habit_features_used_above_threshold, reporting_date) as is_num_habit_features_used_above_threshold,
        max_by(has_used_hris_integration_l90d, reporting_date) as has_used_hris_integration_l90d,
        max_by(has_gp_or_hris_active_workers, reporting_date) as has_gp_or_hris_active_workers

    from
        {{ ref('int_deel_hr_activation') }}
    group by
        organization_id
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

base_time_off_policies as (
    select
        organization_id,
        policy_id,
        policy_first_assigned_at,
        policy_created_at
    from {{ ref('time_off_policies') }}
    where policy_origin_type in ('CLIENT', 'ONBOARDING') --manually created policies
),

time_off_data as (
    select
        organization_id,
        min(policy_first_assigned_at) as policy_first_assigned_at,
        min(policy_created_at) as policy_created_at
    from base_time_off_policies
    group by organization_id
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
        inner join habit_moments as hm
            on tor.organization_id = hm.organization_id
    where
        tor.status in ('USED', 'APPROVED')
        and tor.approved_at >= hm.setup_date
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
        date_trunc(day, custom_field_created_at) as created_at
    from {{ ref('deel_hr_custom_field_usage') }}
    qualify row_number() over (partition by organization_id order by custom_field_created_at asc) = 1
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
    group by all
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
    qualify row_number() over (partition by organization_id order by created_at asc) = 1
),

obms as (
    select distinct organization_id
    from {{ ref('int_gainsight_success_plan_by_product') }}
    where
        success_plan_type = 'HRIS'
        and success_plan_status in ('Complete', 'In Progress')
),

final as (
    select
        org.organization_id,
        org.company_segment,
        to_date(org.deel_hr_access_status_changed_at) as dhr_last_enabled_date,
        iff(org.csm_email in ('success@deel.com', 'support@deel.com') or org.csm_email is null, false, true) as has_csm,
        iff(obms.organization_id is null, false, true) as has_hris_obm,
        coalesce(org.first_payment_date, org.platform_created_at) as org_creation_date,
        habit_moments.setup_date,
        habit_moments.aha_date,
        habit_moments.habit_date,
        iff(habit_moments.setup_date is not null, true, false) as has_reached_setup_moment,
        iff(habit_moments.aha_date is not null, true, false) as has_reached_aha_moment,
        iff(habit_moments.habit_date is not null, true, false) as has_reached_habit_moment,
        habit_moments.sum_habit_features_adopted_30d,
        habit_moments.current_total_workforce,
        habit_moments.current_active_workers,
        habit_moments.percentage_workers_on_deel,
        habit_moments.current_workforce_source,
        habit_moments.setup_reached_reason,
        habit_moments.workforce_source_on_setup_date,
        habit_moments.is_percentage_workers_on_deel_above_threshold,
        habit_moments.is_num_habit_features_used_above_threshold,
        habit_moments.has_used_hris_integration_l90d,
        habit_moments.has_gp_or_hris_active_workers,
        org.company_size_segment,
        case when habit_moments.setup_date is not null then td.diff end as worker_diff_on_setup_date,
        td.diff as worker_diff_on_termination_date,
        case when habit_moments.setup_date is not null then datediff(day, org_creation_date, habit_moments.setup_date) end
            as days_between_creation_and_setup,
        to_date(td.snapshot_date) as largest_termination_date,
        to_date(tod.policy_created_at) as first_time_off_policy_date,
        to_date(tod.policy_first_assigned_at) as first_time_off_policy_assigned_date,
        to_date(tord.request_created_date) as first_time_off_request_date,
        to_date(torad.request_approved_date) as first_time_off_approval_date,
        to_date(wod.created_at) as first_workflow_date,
        to_date(cfd.created_at) as first_custom_field_date,
        to_date(ocd.org_chart_threshold_reached_date) as org_chart_threshold_reached_date,
        to_date(mud.first_mass_upload_date) as first_mass_upload_date,
        ocd.ratio as relationships_to_active_ratio_on_threshold_reached_date,
        iff(first_time_off_policy_date is not null, 1, 0) as has_timeoff_policy,
        iff(first_time_off_request_date is not null, 1, 0) as has_created_timeoff_request,
        iff(first_time_off_approval_date is not null, 1, 0) as has_approved_timeoff_request,
        iff(first_workflow_date is not null, 1, 0) as has_used_workflow,
        iff(first_custom_field_date is not null, 1, 0) as has_used_custom_fields,
        iff(org_chart_threshold_reached_date is not null, 1, 0) as has_reached_org_chart_threshold,
        iff(first_mass_upload_date is not null, 1, 0) as has_used_mass_upload,
        has_timeoff_policy
        + has_created_timeoff_request
        + has_approved_timeoff_request
        + has_used_workflow
        + has_used_custom_fields
        + has_reached_org_chart_threshold
        + has_used_mass_upload as count_features_used

    from
        {{ ref('base_organization') }} as org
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
        left join mass_upload_data as mud
            on org.organization_id = mud.organization_id
        left join habit_moments
            on org.organization_id = habit_moments.organization_id
        left join obms
            on org.organization_id = obms.organization_id
    where org.deel_hr_enabled
)

select *
from final
