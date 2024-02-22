-- int_organization_deelhr_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

workflows as ( -- calculating the number of workflows triggered per organization on each date
    select
        hris_workflows.organization_id as organization_id,
        hris_workflows.last_triggered_at::date as last_triggered_date,
        -- count for each date and organization
        count(hris_workflows.hris_workflow_id) as count_workflows
    from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows
    group by hris_workflows.organization_id, hris_workflows.last_triggered_at::date
),

custom_fields as ( -- calculating the number of custom fields created for each organization by date
    select
        hris_profiles.organization_id as organization_id,
        hris_custom_fields.created_at::date as created_date,
        -- sum for each date
        count(hris_custom_fields.custom_field_id) as count_custom_fields
    from {{ ref('stg_deel_public__hris_profile_custom_fields') }} as hris_custom_fields
        inner join {{ ref('stg_deel_public__hris_profiles') }} as hris_profiles
            on hris_custom_fields.hris_profile_id = hris_profiles.hris_profile_id
    group by hris_profiles.organization_id, hris_custom_fields.created_at::date
),

time_offs as ( -- calculating the number of time off events for each organization by date
    select
        time_off_policies.organization_id as organization_id,
        time_off_events.created_at::date as created_date,
        count(time_off_events.time_off_event_id) as count_time_offs
    from {{ ref('stg_deel_time_off__events') }} as time_off_events
        inner join {{ ref('stg_deel_time_off__policies') }} as time_off_policies
            on time_off_events.policy_id = time_off_policies.policy_id
    group by time_off_policies.organization_id, time_off_events.created_at::date
),

mass_edit as ( -- calculating the number of mass edit requests for each organization by date
    select
        organization_id as organization_id,
        created_at::date as created_date,
        count(mass_edit_request_id) as count_mass_edits
    from {{ ref('stg_deel_hr__mass_edit_requests') }}
    group by organization_id, created_at::date
),

custom_data_reports_unioned as ( -- combining FE metrics (views and downloads) with BE metrics (created and updated) for custom data reports
    select
        profile.last_organization_id as organization_id,
        custom_data.created_at::date as created_date,
        custom_data.custom_data_reports_id::varchar as data_id
    from {{ ref('stg_deel_public__custom_data_reports') }} as custom_data
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on custom_data.profile_id = profile.profile_id

    union all

    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as created_date,
        events.event_uuid as data_id
    from {{ ref('stg_amplitude__events') }} as events
        inner join {{ ref('int_profile') }} as profiles
            -- workaround for the fact that the user_id in amplitude is a mix of int id and uuid while user_id in profiles is an int id
            on events.user_id = profiles.user_id::varchar
    where
        events.user_id is not null
        and events.page_path like '%/analytics/reports%'
        and events.event_action in ('View as a Report', 'Download report')
        and profiles.last_organization_id is not null
),

custom_data_reports as ( -- calculating the number of custom data reports created/updated/downloaded/viewed per organization by date
    select
        organization_id,
        created_date,
        count(data_id) as count_custom_data
    from custom_data_reports_unioned
    group by organization_id, created_date
),

hris_direct_employees as ( -- calculating the number of hris direct employees active per organization by date
    select
        contracts_activity.organization_id as organization_id,
        contracts_activity.date as date,
        count(contracts_activity.contract_id) as count_direct_employees
    from {{ ref('int_all_contracts_activity') }} as contracts_activity
    where contracts_activity.contract_type_group = 'hris'
    group by contracts_activity.organization_id, contracts_activity.date
),

dashboards_views as ( -- using FE metrics to calculate the number of dashboard views per organization by date
    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as event_date,
        count(events.event_uuid) as count_dashboards
    from {{ ref('stg_amplitude__events') }} as events
        inner join {{ ref('int_profile') }} as profiles
            on events.user_id = profiles.user_id::varchar
    where
        events.user_id is not null
        and events.page_path like '%/analytics/dashboard%'
        and events.event_type = 'Page View'
        and profiles.last_organization_id is not null
    group by profiles.last_organization_id, events.event_at::date
),

first_time_offs as ( -- calculating the first time off event for each organization
    select
        time_off_policies.organization_id as organization_id,
        min(time_off_events.created_at::date) as created_date
    from {{ ref('stg_deel_time_off__events') }} as time_off_events
        inner join {{ ref('stg_deel_time_off__policies') }} as time_off_policies
            on time_off_events.policy_id = time_off_policies.policy_id
    group by time_off_policies.organization_id
),

onboarding_direct_employees as ( -- calculating the number of direct employees onboarded per organization by date
    select
        mapping.organization_id as organization_id,
        onboarding.onboarding_completed::date as onboarding_completed_date,
        count(onboarding.profile_id) as count_onboarding
    from {{ ref('int_signup_and_onboarding_pivoted') }} as onboarding
        inner join {{ ref('base_profile_organization_mapping') }} as mapping
            on onboarding.profile_id = mapping.profile_id
    where
        onboarding.onboarding_completed is not null
        and onboarding.profile_type = 'hris_direct_employee'
    group by mapping.organization_id, onboarding.onboarding_completed::date
),

org_chart as ( -- calculating the number of org chart relationships created per organization by date
    select
        organization_id as organization_id,
        created_at::date as created_date,
        count(hris_relationship_id) as count_relationships
    from {{ ref('int_deel_hr__hris_relationships') }}
    group by organization_id, created_at::date
),

logins as ( -- calculating the number of logins per organization by date
    select
        mapping.organization_id as organization_id,
        events.created_at::date as created_date,
        count(events.profile_event_id) as count_logins
    from {{ ref('stg_deel_public__profile_events') }} as events
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on events.profile_id = profile.profile_id
        inner join {{ ref('base_profile_organization_mapping') }} as mapping
            on profile.profile_id = mapping.profile_id
    where
        events.type = 'login'
        and profile.profile_type = 'hris_direct_employee'
    group by mapping.organization_id, events.created_at::date
),

deel_hr_activation as (
    select
        organization_id,
        setup_date,
        habit_date
    from {{ ref('deel_hr_activation') }}
),

hr_records as ( -- import hr records - used to calculate employee counts
    select *
    from {{ ref('stg_deel_hr__usage') }}
),

hr_org_ranges as ( -- import hr records - get start and end date per org - used in date spine
    select
        organization_id,
        min(snapshot_date)::date as start_date,
        max(snapshot_date)::date as end_date
    from hr_records
    group by organization_id
),

cross_join as ( -- cross join date_spine with hr_org_ranges to create a date range for each organization between start_date and end_date
    select
        date_base.date as date,
        hr_org_ranges.organization_id as organization_id,
        hr_org_ranges.start_date as start_date,
        hr_org_ranges.end_date as end_date
    from date_base
        cross join hr_org_ranges
    where
        date_base.date
        between hr_org_ranges.start_date
        and hr_org_ranges.end_date
),

joined as (
    select
        {{ dbt_utils.generate_surrogate_key(['cross_join.organization_id', 'cross_join.date']) }} as unique_key,
        cross_join.date,
        cross_join.organization_id::text as organization_id,
        prod_activations.is_deel_hr_enabled,
        prod_activations.deel_hr_last_enabled_at,
        'hris' as business_unit,
        coalesce(not prod_activations.is_deel_hr_enabled is not null, false) as is_deel_hr_churned,
        hr_records.onboarding_count as employee_onboarding_count,
        hr_records.active_count as employee_active_count,
        hr_records.offboarding_count as employee_offboarding_count,
        coalesce(hris_direct_employees.count_direct_employees, 0) as count_direct_employees,
        coalesce(custom_fields.count_custom_fields, 0) as custom_fields_used_on_date_times,
        coalesce(custom_fields.count_custom_fields is not null, false) as is_custom_fields_used_on_date,
        coalesce(workflows.count_workflows, 0) as workflow_used_on_date_times,
        coalesce(workflows.count_workflows is not null, false) as is_workflow_used_on_date,
        coalesce(time_offs.count_time_offs, 0) as time_offs_used_on_date_times,
        coalesce(time_offs.count_time_offs is not null, false) as is_time_offs_used_on_date,
        coalesce(mass_edit.count_mass_edits, 0) as mass_edits_used_on_date_times,
        coalesce(mass_edit.count_mass_edits is not null, false) as is_mass_edits_used_on_date,
        coalesce(custom_data_reports.count_custom_data, 0) as custom_data_reports_used_on_date_times,
        coalesce(custom_data_reports.count_custom_data is not null, false) as is_custom_data_reports_used_on_date,
        coalesce(dashboards_views.count_dashboards, 0) as dashboards_used_on_date_times,
        coalesce(dashboards_views.count_dashboards is not null, false) as is_dashboards_used_on_date,
        coalesce(first_time_offs.organization_id is not null, false) as is_org_deel_hr_activated,
        coalesce(onboarding_direct_employees.count_onboarding, 0) as direct_employees_onboarded_times,
        coalesce(onboarding_direct_employees.count_onboarding is not null, false) as are_direct_employees_onboarded_on_date,
        coalesce(org_chart.count_relationships, 0) as org_chart_used_on_date_times,
        coalesce(org_chart.count_relationships is not null, false) as is_org_chart_used_on_date,
        coalesce(logins.count_logins, 0) as direct_employees_logged_in_on_date_count,
        coalesce(logins.count_logins is not null, false) as are_direct_employees_logged_in_on_date,
        -- calculating the earliest date on which the HR habit and setup became active for each organization
        min(case when coalesce(deel_hr_activation_habit.habit_date is not null, false) then cross_join.date end) over (
            partition by cross_join.organization_id
            order by cross_join.date
        ) as habit_activation_date,
        min(case when coalesce(deel_hr_activation_setup.setup_date is not null, false) then cross_join.date end) over (
            partition by cross_join.organization_id
            order by cross_join.date
        ) as setup_activation_date,
        -- calculate if any of the features are active on the date
        iff(
            is_custom_fields_used_on_date
            or is_workflow_used_on_date
            or is_custom_data_reports_used_on_date
            or is_dashboards_used_on_date
            or are_direct_employees_logged_in_on_date
            or are_direct_employees_onboarded_on_date
            or is_time_offs_used_on_date
            or is_org_deel_hr_activated
            or is_org_chart_used_on_date
            or is_mass_edits_used_on_date,
            true, false
        ) as is_deel_hr_feature_active_on_date
    from cross_join
        left join hr_records
            on
                cross_join.organization_id = hr_records.organization_id
                and cross_join.date = hr_records.snapshot_date
        left join {{ ref('int_product_activations') }} as prod_activations
            on cross_join.organization_id = prod_activations.organization_id
        left join custom_fields
            on
                cross_join.organization_id = custom_fields.organization_id
                and cross_join.date = custom_fields.created_date
        left join workflows
            on
                cross_join.organization_id = workflows.organization_id
                and cross_join.date = workflows.last_triggered_date
        left join time_offs
            on
                cross_join.organization_id = time_offs.organization_id
                and cross_join.date = time_offs.created_date
        left join mass_edit
            on
                cross_join.organization_id = mass_edit.organization_id
                and cross_join.date = mass_edit.created_date
        left join custom_data_reports
            on
                cross_join.organization_id = custom_data_reports.organization_id
                and cross_join.date = custom_data_reports.created_date
        left join hris_direct_employees
            on
                cross_join.organization_id = hris_direct_employees.organization_id
                and cross_join.date = hris_direct_employees.date
        left join dashboards_views
            on
                cross_join.organization_id = dashboards_views.organization_id
                and cross_join.date = dashboards_views.event_date
        left join onboarding_direct_employees
            on
                cross_join.organization_id = onboarding_direct_employees.organization_id
                and cross_join.date = onboarding_direct_employees.onboarding_completed_date
        left join org_chart
            on
                cross_join.organization_id = org_chart.organization_id
                and cross_join.date = org_chart.created_date
        left join first_time_offs
            on
                cross_join.organization_id = first_time_offs.organization_id
                and cross_join.date = first_time_offs.created_date
        left join logins
            on
                cross_join.organization_id = logins.organization_id
                and cross_join.date = logins.created_date
        left join deel_hr_activation as deel_hr_activation_habit
            on
                cross_join.organization_id = deel_hr_activation_habit.organization_id
                and cross_join.date = deel_hr_activation_habit.habit_date
        left join deel_hr_activation as deel_hr_activation_setup
            on
                cross_join.organization_id = deel_hr_activation_setup.organization_id
                and cross_join.date = deel_hr_activation_setup.setup_date
),

final as (
    select
        *,
        coalesce(date >= habit_activation_date, false) as is_hr_habit_active_on_date,
        coalesce(date >= setup_activation_date, false) as is_hr_setup_active_on_date
    from joined
)

select *
from final
