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
    where date between '2023-01-01' and current_date()
),

amplitude_events as (
    select
        coalesce(try_to_number(contractor_profile_uuid::varchar), try_to_number(client_profile_uuid::varchar), profile_id) as profile_id,
        event_uuid,
        event_type,
        event_at,
        page_path,
        event_action,
        is_deel_internal,
        page_url
    from {{ ref('int_amplitude_events') }}
    where
        coalesce(try_to_number(contractor_profile_uuid::varchar), try_to_number(client_profile_uuid::varchar), profile_id) is not null
        and is_deel_internal = false
),

workflows_created as ( -- calculating the number of workflows created per organization by date
    select
        hris_workflows.organization_id as organization_id,
        hris_workflows.created_at::date as event_date,
        hris_workflows.hris_workflow_id as workflow_id
    from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows

    union all

    select
        hris_workflows.organization_id as organization_id,
        workflow_histories.execution_date::date as event_date,
        workflow_histories.hris_workflow_execution_id as workflow_id
    from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows
        inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as workflow_histories
            on
                hris_workflows.hris_workflow_id = workflow_histories.hris_workflow_id
                and upper(workflow_histories.status) = 'success'
),

workflows_created_agg as ( -- calculating the number of workflows triggered per organization by date
    select
        organization_id,
        event_date,
        count(workflow_id) as count_workflows_used
    from workflows_created
    group by organization_id, event_date
),

custom_fields_filter as (
    select *
    from {{ ref('deel_hr_custom_field_usage') }}
    where
        not (created_at::date = '2023-10-17' and field_name in ('Seniority levels', 'Job Titles'))
        and not (created_at::date = '2023-08-21' and field_name in ('Department'))
        and not (created_at::date = '2023-09-18' and field_name in ('Job Titles'))
),

custom_fields as ( -- calculating the number of custom fields created for each organization by date
    select
        organization_id,
        created_at::date as event_date,
        custom_field_id
    from custom_fields_filter

    union all

    select
        organization_id,
        updated_at::date as event_date,
        custom_field_id
    from custom_fields_filter
    where created_at != updated_at

),

custom_fields_agg as (
    select
        organization_id,
        event_date,
        count(custom_field_id) as count_fields
    from custom_fields
    group by organization_id, event_date
),

time_offs as ( -- combining the created and updated time off events for each organization

    -- requested
    select
        profiles.organization_id,
        time_offs.requested_at as event_date,
        time_offs.time_off_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.id

    union all

    -- approved & rejected
    select
        profiles.organization_id as organization_id,
        time_offs.updated_at::date as event_date,
        time_offs.time_off_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.id
    where lower(time_offs.status) in ('approved', 'rejected')
),

time_offs_agg as ( -- aggregating the number of time off events for each organization by date
    select
        organization_id,
        event_date,
        count(time_off_id) as count_time_offs
    from time_offs
    group by organization_id, event_date
),

mass_edit as ( -- calculating the number of mass edit requests for each organization by date
    select
        organization_id as organization_id,
        created_at::date as created_date,
        sum(number_of_workers) as count_number_of_workers_mass_edited,
        count(mass_edit_request_id) as count_mass_edits
    from {{ ref('stg_deel_hr__mass_edit_requests') }}
    group by organization_id, created_at::date
),

custom_data_reports as ( -- combining FE metrics (views and downloads) with BE metrics (created and updated) for custom data reports
    select
        profile.last_organization_id as organization_id,
        custom_data.created_at::date as event_date,
        custom_data.custom_data_reports_id::varchar as data_id
    from {{ ref('stg_deel_public__custom_data_reports') }} as custom_data
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on custom_data.profile_id = profile.profile_id
    where custom_data.created_at is not null

    union all

    select
        profile.last_organization_id as organization_id,
        custom_data.updated_at::date as event_date,
        custom_data.custom_data_reports_id::varchar as data_id
    from {{ ref('stg_deel_public__custom_data_reports') }} as custom_data
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on custom_data.profile_id = profile.profile_id
    where custom_data.updated_at is not null

    union all

    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as event_date,
        events.event_uuid as data_id
    from amplitude_events as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
    where
        lower(events.event_action) in ('view as a report', 'download report')
        and profiles.last_organization_id is not null

    union all

    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as event_date,
        events.event_uuid as data_id
    from amplitude_events as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
    where
        contains(lower(events.page_url), 'analytics/reports')
        and profiles.last_organization_id is not null
),

custom_data_reports_agg as ( -- calculating the number of custom data reports created/updated/downloaded/viewed per organization by date
    select
        organization_id,
        event_date,
        count(data_id) as count_custom_data_reports
    from custom_data_reports
    group by organization_id, event_date
),

hris_direct_employees as ( -- calculating the number of hris direct employees active per organization by date (total)
    select
        contracts_activity.organization_id as organization_id,
        contracts_activity.date as date,
        count(contracts_activity.contract_id) as count_direct_employees
    from {{ ref('int_all_contracts_activity') }} as contracts_activity
    where contracts_activity.contract_type_group = 'hris'
    group by contracts_activity.organization_id, contracts_activity.date
),

hris_direct_employees_offboarding as ( -- calculating the number of hris direct employees active per organization by date (offboarding)
    select
        c.organization_id as organization_id,
        ad.deactivated_at::date as deactivated_date,
        count(ad.contract_id) as count_direct_employees
    from {{ ref('int_all_contracts_activation_dates') }} as ad
        left join {{ ref('int_contracts') }} as c
            on ad.contract_oid = c.contract_oid
    where
        ad.contract_type_group = 'hris'
        and ad.deactivated_at is not null
    group by c.organization_id, ad.deactivated_at::date
),

hris_direct_employees_onboarding as ( -- calculating the number of hris direct employees active per organization by date (onboarding)
    select
        c.organization_id as organization_id,
        ad.activated_at::date as activated_date,
        count(ad.contract_id) as count_direct_employees
    from {{ ref('int_all_contracts_activation_dates') }} as ad
        left join {{ ref('int_contracts') }} as c
            on ad.contract_oid = c.contract_oid
    where
        ad.contract_type_group = 'hris'
        and (ad.activated_at is not null and ad.deactivated_at is null)
    group by c.organization_id, ad.activated_at::date
),

dashboards_views as ( -- using FE metrics to calculate the number of dashboard views per organization by date
    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as event_date,
        count(events.event_uuid) as count_dashboards
    from amplitude_events as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
    where
        ((
            contains(lower(events.page_url), 'analytics')
            and not contains(lower(events.page_url), 'reports')
        )
        or contains(lower(events.page_url), 'dashboards'))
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

org_chart as ( -- calculating the number of org chart relationships created per organization by date
    select
        organization_id as organization_id,
        created_at::date as event_date,
        hris_relationship_id::varchar as event_id
    from {{ ref('int_deel_hr__hris_relationships') }}

    union all

    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as event_date,
        events.event_uuid as event_id
    from amplitude_events as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
    where
        contains(events.page_url, 'organization-chart')
),

org_chart_agg as (
    select
        organization_id,
        event_date,
        count(*) as count_relationships
    from org_chart
    group by organization_id, event_date
),

tfour_release as ( -- import tfour release data
    select
        organization_id,
        is_tfour_release as is_deel_hr_auto_enabled
    from {{ ref('base_organization') }}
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

deel_hr_usage as ( -- import hr records
    select
        organization_id,
        snapshot_date
    from {{ ref('stg_deel_hr__usage') }}
),

deel_hr_activation as ( -- import deel_hr activation data
    select
        organization_id,
        setup_date,
        habit_date,
        aha_date
    from {{ ref('deel_hr_activation') }}
),

organization_events as ( -- import organization events to get the last activation date of deel_hr
    select
        organization_id,
        created_at::date as created_date,
        payload:activated::string as is_deel_hr_activated
    from {{ ref('stg_deel_public__organization_events') }}
    where
        lower(event_type) = 'product_activation'
        and lower(payload:product::string) = 'deel_hr'
    -- addressing situations where the same organization has multiple payload events related to activation in one day, we only want the last one
    qualify row_number() over (partition by organization_id, created_at::date order by created_at::date desc) = 1

),

organizations as ( -- import organization ids
    select organization_id
    from
        {{ ref('base_organization') }}
),

cross_join as ( -- cross join date_spine with organization ids
    select
        date_base.date as date,
        organizations.organization_id as organization_id
    from date_base
        cross join organizations
),

joined as (
    select
        {{ dbt_utils.generate_surrogate_key(['cross_join.organization_id', 'cross_join.date']) }} as unique_key,
        cross_join.date,
        cross_join.organization_id::varchar as organization_id,
        'hris' as business_unit,

        -- auto enabled
        tfour_release.is_deel_hr_auto_enabled as is_deel_hr_auto_enabled,

        -- hris direct employees
        coalesce(hris_direct_employees.count_direct_employees, 0) as count_direct_employees,

        -- hris direct employees offboarding
        coalesce(hris_direct_employees_offboarding.count_direct_employees, 0) as count_direct_employees_offboarded,
        (hris_direct_employees_offboarding.count_direct_employees > 0) as are_direct_employees_offboarded_on_date,

        -- hris direct employees onboarding
        coalesce(hris_direct_employees_onboarding.count_direct_employees, 0) as count_direct_employees_onboarded,
        (hris_direct_employees_onboarding.count_direct_employees > 0) as are_direct_employees_onboarded_on_date,

        -- custom fields
        coalesce(custom_fields_agg.count_fields, 0) as count_custom_fields,
        (custom_fields_agg.count_fields > 0) as is_custom_fields_used_on_date,

        -- workflows created
        coalesce(workflows_created_agg.count_workflows_used, 0) as count_workflows_used,
        (workflows_created_agg.count_workflows_used > 0) as is_workflow_used_on_date,

        -- time offs
        coalesce(time_offs_agg.count_time_offs, 0) as count_time_offs,
        (time_offs_agg.count_time_offs > 0) as is_time_offs_used_on_date,

        -- mass edits
        coalesce(mass_edit.count_mass_edits, 0) as count_mass_edits,
        coalesce(mass_edit.count_number_of_workers_mass_edited, 0) as count_number_of_workers_mass_edited,
        (mass_edit.count_mass_edits > 0) as is_mass_edits_used_on_date,

        -- custom data reports
        coalesce(custom_data_reports_agg.count_custom_data_reports, 0) as count_custom_data_reports,
        (custom_data_reports_agg.count_custom_data_reports > 0) as is_custom_data_reports_used_on_date,

        -- dashboards
        coalesce(dashboards_views.count_dashboards, 0) as count_dashboards,
        (dashboards_views.count_dashboards > 0) as is_dashboards_used_on_date,

        -- logins
        coalesce(logins.count_logins, 0) as count_direct_employees_logged_in,
        (logins.count_logins > 0) as are_direct_employees_logged_in_on_date,

        -- org chart
        coalesce(org_chart_agg.count_relationships, 0) as count_org_chart,
        (org_chart_agg.count_relationships > 0) as is_org_chart_used_on_date,

        -- deel_hr activation
        iff(deel_hr_usage.snapshot_date is not null, true, false) as is_deel_hr_active_on_date,

        -- returning non-null values of the payload:activated field for each organization
        -- then propagating the value to the next non-null value (continuous lag)
        -- coalescing so that the first lag value isn't null
        coalesce(lag(organization_events.is_deel_hr_activated) ignore nulls
            over (partition by cross_join.organization_id order by cross_join.date),
        organization_events.is_deel_hr_activated) as is_deel_hr_enabled,

        -- calculating the earliest date on which the HR habit, aha and setup became active for each organization
        min(case when coalesce(deel_hr_activation_habit.habit_date is not null, false) then cross_join.date end) over (
            partition by cross_join.organization_id
            order by cross_join.date
        ) as habit_activation_date,
        min(case when coalesce(deel_hr_activation_aha.aha_date is not null, false) then cross_join.date end) over (
            partition by cross_join.organization_id
            order by cross_join.date
        ) as aha_activation_date,
        min(case when coalesce(deel_hr_activation_setup.setup_date is not null, false) then cross_join.date end) over (
            partition by cross_join.organization_id
            order by cross_join.date
        ) as setup_activation_date,

        -- checking if at least one of the features are active on the date to get a pulse of the HR feature usage
        iff(
            is_custom_fields_used_on_date
            or are_direct_employees_onboarded_on_date
            or are_direct_employees_offboarded_on_date
            or is_workflow_used_on_date
            or is_custom_data_reports_used_on_date
            or is_dashboards_used_on_date
            or are_direct_employees_logged_in_on_date
            or is_time_offs_used_on_date
            or is_org_chart_used_on_date
            or is_mass_edits_used_on_date,
            true, false
        ) as is_deel_hr_feature_active_on_date
    from cross_join
        left join custom_fields_agg
            on
                cross_join.organization_id = custom_fields_agg.organization_id
                and cross_join.date = custom_fields_agg.event_date
        left join workflows_created_agg
            on
                cross_join.organization_id = workflows_created_agg.organization_id
                and cross_join.date = workflows_created_agg.event_date
        left join time_offs_agg
            on
                cross_join.organization_id = time_offs_agg.organization_id
                and cross_join.date = time_offs_agg.event_date
        left join mass_edit
            on
                cross_join.organization_id = mass_edit.organization_id
                and cross_join.date = mass_edit.created_date
        left join custom_data_reports_agg
            on
                cross_join.organization_id = custom_data_reports_agg.organization_id
                and cross_join.date = custom_data_reports_agg.event_date
        left join hris_direct_employees
            on
                cross_join.organization_id = hris_direct_employees.organization_id
                and cross_join.date = hris_direct_employees.date
        left join dashboards_views
            on
                cross_join.organization_id = dashboards_views.organization_id
                and cross_join.date = dashboards_views.event_date
        left join org_chart_agg
            on
                cross_join.organization_id = org_chart_agg.organization_id
                and cross_join.date = org_chart_agg.event_date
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
        left join deel_hr_activation as deel_hr_activation_aha
            on
                cross_join.organization_id = deel_hr_activation_aha.organization_id
                and cross_join.date = deel_hr_activation_aha.aha_date
        left join organization_events
            on
                cross_join.organization_id = organization_events.organization_id
                and cross_join.date = organization_events.created_date
        left join tfour_release
            on
                cross_join.organization_id = tfour_release.organization_id
        left join hris_direct_employees_offboarding
            on
                cross_join.organization_id = hris_direct_employees_offboarding.organization_id
                and cross_join.date = hris_direct_employees_offboarding.deactivated_date
        left join hris_direct_employees_onboarding
            on
                cross_join.organization_id = hris_direct_employees_onboarding.organization_id
                and cross_join.date = hris_direct_employees_onboarding.activated_date
        left join deel_hr_usage
            on
                cross_join.organization_id = deel_hr_usage.organization_id
                and cross_join.date = deel_hr_usage.snapshot_date
),

final as (
    select
        *,
        -- returning true if the date is greater than or equal to the activation date
        -- since these features are always active from the activation date
        coalesce(date >= habit_activation_date, false) as is_hr_habit_active_on_date,
        coalesce(date >= setup_activation_date, false) as is_hr_setup_active_on_date,
        coalesce(date >= aha_activation_date, false) as is_hr_aha_active_on_date
    from joined
)

select *
from final
