-- int_organization_deelhr_daily.sql

{{
  config(
    materialized = 'table',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}


{% set products = [
    'deel_hr',
    'deel_plugins',
] %}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where date between '2023-01-01' and current_date()
),

direct_employees as (
    select
        hris_profile_id,
        is_app_experience_lightweight
    from {{ ref('int_hris_profiles') }}
),

amplitude_events as (
    select
        combined_profile_id as profile_id,
        event_uuid,
        event_type,
        event_at,
        page_path,
        event_action,
        is_deel_internal,
        page_url
    from {{ ref('int_amplitude_events') }}
    where
        combined_profile_id is not null
        and is_deel_internal = false
),

salesforce_workforce_data as ( -- import cognizent workforce data
    select
        try_to_numeric(deel_company_id_c) as organization_id,
        enr_employee_count_c as cognism_workforce_size,
        partition_date::date as start_date,
        coalesce(
            lead(partition_date) over (partition by organization_id order by partition_date) - interval '1 day',
            current_date
        )::date as end_date
    from {{ ref('stg_salesforce_deel__accounts_daily') }}
    where
        enr_employee_count_c > 1 and enr_employee_count_c < 100000
        and deel_company_id_c is not null
),

workforce_size_updates_cte_1 as (
    select
        organization_id,
        size,
        created_at,
        created_at::date as start_date,
        admin_user_id is not null as is_edited_by_csm
    from {{ ref('stg_deel_public__organization_workforce_size_updates') }}
    qualify row_number() over (partition by organization_id, start_date, is_edited_by_csm order by created_at desc) = 1
),

workforce_size_updates_cte_2 as (
    select
        organization_id,
        size,
        is_edited_by_csm,
        start_date,
        coalesce(
            lead(created_at) over (partition by organization_id, is_edited_by_csm order by created_at) - interval '1 day',
            current_date
        )::date as end_date
    from workforce_size_updates_cte_1
),

orgs_without_size_updates as (
    select
        s.organization_id,
        s.size,
        s.created_at::date as start_date,
        current_date as end_date
    from {{ ref('stg_deel_public__organization_workforce_sizes') }} as s
    where s.size is not null and not exists (
        select 1
        from workforce_size_updates_cte_2 as u
        where u.organization_id = s.organization_id
    )
),

admin_workforce_data as (
    select
        organization_id,
        size as user_workforce_size,
        start_date,
        end_date
    from workforce_size_updates_cte_2
    where not is_edited_by_csm
    union all
    select
        organization_id,
        size as user_workforce_size,
        start_date,
        end_date
    from orgs_without_size_updates
    order by organization_id, start_date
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
                and lower(workflow_histories.status) = 'success'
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
    select
        custom_field_id,
        organization_id,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__custom_fields') }}
    where
        -- filtering out the custom fields created for testing purposes
        not (created_at::date = '2023-10-17' and name in ('Seniority levels', 'Job Titles'))
        and not (created_at::date = '2023-08-21' and name in ('Department'))
        and not (created_at::date = '2023-09-18' and name in ('Job Titles'))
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
            on time_offs.requester_profile_id = profiles.time_off_profile_id

    union all

    -- approved & rejected
    select
        profiles.organization_id as organization_id,
        time_offs.updated_at::date as event_date,
        time_offs.time_off_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id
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
        count(contracts_activity.contract_id) as count_direct_employees,
        count(case when hp.is_app_experience_lightweight then contracts_activity.contract_id end)
            as count_lightweight_profiles
    from {{ ref('int_contract_activity_daily') }} as contracts_activity
        left join direct_employees as hp
            on contracts_activity.hris_profile_id = hp.hris_profile_id
    where
        contracts_activity.contract_type_group = 'hris'
        and contracts_activity.is_active_on_date = true
    group by contracts_activity.organization_id, contracts_activity.date
),

hris_direct_employees_offboarding as ( -- calculating the number of hris direct employees active per organization by date (offboarding)
    select
        c.organization_id as organization_id,
        ad.deactivated_at::date as deactivated_date,
        count(ad.contract_id) as count_direct_employees,
        count(case when hp.is_app_experience_lightweight then ad.contract_id end)
            as count_lightweight_profiles
    from {{ ref('int_contract_milestone_dates') }} as ad
        left join {{ ref('int_contracts') }} as c
            on ad.contract_oid = c.contract_oid
        left join direct_employees as hp
            on c.hris_profile_id = hp.hris_profile_id
    where
        ad.contract_type_group = 'hris'
        and ad.deactivated_at is not null
    group by c.organization_id, ad.deactivated_at::date
),

hris_direct_employees_onboarding as ( -- calculating the number of hris direct employees active per organization by date (onboarding)
    select
        c.organization_id as organization_id,
        ad.activated_at::date as activated_date,
        count(ad.contract_id) as count_direct_employees,
        count(case when hp.is_app_experience_lightweight then ad.contract_id end)
            as count_lightweight_profiles
    from {{ ref('int_contract_milestone_dates') }} as ad
        left join {{ ref('int_contracts') }} as c
            on ad.contract_oid = c.contract_oid
        left join direct_employees as hp
            on c.hris_profile_id = hp.hris_profile_id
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
        profiles.organization_id as organization_id,
        min(iff(lower(time_offs.status) in ('approved', 'used'), time_offs.updated_at::date, null)) as earliest_time_off_approved_date
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        inner join {{ ref('stg_deel_time_off__time_off_approvals') }} as approvals
            on time_offs.time_off_id = approvals.time_off_id
        inner join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id
    -- where min(iff(lower(time_offs.status) in ('approved', 'used'), time_offs.updated_at::date, null)) is not null
    group by profiles.organization_id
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

org_structure as ( -- calculating the number of org chart teams created
    select
        org_structs.organization_id,
        team.created_at::date as team_created_date,
        count(team.hris_team_id) as count_teams
    from {{ ref('stg_deel_public__hris_org_structures') }} as org_structs
        inner join {{ ref('stg_deel_public__hris_teams') }} as team
            on org_structs.hris_org_structure_id = team.hris_org_structure_id
    group by org_structs.organization_id, team.created_at::date
),

worker_relationships as ( -- calculating the number of worker relationships created
    select
        type.organization_id,
        relationships.created_at::date as created_date,
        count(distinct relationships.parent_hris_profile_id) as count_all_relationships
    from {{ ref('stg_deel_public__hris_relationships') }} as relationships
        inner join {{ ref('stg_deel_public__hris_relationship_types') }} as type
            on relationships.hris_relationship_type_id = type.hris_relationship_type_id
    group by type.organization_id, relationships.created_at::date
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

policy_engagement as ( -- policies with engagement
    select
        organization_id,
        coalesce(created_at::date, modified_at::date) as engagement_date
    from {{ ref('stg_deel_public__approval_policies') }}
    qualify row_number() over (partition by organization_id order by coalesce(created_at::date, modified_at::date) desc) = 1
),

approval_policies as ( -- organizations with an active approval policy
    select distinct
        policies.organization_id,
        requests.requested_at::date as requested_date
    from {{ ref('stg_deel_public__approval_policies') }} as policies
        left join {{ ref('stg_deel_public__approval_requests') }} as requests
            on policies.approval_policy_id = requests.approval_policy_id
    where requests.approval_request_id is not null
),

approval_policy_substitutes as ( -- policies with substitute approvers
    select approval_policy_id
    from {{ ref('stg_deel_public__approval_policy_approvers') }}
    where is_substitute = true
    group by approval_policy_id
),

substitute_approver_configured as ( -- organizations with a policy that has a substitute approver
    select
        organization_id,
        created_at::date as date
    from {{ ref('stg_deel_public__approval_policies') }}
    where
        approval_policy_id in (select approval_policy_id from approval_policy_substitutes)
        and modified_by != -100
    group by all
),

approval_policy_levels as ( -- policies with multiple approval levels
    select approval_policy_id
    from {{ ref('stg_deel_public__approval_policy_approvers') }}
    group by approval_policy_id
    having count(distinct approval_group) > 1
),

levels_of_approval as ( -- organizations with policies that have multiple approval levels
    select
        organization_id,
        created_at::date as date
    from {{ ref('stg_deel_public__approval_policies') }}
    where approval_policy_id in (select approval_policy_id from approval_policy_levels)
),

sub_feature_adoption as ( -- organizations with substitute approver configured, reminder enabled, notification enabled, and multiple levels of approval
    select distinct
        policies.organization_id,
        coalesce(policies.created_at::date, levels.date, substitutes.date) as date
    from {{ ref('stg_deel_public__approval_policies') }} as policies
        inner join levels_of_approval as levels
            on policies.organization_id = levels.organization_id
        inner join substitute_approver_configured as substitutes
            on policies.organization_id = substitutes.organization_id
    where policies.has_reminder and policies.has_notification
),

deel_hr_usage as ( -- import hr records
    select
        organization_id,
        snapshot_date,
        active_count
    from {{ ref('stg_deel_hr__usage') }}
),


org_rev_daily as ( -- import organization revenue metrics on daily granularity
    select
        organization_id,
        reporting_date,
        sum(saas_revenue_usd) as saas_revenue_usd_daily,
        sum(service_revenue_usd) as service_revenue_usd_daily
    from {{ ref('int_organization_revenue_daily') }}
    where organization_id != 'no_organization_attributed'
    group by organization_id, reporting_date
),

organization_contracts_daily as ( -- import organization contracts metrics on daily granularity
    select
        organization_id,
        reporting_date,
        sum(contracts_active_daily) as contracts_active_daily
    from {{ ref('int_organization_contracts_daily') }}
    where organization_id != 'no_organization_attributed'
    group by organization_id, reporting_date
),

{% for product in products %}
    {{ product }}_product_events as (
        select
            organization_id,
            created_at::date as created_date,
            payload:activated::boolean as is_{{ product }}_activated
        from {{ ref('stg_deel_public__organization_events') }}
        where
            lower(event_type) = 'product_activation'
            and lower(payload:product::string) = '{{ product }}'
        qualify row_number() over (partition by organization_id, created_at::date order by created_at::date desc) = 1
    ),
{% endfor %}

custom_role_assignments as (
    select
        organization_id,
        created_at::date as event_date,
        count(organization_audit_event_id) as count_custom_role_assignments
    from {{ ref('int_custom_role_assignment_details') }}
    group by organization_id, created_at::date
),

hris_demographic_fields as (
    select
        organization_id,
        date,
        count_demographic_fields_enabled_to_date,
        count_demographic_fields_disabled_to_date,
        count_demographic_fields_filled_on_date,
        count_demographic_fields_filled_to_date,
        count_workers_eligible_for_demographic_fields,
        count_gender_fields_filled_to_date,
        count_workers_eligible_for_gender_field,
        count_ethnicity_fields_filled_to_date,
        count_workers_eligible_for_ethnicity_field
    from {{ ref('int_deel_hr__hris_organization_demographics_daily') }}
),

organizations as ( -- import organization ids
    select
        organization_id,
        company_segment,
        company_size_segment
    from
        {{ ref('base_organization') }}
),

cross_join as ( -- cross join date_spine with organization ids
    select
        date_base.date as date,
        organizations.organization_id,
        organizations.company_segment,
        organizations.company_size_segment,
        'hris_people_software' as business_unit,
        'dhr' as primary_product_code
    from date_base
        cross join organizations
),

orgs_with_integrations as ( -- in order to flag all orgs who have had a time off sync in the last 3 months
    select distinct
        organization_id,
        true as has_time_off_sync_last_90d
    from {{ ref('int_integration_syncs_unioned') }}
    where
        sync_item in ('gp_time_off', 'time_off')
        and sync_created_at >= dateadd(month, -3, current_date)
),

time_off_activity_base as (
    select
        tod.reporting_date,
        tod.contract_type_main,
        tod.organization_id,
        coalesce(owi.has_time_off_sync_last_90d, false) as has_time_off_sync_last_90d,
        coalesce(count(distinct tod.contract_id), 0) as count_active_workers_contract_type,
        coalesce(count(distinct case when tod.count_time_offs_received_on_date > 0 then tod.recipient_profile_id end), 0) as count_recipients_on_date,
        sum(count_recipients_on_date)
            over (
                partition by tod.organization_id, tod.contract_type_main
                order by tod.reporting_date asc rows between 180 preceding and current row
            )
            as count_recipients_last_6_months
    from {{ ref('int_contract_time_off_daily') }} as tod
        left join orgs_with_integrations as owi
            on tod.organization_id = owi.organization_id
    group by
        tod.reporting_date,
        tod.contract_type_main,
        tod.organization_id,
        has_time_off_sync_last_90d
),

time_off_activity_final as (
    select
        reporting_date,
        organization_id,
        has_time_off_sync_last_90d,
        coalesce(max(case when contract_type_main = 'eor' then count_active_workers_contract_type end), 0) as count_active_workers_eor,
        coalesce(max(case when contract_type_main = 'gp' then count_active_workers_contract_type end), 0) as count_active_workers_gp,
        coalesce(max(case when contract_type_main = 'eor' then count_recipients_last_6_months end), 0) as count_recipients_last_6_months_eor,
        coalesce(max(case when contract_type_main = 'gp' then count_recipients_last_6_months end), 0) as count_recipients_last_6_months_gp
    from time_off_activity_base
    group by
        reporting_date,
        organization_id,
        has_time_off_sync_last_90d
),

manually_created_policies as (
    select
        p.created_at::date as policy_created_date,
        p.organization_id,
        count(p.policy_id) as policies_created_on_date
    from
        {{ ref('stg_deel_time_off__policies') }} as p
    where lower(p.policy_origin_type) = 'client' --manually created policies
    group by policy_created_date, p.organization_id

),

time_off_policy_adopters as (
    select
        p.organization_id,
        pa.policy_id,
        min(pa.created_at::date) as policy_first_assigned_date
    from {{ ref('int_deel_time_off_policy_adopters') }} as pa
        left join {{ ref('stg_deel_time_off__policies') }} as p
            on pa.policy_id = p.policy_id
    where lower(p.policy_origin_type) = 'client' --manually created policies
    group by p.organization_id, pa.policy_id
),

time_off_policy_adopters_final as (
    select
        policy_first_assigned_date,
        organization_id,
        count(policy_id) as policies_assigned_on_date
    from time_off_policy_adopters
    group by policy_first_assigned_date, organization_id
),

time_off_policies_final as (
    select
        cross_join.date,
        cross_join.organization_id,
        coalesce(mcp.policies_created_on_date, 0) as policies_created_on_date,
        coalesce(pa.policies_assigned_on_date, 0) as policies_assigned_on_date
    from cross_join
        left join manually_created_policies as mcp
            on
                cross_join.organization_id = mcp.organization_id
                and cross_join.date = mcp.policy_created_date
        left join time_off_policy_adopters_final as pa
            on
                cross_join.organization_id = pa.organization_id
                and cross_join.date = pa.policy_first_assigned_date
),

aggregated_results as (
    select
        {{ dbt_utils.generate_surrogate_key(['cross_join.date',
                                             'cross_join.organization_id',
                                             'cross_join.business_unit',
                                             'cross_join.primary_product_code']) }} as unique_key,
        cross_join.date as reporting_date,
        cross_join.organization_id::varchar as organization_id,
        cross_join.business_unit,
        cross_join.primary_product_code,
        cross_join.company_segment,
        cross_join.company_size_segment,
        deel_hr_usage.active_count,
        first_time_offs.earliest_time_off_approved_date,

        -- checking if the organization has workforce data
        sum(
            iff(
                coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size
                ) is not null, 1, 0
            )
        ) over (partition by cross_join.organization_id)
        > 0 as has_workforce_data,
        cognism.cognism_workforce_size,
        admin_workforce_data.user_workforce_size,
        csm_edited_workforce.size as csm_edited_workforce_size,
        -- adding default values for the total workforce if the organization does not have workforce data
        case
            when cross_join.company_size_segment = '1. Lower SMB: 1-50'
                then coalesce(
                    csm_edited_workforce.size,
                    admin_workforce_data.user_workforce_size,
                    cognism.cognism_workforce_size,
                    10
                )
            when cross_join.company_size_segment = '2. Upper SMB: 51-200'
                then coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size,
                    51
                )
            when cross_join.company_size_segment = '3. MM: 201-2000'
                then coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size,
                    201
                )
            when cross_join.company_size_segment = '4. Ent: 2000+'
                then coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size,
                    2000
                )
        end as total_workforce,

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

        -- pwacs
        coalesce(hris_direct_employees.count_lightweight_profiles, 0) as count_lightweight_profiles,

        -- pwacs
        coalesce(hris_direct_employees_offboarding.count_lightweight_profiles, 0) as count_lightweight_profiles_offboarded,
        (hris_direct_employees_offboarding.count_lightweight_profiles > 0) as are_lightweight_profiles_offboarded_on_date,

        -- pwacs
        coalesce(hris_direct_employees_onboarding.count_lightweight_profiles, 0) as count_lightweight_profiles_onboarded,
        (hris_direct_employees_onboarding.count_lightweight_profiles > 0) as are_lightweight_profiles_onboarded_on_date,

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

        -- worker relationships
        coalesce(worker_relationships.count_all_relationships, 0) as count_relationships_assigned,
        sum(count_relationships_assigned)
            over (partition by cross_join.organization_id order by cross_join.date)
        >= deel_hr_usage.active_count * 0.5 as has_majority_worker_relationships,

        -- org structure
        coalesce(org_structure.count_teams, 0) as count_teams_created,

        -- org chart
        coalesce(org_chart_agg.count_relationships, 0) as count_org_chart,
        (org_chart_agg.count_relationships > 0) as is_org_chart_used_on_date,
        has_majority_worker_relationships or count_teams_created >= 1 as has_org_structure_or_worker_relations_adopted,

        -- deel_hr activation
        deel_hr_usage.snapshot_date is not null as is_deel_hr_active_on_date,

        -- custom role assignments
        coalesce(custom_role_assignments.count_custom_role_assignments, 0) as count_custom_role_assignments,
        (custom_role_assignments.count_custom_role_assignments > 0) as is_custom_role_assigned_on_date,

        -- approval policies
        approval_policies.organization_id is not null as has_active_approval_policy_on_date,
        sub_feature_adoption.organization_id is not null as has_sub_feature_adoption_on_date,
        policy_engagement.organization_id is not null as has_policy_engagement_on_date,
        substitute_approver_configured.organization_id is not null as has_substitute_approver_configured_on_date,

        -- active organizations
        org_rev_daily.saas_revenue_usd_daily > 0
        or org_rev_daily.service_revenue_usd_daily > 0
        or organization_contracts_daily.contracts_active_daily > 0 as is_organization_active_on_date,

        -- returning non-null values of the payload:activated field for each organization
        -- then propagating the value to the next non-null value (continuous lag)
        -- coalescing so that the first lag value isn't null
        {% for product in products %}
            coalesce(
                lag({{ product }}_product_events.is_{{ product }}_activated) ignore nulls
                    over (partition by cross_join.organization_id order by cross_join.date),
                false
            ) as is_{{ product }}_enabled,
        {% endfor %}

        -- return true if there is at least one true in the set, and false only if all values are false
        max(is_custom_data_reports_used_on_date)
            over (partition by cross_join.organization_id order by cross_join.date rows between 29 preceding and current row)
            as has_retained_custom_report_last_30d,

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

        --time off activity
        time_off_activity_final.count_active_workers_eor,
        time_off_activity_final.count_active_workers_gp,
        time_off_activity_final.count_recipients_last_6_months_eor,
        time_off_activity_final.count_recipients_last_6_months_gp,
        time_off_activity_final.has_time_off_sync_last_90d,

        --demographic fields 
        demo.count_demographic_fields_enabled_to_date,
        demo.count_demographic_fields_disabled_to_date,
        demo.count_demographic_fields_filled_on_date,
        demo.count_demographic_fields_filled_to_date,
        demo.count_workers_eligible_for_demographic_fields,
        demo.count_gender_fields_filled_to_date,
        demo.count_workers_eligible_for_gender_field,
        demo.count_ethnicity_fields_filled_to_date,
        demo.count_workers_eligible_for_ethnicity_field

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
        left join first_time_offs
            on
                cross_join.organization_id = first_time_offs.organization_id
                and cross_join.date = first_time_offs.earliest_time_off_approved_date
        left join logins
            on
                cross_join.organization_id = logins.organization_id
                and cross_join.date = logins.created_date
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
        left join custom_role_assignments
            on
                cross_join.organization_id = custom_role_assignments.organization_id
                and cross_join.date = custom_role_assignments.event_date
        left join approval_policies
            on
                cross_join.organization_id = approval_policies.organization_id
                and cross_join.date = approval_policies.requested_date
        left join sub_feature_adoption
            on
                cross_join.organization_id = sub_feature_adoption.organization_id
                and cross_join.date = sub_feature_adoption.date
        left join policy_engagement
            on
                cross_join.organization_id = policy_engagement.organization_id
                and cross_join.date = policy_engagement.engagement_date
        left join substitute_approver_configured
            on
                cross_join.organization_id = substitute_approver_configured.organization_id
                and cross_join.date = substitute_approver_configured.date
        left join salesforce_workforce_data as cognism
            on
                cross_join.organization_id = cognism.organization_id
                and cross_join.date between cognism.start_date and cognism.end_date
        left join admin_workforce_data
            on
                cross_join.organization_id = admin_workforce_data.organization_id
                and cross_join.date between admin_workforce_data.start_date and admin_workforce_data.end_date
        left join workforce_size_updates_cte_2 as csm_edited_workforce
            on
                csm_edited_workforce.is_edited_by_csm
                and cross_join.organization_id = csm_edited_workforce.organization_id
                and cross_join.date between csm_edited_workforce.start_date and csm_edited_workforce.end_date
        left join org_rev_daily
            on
                cross_join.organization_id = org_rev_daily.organization_id
                and cross_join.date = org_rev_daily.reporting_date
        left join organization_contracts_daily
            on
                cross_join.organization_id = organization_contracts_daily.organization_id
                and cross_join.date = organization_contracts_daily.reporting_date
        left join org_structure
            on
                cross_join.organization_id = org_structure.organization_id
                and cross_join.date = org_structure.team_created_date
        left join org_chart_agg
            on
                cross_join.organization_id = org_chart_agg.organization_id
                and cross_join.date = org_chart_agg.event_date
        left join worker_relationships
            on
                cross_join.organization_id = worker_relationships.organization_id
                and cross_join.date = worker_relationships.created_date
        left join hris_demographic_fields as demo
            on
                cross_join.organization_id = demo.organization_id
                and cross_join.date = demo.date

        --noqa: disable=LT02
        {% for product in products %}
        left join {{ product }}_product_events
            on
                cross_join.organization_id = {{ product }}_product_events.organization_id
                and cross_join.date = {{ product }}_product_events.created_date
        {% endfor %}
        --noqa: enable=LT02
        left join time_off_activity_final
            on
                cross_join.organization_id = time_off_activity_final.organization_id
                and cross_join.date = time_off_activity_final.reporting_date
        left join time_off_policies_final
            on
                cross_join.organization_id = time_off_policies_final.organization_id
                and cross_join.date = time_off_policies_final.date
),

-- window functions cannot be used as inputs or parameters to other window functions, so we need to create another CTE to use the sum_features_used_5d column
-- a glitch in snowflake causes condition_true_event to not work properly when used in the same CTE as the window function, moving setup moments to a separate CTE
final as (
    select
        unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        company_segment,
        company_size_segment,
        active_count,
        earliest_time_off_approved_date,
        has_workforce_data,
        cognism_workforce_size,
        user_workforce_size,
        csm_edited_workforce_size,
        total_workforce,
        is_deel_hr_auto_enabled,
        count_direct_employees,
        count_direct_employees_offboarded,
        are_direct_employees_offboarded_on_date,
        count_direct_employees_onboarded,
        are_direct_employees_onboarded_on_date,
        count_lightweight_profiles,
        count_lightweight_profiles_offboarded,
        are_lightweight_profiles_offboarded_on_date,
        count_lightweight_profiles_onboarded,
        are_lightweight_profiles_onboarded_on_date,
        count_custom_fields,
        is_custom_fields_used_on_date,
        count_workflows_used,
        is_workflow_used_on_date,
        count_time_offs,
        is_time_offs_used_on_date,
        count_mass_edits,
        count_number_of_workers_mass_edited,
        is_mass_edits_used_on_date,
        count_custom_data_reports,
        is_custom_data_reports_used_on_date,
        count_dashboards,
        is_dashboards_used_on_date,
        count_direct_employees_logged_in,
        are_direct_employees_logged_in_on_date,
        count_org_chart,
        is_org_chart_used_on_date,
        is_deel_hr_active_on_date,
        count_custom_role_assignments,
        is_custom_role_assigned_on_date,
        has_active_approval_policy_on_date,
        has_sub_feature_adoption_on_date,
        has_policy_engagement_on_date,
        has_substitute_approver_configured_on_date,
        is_organization_active_on_date,
        is_deel_hr_enabled,
        is_deel_plugins_enabled,
        has_retained_custom_report_last_30d,
        is_deel_hr_feature_active_on_date,
        daily_sum_features_used,
        sum_features_used_28d,

        has_majority_worker_relationships,
        has_org_structure_or_worker_relations_adopted,
        count_relationships_assigned,
        count_teams_created,

        count_active_workers_eor,
        count_active_workers_gp,
        count_recipients_last_6_months_eor,
        count_recipients_last_6_months_gp,
        has_time_off_sync_last_90d,

        count_demographic_fields_enabled_to_date,
        count_demographic_fields_disabled_to_date,
        count_demographic_fields_filled_on_date,
        count_demographic_fields_filled_to_date,
        count_workers_eligible_for_demographic_fields,
        count_gender_fields_filled_to_date,
        count_workers_eligible_for_gender_field,
        count_ethnicity_fields_filled_to_date,
        count_workers_eligible_for_ethnicity_field,

        -- habit moments
        conditional_true_event(
            active_count >= iff(
                company_segment = 'SMB',
                total_workforce * 0.8,
                total_workforce
            )
        ) over (partition by organization_id order by reporting_date) > 0 as has_setup_moment_on_date,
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

select *
from final
