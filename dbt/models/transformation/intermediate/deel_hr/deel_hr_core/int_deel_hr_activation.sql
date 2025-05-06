-- int_deel_hr_activation.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    on_schema_change = 'sync_all_columns',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where
        date between '2023-01-01' and current_date()
        {% if is_incremental() %}
            and date >= (select max(this.reporting_date) from {{ this }} as this)
        {% endif %}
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

product_data_hub as (

    select
        reporting_date,
        organization_id,
        max(case when feature_name = 'deel_hr_custom_fields' then is_observed end) as custom_fields_is_adopted,
        max(case when feature_name = 'deel_hr_custom_reports' then is_observed end) as custom_reports_is_adopted,
        max(case when feature_name = 'deel_hr_dashboards' then is_observed end) as dashboards_is_adopted,
        max(case when feature_name = 'deel_hr_direct_employee_logins' then is_observed end) as direct_employee_logins_is_adopted,
        max(case when feature_name = 'deel_hr_direct_employee_offboarding' then is_observed end) as direct_employee_offboarding_is_adopted,
        max(case when feature_name = 'deel_hr_direct_employee_onboarding' then is_observed end) as direct_employee_onboarding_is_adopted,
        max(case when feature_name = 'deel_hr_features_discovery' then is_observed end) as features_discovery_is_adopted,
        max(case when feature_name = 'deel_hr_mass_editing' then is_observed end) as mass_editing_is_adopted,
        max(case when feature_name = 'deel_hr_org_chart_adoption' then is_observed end) as org_chart_adoption_is_adopted,
        max(case when feature_name = 'deel_hr_org_chart_relationships' then is_observed end) as org_chart_relationships_is_adopted,
        max(case when feature_name = 'deel_hr_org_chart_usage' then is_observed end) as org_chart_usage_is_adopted,
        max(case when feature_name = 'deel_hr_org_structure_adoption' then is_observed end) as org_structure_adoption_is_adopted,
        max(case when feature_name = 'deel_hr_org_structure_usage' then is_observed end) as org_structure_usage_is_adopted,
        max(case when feature_name = 'deel_hr_setup' then is_observed end) as setup_is_adopted,
        max(case when feature_name = 'deel_hr_time_off' then is_observed end) as time_off_is_adopted,
        max(case when feature_name = 'deel_hr_time_off_usage' then is_observed end) as time_off_usage_is_adopted,
        max(case when feature_name = 'deel_hr_time_tracking' then is_observed end) as time_tracking_is_adopted,
        max(case when feature_name = 'deel_hr_workflows_adoption' then is_observed end) as workflows_adoption_is_adopted,
        max(case when feature_name = 'deel_hr_workflows_engagement' then is_observed end) as workflows_engagement_is_adopted,

        -- Summing the number of Habit features used in the last 30 days
        coalesce(
            iff(coalesce(custom_fields_is_adopted, false), 1, 0)
            + iff(coalesce(custom_reports_is_adopted, false), 1, 0)
            + iff(coalesce(dashboards_is_adopted, false), 1, 0)
            + iff(coalesce(direct_employee_logins_is_adopted, false), 1, 0)
            + iff(coalesce(direct_employee_onboarding_is_adopted, false), 1, 0)
            + iff(coalesce(org_chart_adoption_is_adopted, false), 1, 0)
            + iff(coalesce(org_chart_usage_is_adopted, false), 1, 0)
            + iff(coalesce(org_structure_usage_is_adopted, false), 1, 0)
            + iff(coalesce(time_off_usage_is_adopted, false), 1, 0)
            + iff(coalesce(time_tracking_is_adopted, false), 1, 0)
            + iff(coalesce(workflows_engagement_is_adopted, false), 1, 0),
            0
        ) as sum_habit_features_adopted_30d

    from {{ ref('int_pdh_daily') }}
    where
        feature_category = 'hr'
        and metric_category = 'adoption'
        {% if is_incremental() %}
            and reporting_date >= (select max(this.reporting_date) from {{ this }} as this)
        {% endif %}
    group by reporting_date, organization_id

),

aggregated_results as (
    select
        cross_join.date as reporting_date,
        cross_join.organization_id::varchar as organization_id,
        first_time_offs.earliest_time_off_approved_date,

        -- product_data_hub
        pdh.custom_fields_is_adopted,
        pdh.custom_reports_is_adopted,
        pdh.dashboards_is_adopted,
        pdh.direct_employee_logins_is_adopted,
        pdh.direct_employee_offboarding_is_adopted,
        pdh.direct_employee_onboarding_is_adopted,
        pdh.features_discovery_is_adopted,
        pdh.mass_editing_is_adopted,
        pdh.org_chart_adoption_is_adopted,
        pdh.org_chart_relationships_is_adopted,
        pdh.org_chart_usage_is_adopted,
        pdh.org_structure_usage_is_adopted,
        pdh.org_structure_adoption_is_adopted,
        pdh.setup_is_adopted,
        pdh.time_off_is_adopted,
        pdh.time_off_usage_is_adopted,
        pdh.time_tracking_is_adopted,
        pdh.workflows_adoption_is_adopted,
        pdh.workflows_engagement_is_adopted,
        pdh.sum_habit_features_adopted_30d,
        --setup moment columns
        setup.is_deel_hr_active_on_date,
        setup.has_workforce_data,
        setup.cognism_workforce_size,
        setup.user_workforce_size,
        setup.csm_edited_workforce_size,
        setup.total_workforce,
        setup.active_count,

        -- moments (setup, aha, habit), once they are reached they are true going forward
        conditional_true_event(pdh.setup_is_adopted = true) over (
            partition by cross_join.organization_id
            order by cross_join.date
        ) > 0 as has_setup_moment_on_date
    from cross_join
        left join product_data_hub as pdh
            on
                cross_join.organization_id = pdh.organization_id
                and cross_join.date = pdh.reporting_date
        left join {{ ref('int_deel_hr_activation_setup') }} as setup
            on
                cross_join.organization_id = setup.organization_id
                and cross_join.date = setup.reporting_date
        left join first_time_offs -- first time off event date
            on
                cross_join.organization_id = first_time_offs.organization_id
                and cross_join.date = first_time_offs.earliest_time_off_approved_date

),

aha_habit_moments as (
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
                    conditional_true_event(
                        sum_habit_features_adopted_30d >= 4) over (
                        partition by organization_id
                        order by reporting_date
                    ) > 0
            else false
        end as has_habit_moment_on_date
    from aggregated_results
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
        *

    from aha_habit_moments
)

select * from final
