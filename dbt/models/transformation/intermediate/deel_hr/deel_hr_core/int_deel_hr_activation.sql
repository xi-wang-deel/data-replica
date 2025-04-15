-- int_deel_hr_activation.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where date between '2023-01-01' and current_date()
),

cross_join as ( -- cross join date_spine with organization ids
    select
        date_base.date as date,
        organizations.organization_id
    from date_base
        cross join {{ ref('base_organization') }} as organizations
),

first_time_offs as ( -- calculating the first time off event for each organization
    select
        profiles.organization_id as organization_id,
        min(iff(lower(time_offs.status) in ('approved', 'used'), time_offs.updated_at::date, null)) as earliest_time_off_approved_date
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        inner join {{ ref('stg_deel_time_off__time_off_approvals') }} as approvals
            on time_offs.time_off_id = approvals.time_off_id
        inner join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id
    group by profiles.organization_id
),


product_data_hub_features as (
    select
        reporting_date,
        organization_id,
        max(case when feature_name = 'temp_deel_hr_time_off_usage' then is_adopted end) as deel_hr_time_off_usage,
        max(case when feature_name = 'temp_deel_hr_time_off_usage' then output_metric end) as count_time_offs,
        max(case when feature_name = 'temp_deel_hr_mass_editing' then is_adopted end) as deel_hr_mass_editing,
        max(case when feature_name = 'temp_deel_hr_mass_editing' then output_metric end) as count_mass_edits,
        max(case when feature_name = 'temp_deel_hr_direct_employee_onboarding' then is_adopted end) as deel_hr_direct_employee_onboarding,
        max(case when feature_name = 'temp_deel_hr_direct_employee_onboarding' then output_metric end) as count_direct_employees_onboarded,
        max(case when feature_name = 'temp_deel_hr_dashboards' then is_adopted end) as deel_hr_dashboards,
        max(case when feature_name = 'temp_deel_hr_dashboards' then output_metric end) as count_dashboards,
        max(case when feature_name = 'temp_deel_hr_custom_reports' then is_adopted end) as deel_hr_custom_reports,
        max(case when feature_name = 'temp_deel_hr_custom_reports' then output_metric end) as count_custom_data_reports,
        max(case when feature_name = 'temp_deel_hr_org_chart_relationships' then is_adopted end) as deel_hr_org_chart_relationships,
        max(case when feature_name = 'temp_deel_hr_org_chart_relationships' then output_metric end) as count_org_chart,
        max(case when feature_name = 'temp_deel_hr_direct_employee_offboarding' then is_adopted end) as deel_hr_direct_employee_offboarding,
        max(case when feature_name = 'temp_deel_hr_direct_employee_offboarding' then output_metric end) as count_direct_employees_offboarded,
        max(case when feature_name = 'temp_deel_hr_direct_employee_logins' then is_adopted end) as deel_hr_direct_employee_logins,
        max(case when feature_name = 'temp_deel_hr_direct_employee_logins' then output_metric end) as count_direct_employees_logged_in,
        max(case when feature_name = 'temp_deel_hr_workflows_engagement' then is_adopted end) as deel_hr_workflows_engagement,
        max(case when feature_name = 'temp_deel_hr_workflows_engagement' then output_metric end) as count_workflows_used,
        max(case when feature_name = 'temp_deel_hr_custom_fields_usage' then is_adopted end) as deel_hr_custom_fields_usage,
        max(case when feature_name = 'temp_deel_hr_custom_fields_usage' then output_metric end) as count_custom_fields_used,
        max(case when feature_name = 'deel_hr_setup' then is_adopted end) as deel_hr_setup
    from
        {{ ref('int_pdh_unified') }}
    where
        feature_name in (
            'deel_hr_time_off',
            'deel_hr_setup',
            'deel_hr_custom_fields',
            'deel_hr_workflows_adoption',
            'temp_deel_hr_time_off_usage',
            'temp_deel_hr_mass_editing',
            'temp_deel_hr_direct_employee_onboarding',
            'temp_deel_hr_dashboards',
            'temp_deel_hr_custom_reports',
            'temp_deel_hr_org_chart_relationships',
            'temp_deel_hr_custom_fields_usage',
            'temp_deel_hr_direct_employee_offboarding',
            'temp_deel_hr_direct_employee_logins',
            'temp_deel_hr_workflows_engagement'
        )
        and metric_category = 'adoption'
    group by
        reporting_date,
        organization_id
),

aggregated_results as (
    select
        cross_join.date as reporting_date,
        cross_join.organization_id::varchar as organization_id,
        first_time_offs.earliest_time_off_approved_date,

        --setup moment columns
        setup.is_deel_hr_active_on_date,
        setup.has_workforce_data,
        setup.cognism_workforce_size,
        setup.user_workforce_size,
        setup.csm_edited_workforce_size,
        setup.total_workforce,
        setup.active_count,

        -- hris direct employees offboarding
        coalesce(product_data_hub_features.count_direct_employees_offboarded, 0) as count_direct_employees_offboarded,
        product_data_hub_features.deel_hr_direct_employee_offboarding as are_direct_employees_offboarded_on_date,

        -- hris direct employees onboarding
        coalesce(product_data_hub_features.count_direct_employees_onboarded, 0) as count_direct_employees_onboarded,
        product_data_hub_features.deel_hr_direct_employee_onboarding as are_direct_employees_onboarded_on_date,

        -- custom fields
        coalesce(product_data_hub_features.count_custom_fields_used, 0) as count_custom_fields_used,
        product_data_hub_features.deel_hr_custom_fields_usage as is_custom_fields_used_on_date,

        -- workflows created
        coalesce(product_data_hub_features.count_workflows_used, 0) as count_workflows_used,
        product_data_hub_features.deel_hr_workflows_engagement as is_workflow_used_on_date,

        -- time offs
        coalesce(product_data_hub_features.count_time_offs, 0) as count_time_offs,
        product_data_hub_features.deel_hr_time_off_usage as is_time_offs_used_on_date,

        -- mass edits
        coalesce(product_data_hub_features.count_mass_edits, 0) as count_mass_edits,
        product_data_hub_features.deel_hr_mass_editing as is_mass_edits_used_on_date,

        -- custom data reports
        coalesce(product_data_hub_features.count_custom_data_reports, 0) as count_custom_data_reports,
        product_data_hub_features.deel_hr_custom_reports as is_custom_data_reports_used_on_date,

        -- dashboards
        coalesce(product_data_hub_features.count_dashboards, 0) as count_dashboards,
        product_data_hub_features.deel_hr_dashboards as is_dashboards_used_on_date,

        -- logins
        coalesce(product_data_hub_features.count_direct_employees_logged_in, 0) as count_direct_employees_logged_in,
        product_data_hub_features.deel_hr_direct_employee_logins as are_direct_employees_logged_in_on_date,

        -- org chart
        coalesce(product_data_hub_features.count_org_chart, 0) as count_org_chart,
        product_data_hub_features.deel_hr_org_chart_relationships as is_org_chart_used_on_date,

        iff(
            is_custom_fields_used_on_date
            or are_direct_employees_onboarded_on_date
            or are_direct_employees_offboarded_on_date
            or is_workflow_used_on_date
            or is_custom_data_reports_used_on_date
            or is_dashboards_used_on_date
            or are_direct_employees_logged_in_on_date
            or is_time_offs_used_on_date
            or count_org_chart
            or is_mass_edits_used_on_date,
            true, false
        ) as is_deel_hr_feature_active_on_date,

        -- summing the number of features used on the date
        case when is_custom_fields_used_on_date then 1 else 0 end
        + case when are_direct_employees_onboarded_on_date then 1 else 0 end
        + case when are_direct_employees_offboarded_on_date then 1 else 0 end
        + case when is_workflow_used_on_date then 1 else 0 end
        + case when is_custom_data_reports_used_on_date then 1 else 0 end
        + case when is_dashboards_used_on_date then 1 else 0 end
        + case when are_direct_employees_logged_in_on_date then 1 else 0 end
        + case when is_time_offs_used_on_date then 1 else 0 end
        + case when is_org_chart_used_on_date then 1 else 0 end
        + case when is_mass_edits_used_on_date then 1 else 0 end as daily_sum_features_used,

        -- moments (setup, aha, habit), once they are reached they are true going forward
        sum(daily_sum_features_used) over (
            partition by cross_join.organization_id
            order by cross_join.date
            rows between 28 preceding and current row
        ) as sum_features_used_28d,

        conditional_true_event(product_data_hub_features.deel_hr_setup) over (
            partition by cross_join.organization_id
            order by cross_join.date
        ) > 0 as has_setup_moment_on_date
    from cross_join
        left join product_data_hub_features
            on
                cross_join.organization_id = product_data_hub_features.organization_id
                and cross_join.date = product_data_hub_features.reporting_date
        left join {{ ref('int_deel_hr_activation_setup') }} as setup
            on
                cross_join.organization_id = setup.organization_id
                and cross_join.date = setup.reporting_date
        left join first_time_offs -- first time off event date
            on
                cross_join.organization_id = first_time_offs.organization_id
                and cross_join.date = first_time_offs.earliest_time_off_approved_date
),

final as (
    select
        *,
        case
            when has_setup_moment_on_date
                then conditional_true_event(
                    earliest_time_off_approved_date >= reporting_date
                ) over (partition by organization_id order by reporting_date) > 0
            else false
        end as has_aha_moment_on_date,
        case
            when has_aha_moment_on_date
                then
                    conditional_true_event(sum_features_used_28d > 5) over (
                        partition by organization_id
                        order by reporting_date
                    ) > 0
            else false
        end as has_habit_moment_on_date
    from aggregated_results
)

select
    {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
    reporting_date,
    organization_id,
    is_deel_hr_active_on_date,
    has_workforce_data,
    cognism_workforce_size,
    user_workforce_size,
    csm_edited_workforce_size,
    total_workforce,
    active_count,
    earliest_time_off_approved_date,
    count_direct_employees_onboarded,
    count_direct_employees_offboarded,
    are_direct_employees_offboarded_on_date,
    are_direct_employees_onboarded_on_date,
    count_custom_fields_used,
    is_custom_fields_used_on_date,
    count_workflows_used,
    is_workflow_used_on_date,
    count_time_offs,
    is_time_offs_used_on_date,
    count_mass_edits,
    is_mass_edits_used_on_date,
    count_custom_data_reports,
    is_custom_data_reports_used_on_date,
    count_dashboards,
    is_dashboards_used_on_date,
    count_direct_employees_logged_in,
    are_direct_employees_logged_in_on_date,
    count_org_chart,
    is_org_chart_used_on_date,
    is_deel_hr_feature_active_on_date,
    daily_sum_features_used,
    sum_features_used_28d,

    -- habit moments
    has_setup_moment_on_date,
    has_aha_moment_on_date,
    has_habit_moment_on_date

from final
