-- int_deel_hr_activation.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    transient = false,
    schema = 'deel_hr',
    tags = ['daily'],
    cluster_by=['reporting_date']
) }}

with product_data_hub as (

    select
        reporting_date,
        organization_id,
        max(case when metric_name = 'sum_habit_features_adopted_30d' then metric_value end) as sum_habit_features_adopted_30d,
        max(case when metric_category = 'enablement' then is_observed end) as has_setup_moment_on_date,
        max(case when metric_category = 'adoption' then is_observed end) as has_aha_moment_on_date,
        max(case when metric_category = 'activation' then is_observed end) as has_habit_moment_on_date

    from {{ ref('int_pdh_daily') }}
    where
        feature_category = 'hr'
        and feature_name = 'deel_hr'
    group by
        reporting_date,
        organization_id
),

legacy_first_time_offs as ( -- calculating the first time off event for each organization
    select
        profiles.organization_id,
        min(iff(lower(time_offs.status) in ('approved', 'used'), time_offs.updated_at::date, null)) as earliest_time_off_approved_date
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        inner join {{ ref('stg_deel_time_off__time_off_approvals') }} as approvals
            on time_offs.time_off_id = approvals.time_off_id
        inner join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id
    group by profiles.organization_id
),

legacy_setup as (

    select
        reporting_date,
        organization_id,
        is_deel_hr_active_on_date,
        has_workforce_data,
        user_workforce_size,
        csm_edited_workforce_size,
        total_workforce,
        active_count,
        workforce_source,
        percentage_workers_on_deel,
        has_workforce_decreased,
        have_active_workers_increased,
        n_days_from_deel_hr_first_snapshot,
        n_days_from_first_workforce_data,
        setup_reached_reason,
        workforce_source_on_setup_date,
        is_percentage_workers_on_deel_above_threshold,
        is_matching_setup_conditions,
        has_used_hris_integration_l90d,
        has_gp_or_hris_active_workers

    from {{ ref('int_deel_hr_activation_setup') }}
),

aggregated_results as (
    select distinct
        pdh.reporting_date,
        pdh.organization_id,
        pdh.sum_habit_features_adopted_30d,
        iff(pdh.sum_habit_features_adopted_30d >= 4, true, false) as is_num_habit_features_used_above_threshold,
        iff(is_num_habit_features_used_above_threshold and setup.is_matching_setup_conditions, true, false) as is_meeting_habit_conditions,
        pdh.has_setup_moment_on_date,
        pdh.has_aha_moment_on_date,
        pdh.has_habit_moment_on_date,

        --setup moment columns
        setup.is_deel_hr_active_on_date,
        setup.has_workforce_data,
        setup.user_workforce_size,
        setup.csm_edited_workforce_size,
        setup.total_workforce,
        setup.active_count,
        setup.workforce_source,
        setup.percentage_workers_on_deel,
        setup.has_workforce_decreased,
        setup.have_active_workers_increased,
        setup.n_days_from_deel_hr_first_snapshot,
        setup.n_days_from_first_workforce_data,
        setup.setup_reached_reason,
        setup.workforce_source_on_setup_date,
        setup.is_percentage_workers_on_deel_above_threshold,
        setup.is_matching_setup_conditions,
        setup.has_used_hris_integration_l90d,
        setup.has_gp_or_hris_active_workers,

        time_off.earliest_time_off_approved_date

    from product_data_hub as pdh
        left join legacy_setup as setup
            on
                pdh.organization_id = setup.organization_id
                and pdh.reporting_date = setup.reporting_date
        left join legacy_first_time_offs as time_off
            on
                pdh.organization_id = time_off.organization_id
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
        *
    from aggregated_results
)

select * from final
