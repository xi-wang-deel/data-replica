-- int_deel_hr_features.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with daily_organization_spine as (
    select
        reporting_date::date as reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where organization_id != 'no_organization_attributed'
),

-- =============================
-- temp_deel_hr_time_off_usage
-- =============================
time_off_usage_events as (
    select
        profiles.organization_id,
        time_offs.requested_at::date as event_date,
        'timeoff_requested_' || time_offs.time_off_id::text as event_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id

    union all

    select
        profiles.organization_id,
        time_offs.updated_at::date as event_date,
        'timeoff_statuschange_' || time_offs.time_off_id::text as event_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id
    where lower(time_offs.status) in ('approved', 'rejected')

    union all

    select
        p.organization_id,
        p.created_at::date as event_date,
        'policy_created_' || p.policy_id::text as event_id
    from {{ ref('stg_deel_time_off__policies') }} as p
    where p.policy_origin_type in ('CLIENT', 'ONBOARDING')

    union all

    select
        p.organization_id,
        p.updated_at::date as event_date,
        'policy_updated_' || p.policy_id::text as event_id
    from {{ ref('stg_deel_time_off__policies') }} as p
    where p.policy_origin_type in ('CLIENT', 'ONBOARDING')
),

time_off_usage_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_time_off_usage' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        inner join time_off_usage_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = date_trunc('day', events.event_date)
    group by all
),

-- =============================
-- temp_deel_hr_mass_editing
-- =============================
mass_editing_events as (
    select
        mer.organization_id,
        mer.created_at as event_date,
        mer.mass_edit_request_id as event_id
    from {{ ref('stg_deel_hr__mass_edit_requests') }} as mer
),

mass_editing_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_mass_editing' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join mass_editing_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = date_trunc('day', events.event_date)
    group by spine.reporting_date, spine.organization_id
),

-- =============================
-- temp_deel_hr_direct_employee_onboarding
-- =============================
direct_employee_onboarding_events as (
    select
        c.organization_id,
        c.activated_at as event_date,
        c.contract_id as event_id
    from {{ ref('int_contracts') }} as c
    where c.contract_type_main = 'hris'
),

direct_employee_onboarding_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_direct_employee_onboarding' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join direct_employee_onboarding_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = date_trunc('day', events.event_date)
    group by spine.reporting_date, spine.organization_id
),

-- =============================
-- temp_deel_hr_dashboards
-- =============================
dashboards_usage_events as (
    select
        coalesce(org.organization_id, events.organization_id)::number as organization_id,
        events.event_uuid as event_id,
        events.event_at::date as event_date
    from {{ ref('int_amplitude_events') }} as events
        left join {{ ref('stg_deel_public__organizations') }} as org
            on events.organization_uuid = org.organization_uuid
    where (
        (contains(lower(events.page_url), 'analytics') and not contains(lower(events.page_url), 'reports'))
        or contains(lower(events.page_url), 'dashboards')
    )
    and events.page_domain = 'app.deel.com'
    and events.is_deel_internal = false
    and events.combined_profile_id is not null
),

dashboards_usage_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_dashboards' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join dashboards_usage_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = events.event_date
    group by all
),

-- =============================
-- temp_deel_hr_custom_reports
-- =============================
custom_reports_events as (
-- created reports (backend creation event)
    select
        profile.last_organization_id as organization_id,
        custom_data.created_at::date as event_date,
        concat('created_report_', custom_data.custom_data_reports_id) as data_id
    from {{ ref('stg_deel_public__custom_data_reports') }} as custom_data
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on custom_data.profile_id = profile.profile_id

    union all

    -- frontend events: views, downloads, and page views
    select
        coalesce(org.organization_id, events.organization_id) as organization_id,
        events.event_at::date as event_date,
        concat('event_', events.event_uuid) as data_id
    from {{ ref('int_amplitude_events') }} as events
        left join {{ ref('stg_deel_public__organizations') }} as org
            on events.organization_uuid = org.organization_uuid
    where
        (
            lower(events.event_action) in ('view as a report', 'download report')
            or contains(lower(events.page_url), 'analytics/reports')
        )
        and events.page_domain = 'app.deel.com'
        and events.is_deel_internal = false
),

custom_reports_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_custom_reports' as feature_name,
        coalesce(count(distinct events.data_id), 0) as output_metric,
        coalesce(count(distinct events.data_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join custom_reports_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = events.event_date
    group by all
),

-- =============================
-- temp_deel_hr_org_chart_relationships
-- =============================
org_chart_relationships_events as (
    --create org structures
    select
        organization_id as organization_id,
        created_at::date as event_date,
        hris_org_structure_id::varchar as event_id
    from {{ ref('stg_deel_public__hris_org_structures') }}
    where org_structure_type = 'DEFAULT' -- get only the ones that the org actually used as activity

    union all

    -- assigned a position - usage of org structures
    select
        hos.organization_id as organization_id,
        hp.created_at::date as event_date,
        hp.hris_position_id::varchar as event_id
    from {{ ref('stg_deel_public__hris_positions') }} as hp
        inner join {{ ref('stg_deel_public__hris_teams') }} as ht
            on hp.hris_team_id = ht.hris_team_id
        inner join {{ ref('stg_deel_public__hris_org_structures') }} as hos
            on ht.hris_org_structure_id = hos.hris_org_structure_id

    union all

    --create a relationships
    select
        organization_id as organization_id,
        created_at::date as event_date,
        hris_relationship_type_id::varchar as event_id
    from {{ ref('stg_deel_public__hris_relationship_types') }}
    where is_default = false -- get only the ones that the org actually used as activity

    union all

    -- usage of relationships
    select
        organization_id as organization_id,
        created_at::date as event_date,
        hris_relationship_id::varchar as event_id
    from {{ ref('int_deel_hr__hris_relationships') }}

    union all

    --usage of org chart - original query
    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as event_date,
        events.event_uuid as event_id
    from {{ ref('int_amplitude_events') }} as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
    where
        contains(events.page_url, 'organization-chart')
        and events.is_deel_internal = false
),

org_chart_relationships_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_org_chart_relationships' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join org_chart_relationships_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = events.event_date
    group by all
),

-- =============================
-- temp_deel_hr_direct_employee_offboarding
-- =============================
direct_employee_offboarding_events as (
    select
        c.organization_id,
        c.deactivated_at as event_date,
        c.contract_id as event_id
    from {{ ref('int_contracts') }} as c
    where c.contract_type_main = 'hris'
),

direct_employee_offboarding_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_direct_employee_offboarding' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join direct_employee_offboarding_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = date_trunc('day', events.event_date)
    group by spine.reporting_date, spine.organization_id
),

-- =============================
-- temp_deel_hr_direct_employee_logins
-- =============================
direct_employee_logins_events as (
    select
        mapping.organization_id,
        events.created_at::date as event_date,
        events.profile_event_id as event_id
    from {{ ref('stg_deel_public__profile_events') }} as events
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on events.profile_id = profile.profile_id
        inner join {{ ref('base_profile_organization_mapping') }} as mapping
            on profile.profile_id = mapping.profile_id
    where
        events.type = 'login'
        and profile.profile_type = 'hris_direct_employee'
),

direct_employee_logins_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_direct_employee_logins' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join direct_employee_logins_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = events.event_date
    group by spine.reporting_date, spine.organization_id
),

-- =============================
-- temp_deel_hr_workflows_engagement
-- =============================
workflows_engagement_events as (
    select
        hris_workflows.organization_id as organization_id,
        hris_workflows.created_at::date as event_date,
        'WORKFLOW_' || hris_workflows.hris_workflow_id as workflow_id
    from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows

    union all

    select
        hris_workflows.organization_id as organization_id,
        workflow_histories.execution_date::date as event_date,
        'WORKFLOW_EXEC_' || workflow_histories.hris_workflow_execution_id as workflow_id
    from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows
        inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as workflow_histories
            on
                hris_workflows.hris_workflow_id = workflow_histories.hris_workflow_id
                and workflow_histories.status = 'SUCCESS'
),

workflows_engagement_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_workflows_engagement' as feature_name,
        coalesce(count(distinct events.workflow_id), 0) as output_metric,
        coalesce(count(distinct events.workflow_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join workflows_engagement_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = events.event_date
    group by spine.reporting_date, spine.organization_id
),

-- =============================
-- temp_deel_hr_custom_fields_usage
-- =============================
custom_fields_usage_events as (
    select
        cf.organization_id,
        cf.created_at::date as event_date,
        concat('created_', cf.custom_field_id) as event_id
    from {{ ref('stg_deel_public__custom_fields') }} as cf

    union all

    select
        cf.organization_id,
        cf.updated_at::date as event_date,
        concat('updated_', cf.custom_field_id) as event_id
    from {{ ref('stg_deel_public__custom_fields') }} as cf
    where cf.created_at != cf.updated_at
),

custom_fields_usage_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'temp_deel_hr_custom_fields_usage' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) >= 1 as is_adopted
    from daily_organization_spine as spine
        left join custom_fields_usage_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = events.event_date
    group by spine.reporting_date, spine.organization_id
),

-- =============================
-- deel_hr_setup
-- =============================
deel_hr_setup_events as (
    select
        organization_id,
        reporting_date as event_date,
        organization_id as event_id
    from {{ ref('int_deel_hr_activation_setup') }}
    where
        has_setup_moment_on_date
        and reporting_date is not null
),

deel_hr_setup_final as (
    select
        spine.reporting_date,
        spine.organization_id,
        'deel_hr_setup' as feature_name,
        coalesce(count(distinct events.event_id), 0) as output_metric,
        coalesce(count(distinct events.event_id), 0) = 1 as is_adopted
    from daily_organization_spine as spine
        left join deel_hr_setup_events as events
            on
                spine.organization_id = events.organization_id
                and spine.reporting_date = events.event_date
    group by spine.reporting_date, spine.organization_id
),

unioned as (
    select * from time_off_usage_final
    union all
    select * from mass_editing_final
    union all
    select * from direct_employee_onboarding_final
    union all
    select * from dashboards_usage_final
    union all
    select * from custom_reports_final
    union all
    select * from org_chart_relationships_final
    union all
    select * from direct_employee_offboarding_final
    union all
    select * from direct_employee_logins_final
    union all
    select * from workflows_engagement_final
    union all
    select * from custom_fields_usage_final
    union all
    select * from deel_hr_setup_final
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name']) }} as unique_key,
        *
    from unioned
)

select *
from final
