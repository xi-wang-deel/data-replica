-- int_organization_deelhr_daily.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    transient = false,
    on_schema_change = 'sync_all_columns',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}


{% set products = [
    'deel_hr',
    'deel_plugins',
] %}

{% set contract_types = [
    'eor',
    'ic',
    'gp',
    'peo',
    'hris'
] %}


with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where
        date between '2023-01-01' and current_date()
),

direct_employees as (
    select
        hris_profile_id,
        is_app_experience_lightweight
    from {{ ref('int_hris_profiles') }}
),

daily_hris_profile_spine as ( -- import date / hris_profile_id values for date spine
    select
        iac.date::date as date,
        iac.hris_profile_id,
        iac.organization_id,
        iac.contract_type_group,
        ihp.is_hris_profile_active,
        count(case when iac.is_active_on_date then iac.contract_id end) as count_active_contracts_on_date
    from {{ ref('int_contract_activity_daily') }} as iac
        left join {{ ref('int_hris_profiles') }} as ihp
            on iac.hris_profile_id = ihp.hris_profile_id
    where
        iac.date >= '2023-01-01'
        and iac.hris_profile_id is not null
        and iac.organization_id is not null
        and iac.is_active_on_date = true
    group by all
),


active_workers as ( -- calculating the number of workers and hris direct employees active per organization by date (total)
    select
        contracts_activity.organization_id,
        contracts_activity.date,
        count(
            distinct contracts_activity.hris_profile_id
        ) as count_active_workers,
        count(
            case
                when contracts_activity.contract_type_group = 'hris'
                    then contracts_activity.hris_profile_id
            end
        ) as count_direct_employees,
        count(
            case
                when contracts_activity.contract_type_group = 'hris' and hp.is_app_experience_lightweight
                    then contracts_activity.hris_profile_id
            end
        ) as count_lightweight_profiles
    from daily_hris_profile_spine as contracts_activity
        left join direct_employees as hp
            on contracts_activity.hris_profile_id = hp.hris_profile_id
    group by contracts_activity.organization_id, contracts_activity.date
),

hris_direct_employees_offboarding as ( -- calculating the number of hris direct employees active per organization by date (offboarding)
    select
        c.organization_id,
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
        c.organization_id,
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

tfour_release as ( -- import tfour release data
    select
        organization_id,
        is_tfour_release as is_deel_hr_auto_enabled
    from {{ ref('base_organization') }}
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
        approval_policy_id in (select approval_policy_id from approval_policy_substitutes) -- noqa: RF02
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
    where approval_policy_id in (select apl.approval_policy_id from approval_policy_levels as apl)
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

org_rev_daily as ( -- import organization revenue metrics on daily granularity
    select
        organization_id,
        reporting_date,
        sum(saas_revenue_usd) as saas_revenue_usd_daily,
        sum(service_revenue_usd) as service_revenue_usd_daily
    from {{ ref('int_organization_revenue_daily') }}
    where
        organization_id != 'no_organization_attributed'
    group by organization_id, reporting_date
),

organization_contracts_daily as ( -- import organization contracts metrics on daily granularity
    select
        organization_id,
        reporting_date,
        sum(contracts_active_daily) as contracts_active_daily
    from {{ ref('int_organization_contracts_daily') }}
    where
        organization_id != 'no_organization_attributed'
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
        date_base.date,
        organizations.organization_id,
        organizations.company_segment,
        organizations.company_size_segment,
        'hris_people_software' as business_unit,
        'no_primary_product_attributed' as primary_product_code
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
        coalesce(count(distinct c.hris_profile_id), 0) as count_active_workers_contract_type,
        coalesce(count(distinct case when tod.count_time_offs_received_on_date > 0 then c.hris_profile_id end), 0) as count_recipients_on_date,
        coalesce(count(distinct case when tod.has_time_off_activity_last_180d then c.hris_profile_id end), 0)
            as count_recipients_last_6_months
    from {{ ref('int_contract_time_off_daily') }} as tod
        left join orgs_with_integrations as owi
            on tod.organization_id = owi.organization_id
        left join {{ ref('int_contracts') }} as c
            on tod.contract_id = c.contract_id
        inner join direct_employees as de
            on
                c.hris_profile_id = de.hris_profile_id
                and not de.is_app_experience_lightweight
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
        {% for contract_type in contract_types %}
            coalesce(max(case when contract_type_main = '{{ contract_type }}' then count_active_workers_contract_type end), 0)
                as {{ contract_type }}_active_workers,
            coalesce(max(case when contract_type_main = '{{ contract_type }}' then count_recipients_last_6_months end), 0)
                as count_recipients_last_6_months_{{ contract_type }},
        {% endfor %}
        has_time_off_sync_last_90d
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
    where p.policy_origin_type in ('CLIENT', 'ONBOARDING') --manually created policies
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


legacy_product_data_hub_features as (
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
        {{ ref('int_deel_hr_features') }}
    where
        feature_name in (
            'deel_hr_setup',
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
    group by
        reporting_date,
        organization_id
),

legacy_activation_metrics as (
    select
        organization_id,
        reporting_date,

        -- hris direct employees offboarding
        coalesce(count_direct_employees_offboarded, 0) as count_direct_employees_offboarded,
        deel_hr_direct_employee_offboarding as are_direct_employees_offboarded_on_date,

        -- hris direct employees onboarding
        coalesce(count_direct_employees_onboarded, 0) as count_direct_employees_onboarded,
        deel_hr_direct_employee_onboarding as are_direct_employees_onboarded_on_date,

        -- custom fields
        coalesce(count_custom_fields_used, 0) as count_custom_fields_used,
        deel_hr_custom_fields_usage as is_custom_fields_used_on_date,

        -- workflows created
        coalesce(count_workflows_used, 0) as count_workflows_used,
        deel_hr_workflows_engagement as is_workflow_used_on_date,

        -- time offs
        coalesce(count_time_offs, 0) as count_time_offs,
        deel_hr_time_off_usage as is_time_offs_used_on_date,

        -- mass edits
        coalesce(count_mass_edits, 0) as count_mass_edits,
        deel_hr_mass_editing as is_mass_edits_used_on_date,

        -- custom data reports
        coalesce(count_custom_data_reports, 0) as count_custom_data_reports,
        deel_hr_custom_reports as is_custom_data_reports_used_on_date,

        -- dashboards
        coalesce(count_dashboards, 0) as count_dashboards,
        deel_hr_dashboards as is_dashboards_used_on_date,

        -- logins
        coalesce(count_direct_employees_logged_in, 0) as count_direct_employees_logged_in,
        deel_hr_direct_employee_logins as are_direct_employees_logged_in_on_date,

        -- org chart
        coalesce(count_org_chart, 0) as count_org_chart,
        deel_hr_org_chart_relationships as is_org_chart_used_on_date,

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
        ) as is_deel_hr_feature_active_on_date

    from legacy_product_data_hub_features
),

activation_metrics as (
    select
        organization_id,
        reporting_date,
        has_gp_or_hris_active_workers,
        has_used_hris_integration_l90d,
        is_matching_setup_conditions,
        earliest_time_off_approved_date,
        has_workforce_data,
        total_workforce,
        active_count,
        is_deel_hr_active_on_date,
        user_workforce_size,
        csm_edited_workforce_size,
        sum_habit_features_adopted_30d,
        has_setup_moment_on_date,
        has_aha_moment_on_date,
        has_habit_moment_on_date,
        is_num_habit_features_used_above_threshold,
        workforce_source,
        percentage_workers_on_deel,
        has_workforce_decreased,
        have_active_workers_increased,
        n_days_from_deel_hr_first_snapshot,
        n_days_from_first_workforce_data,
        setup_reached_reason,
        workforce_source_on_setup_date,
        is_meeting_habit_conditions,
        is_percentage_workers_on_deel_above_threshold

    from {{ ref('int_deel_hr_activation') }}
),

mass_edit as ( -- calculating the number of mass edit requests for each organization by date
    select
        organization_id,
        created_at::date as created_date,
        sum(number_of_workers) as count_number_of_workers_mass_edited,
        count(mass_edit_request_id) as count_mass_edits
    from {{ ref('stg_deel_hr__mass_edit_requests') }}
    group by organization_id, created_at::date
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

hr__workers_w_org_structure as (
    select
        spine.date,
        spine.organization_id,
        count(case when events.event_type = 'assigned_org_str' then spine.hris_profile_id end)
            as count_workers_with_assigned_structures_to_date,
        count(case when events.event_type = 'assigned_worker_rel' then spine.hris_profile_id end)
            as count_workers_with_assigned_relationships_to_date,
        count(case when events.event_type = 'assigned_manager' then spine.hris_profile_id end)
            as count_workers_with_assigned_manager_to_date,
        count_workers_with_assigned_relationships_to_date - coalesce(count_workers_with_assigned_manager_to_date, 0)
            as count_workers_with_assigned_other_relationships_to_date
    from daily_hris_profile_spine as spine
        inner join
            (
                -- assigned org structures
                select
                    'assigned_org_str' as event_type,
                    ihp.hris_profile_id,
                    hp.created_at::date as date,
                    hp.hris_position_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_positions') }} as hp
                    left join {{ ref('int_hris_profiles') }} as ihp
                        on hp.hris_profile_id = ihp.hris_profile_oid
                    inner join {{ ref('stg_deel_public__hris_teams') }} as team
                        on hp.hris_team_id = team.hris_team_id
                    inner join {{ ref('stg_deel_public__hris_org_structures') }} as str
                        on team.hris_org_structure_id = str.hris_org_structure_id
                where
                    hp.hris_team_id is not null
                    and not hp.is_supportive

                union all

                -- assignment of relationships - parent
                select
                    'assigned_worker_rel' as event_type,
                    parent_hris_profile_id as hris_profile_id,
                    created_at::date as date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationships') }}

                union distinct

                -- assignment of relationships - child
                select
                    'assigned_worker_rel' as event_type,
                    child_hris_profile_id as hris_profile_id,
                    created_at::date as date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationships') }}

                union all
                -- assignment of a manager
                select
                    'assigned_manager' as event_type,
                    child_hris_profile_id as hris_profile_id,
                    created_at::date as date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('int_deel_hr__hris_relationships') }}
                where name in ('Direct Manager', 'Manager')
            ) as events
            on
                spine.hris_profile_id = events.hris_profile_id
                and spine.date >= events.date
    where
        spine.count_active_contracts_on_date > 0
    group by all
),

org_chart_settings as (
    select
        organization_id,
        updated_at::date as date,
        count(case when key = 'deel-hr-org_chart' then organization_settings_id end) as count_disabled_org_chart,
        count(case when key != 'deel-hr-org_chart' then organization_settings_id end) as count_disabled_org_chart_for_any_worker_type
    from {{ ref('stg_deel_public__organization_settings') }}
    where
        value = false
        and key in (
            'deel-hr-org_chart',
            'deel-hr-contractor',
            'deel-hr-eor_employee',
            'deel-hr-gp_direct_employee',
            'deel-hr-hris_direct_employee'
        )
    group by all
),

workforce_planning_activations as (
    select
        organization_id,
        iff(is_active, updated_at, created_at)::date as workforce_planning_last_enabled_from,
        iff(is_active, current_date, updated_at)::date as workforce_planning_last_enabled_to
    from {{ ref('stg_deel_public__hris_workforce_planning_activations') }}
    group by all
),

job_requests as (
    select
        organization_id,
        min(created_at)::date as first_job_request_created_date
    from {{ ref('int_deel_hr__hris_job_requests') }}
    where is_first_organization_job_request
    group by all
),

job_positions as (
    select
        organization_id,
        min(created_at)::date as first_job_position_created_date
    from {{ ref('int_deel_hr__hris_job_positions') }}
    where is_first_organization_job_position
    group by all
),


job_profiles as (
    select
        organization_id,
        min(created_at)::date as first_job_profile_created_date
    from {{ ref('int_deel_hr__hris_job_profiles') }}
    where is_first_organization_job_profile
    group by all
),

time_tracking_api as (
    select * from {{ ref('int_deel_hr_time_tracking_api_usage') }}
),

habit_orgs_disengagement_intervals as (
    select *
    from {{ ref('int_deel_hr_adopters_disengagement_intervals') }}
),

local_workflows as (
    select
        organization_id,
        min(created_at)::date as first_workflow_created_date
    from {{ ref('stg_deel_public__hris_workflows') }}
    group by all
),

global_workflows as (
    select
        h.organization_id,
        min(h.execution_date)::date as first_global_workflow_executed_date
    from {{ ref('stg_deel_public__hris_workflows') }} as hw
        inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as h
            on
                hw.hris_workflow_id = h.hris_workflow_id
    where hw.organization_id is null and hw.type = 'USER_DEFINED'
    group by all
),

activation_metrics_with_habit_engagement as (
    select
        act.*,
        case
            -- if 30+7 days have past from engagement_decrease and no gp/hris workers, we mark as churned
            when
                act.has_habit_moment_on_date
                and e.engagement_decrease_reason = 'no_hris_gp_workers'
                and e.disengaged_date is not null
                and act.reporting_date between e.disengaged_date and coalesce(e.reengaged_date, current_date)
                and not act.has_gp_or_hris_active_workers then 'churned_from_hris'
            -- if 30+30 days have past from disengagement but features is = 0, we mark as inactive
            when
                act.has_habit_moment_on_date
                and e.engagement_decrease_reason != 'no_hris_gp_workers'
                and e.disengaged_date is not null
                and act.reporting_date between e.disengaged_date and coalesce(e.reengaged_date, current_date)
                and act.sum_habit_features_adopted_30d = 0
                then 'inactive'
            -- if 30+30 days have past from disengagement but features is >0, we mark as disengaged
            when
                act.has_habit_moment_on_date
                and e.engagement_decrease_reason != 'no_hris_gp_workers'
                and e.disengaged_date is not null
                and act.reporting_date between e.disengaged_date and coalesce(e.reengaged_date, current_date)
                then 'disengaged'
            -- if reporting_date is disengagement and churn, we mark as at risk
            when
                act.has_habit_moment_on_date
                and act.reporting_date between e.at_risk_date and coalesce(e.disengaged_date, current_date)
                then 'at_risk'
            when
                act.has_habit_moment_on_date
                and e.organization_id is null then 'engaged'
        end as habit_organization_engagement_status,
        e.engagement_decrease_reason as habit_organization_engagement_decrease_reason,
        datediff(day, e.engagement_decrease_date, act.reporting_date) as number_days_since_engagement_decrease,
        iff(act.reporting_date = e.reengaged_date, true, false) as has_reengaged_on_date
    from activation_metrics as act
        left join habit_orgs_disengagement_intervals as e
            on
                act.organization_id = e.organization_id
                and act.reporting_date between e.at_risk_date and coalesce(e.reengaged_date, current_date)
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

        -- overall active workers
        coalesce(active_workers.count_active_workers, 0) as count_active_workers,

        -- auto enabled
        tfour_release.is_deel_hr_auto_enabled,

        -- hris direct employees
        coalesce(active_workers.count_direct_employees, 0) as count_direct_employees,

        -- hris direct employees offboarding
        legacy_activation_metrics.count_direct_employees_offboarded,
        legacy_activation_metrics.are_direct_employees_offboarded_on_date,


        -- hris direct employees onboarding
        legacy_activation_metrics.count_direct_employees_onboarded,
        legacy_activation_metrics.are_direct_employees_onboarded_on_date,

        -- pwacs
        coalesce(active_workers.count_lightweight_profiles, 0) as count_lightweight_profiles,

        -- pwacs
        coalesce(hris_direct_employees_offboarding.count_lightweight_profiles, 0) as count_lightweight_profiles_offboarded,
        (hris_direct_employees_offboarding.count_lightweight_profiles > 0) as are_lightweight_profiles_offboarded_on_date,

        -- pwacs
        coalesce(hris_direct_employees_onboarding.count_lightweight_profiles, 0) as count_lightweight_profiles_onboarded,
        (hris_direct_employees_onboarding.count_lightweight_profiles > 0) as are_lightweight_profiles_onboarded_on_date,

        -- custom fields
        legacy_activation_metrics.count_custom_fields_used,
        legacy_activation_metrics.is_custom_fields_used_on_date,

        -- workflows created
        legacy_activation_metrics.count_workflows_used,
        legacy_activation_metrics.is_workflow_used_on_date,
        iff(local_workflows.organization_id is not null and cross_join.date >= local_workflows.first_workflow_created_date, true, false)
            as has_created_first_workflow,
        iff(global_workflows.organization_id is not null and cross_join.date >= global_workflows.first_global_workflow_executed_date, true, false)
            as has_executed_first_global_workflow,

        -- time offs
        legacy_activation_metrics.count_time_offs,
        legacy_activation_metrics.is_time_offs_used_on_date,

        -- mass edits
        legacy_activation_metrics.count_mass_edits,
        legacy_activation_metrics.is_mass_edits_used_on_date,
        coalesce(mass_edit.count_number_of_workers_mass_edited, 0) as count_number_of_workers_mass_edited,

        -- custom data reports
        legacy_activation_metrics.count_custom_data_reports,
        legacy_activation_metrics.is_custom_data_reports_used_on_date,

        -- dashboards
        legacy_activation_metrics.count_dashboards,
        legacy_activation_metrics.is_dashboards_used_on_date,

        -- logins
        legacy_activation_metrics.count_direct_employees_logged_in,
        legacy_activation_metrics.are_direct_employees_logged_in_on_date,

        -- worker relationships
        coalesce(worker_relationships.count_all_relationships, 0) as count_relationships_assigned,
        hr__workers_w_org_structure.count_workers_with_assigned_relationships_to_date,
        hr__workers_w_org_structure.count_workers_with_assigned_manager_to_date,
        hr__workers_w_org_structure.count_workers_with_assigned_other_relationships_to_date,
        hr__workers_w_org_structure.count_workers_with_assigned_relationships_to_date / nullif(activation_metrics.active_count, 0)
            as perc_workers_assigned_relationships,
        hr__workers_w_org_structure.count_workers_with_assigned_manager_to_date / nullif(activation_metrics.active_count, 0)
            as perc_workers_assigned_manager,
        hr__workers_w_org_structure.count_workers_with_assigned_other_relationships_to_date / nullif(activation_metrics.active_count, 0)
            as perc_workers_assigned_other_relationships,
        perc_workers_assigned_relationships >= 0.5 as has_majority_worker_relationships,

        -- org structure
        coalesce(org_structure.count_teams, 0) as count_teams_created,
        hr__workers_w_org_structure.count_workers_with_assigned_structures_to_date,
        hr__workers_w_org_structure.count_workers_with_assigned_structures_to_date
        / nullif(activation_metrics.active_count, 0) as perc_workers_assigned_org_structure,
        perc_workers_assigned_org_structure >= 0.5 as has_majority_org_structure_assigned,

        (
            perc_workers_assigned_relationships > 0 and perc_workers_assigned_org_structure > 0
            and sum(coalesce(org_structure.count_teams, 0))
                over (partition by cross_join.organization_id order by cross_join.date)
            > 0
        ) as has_reached_org_structure_setup,


        -- org chart
        legacy_activation_metrics.count_org_chart,
        legacy_activation_metrics.is_org_chart_used_on_date,

        -- deel_hr activation
        activation_metrics.is_deel_hr_active_on_date,
        activation_metrics.is_matching_setup_conditions,
        activation_metrics.has_gp_or_hris_active_workers,
        activation_metrics.has_used_hris_integration_l90d,
        activation_metrics.user_workforce_size,
        activation_metrics.csm_edited_workforce_size,
        activation_metrics.earliest_time_off_approved_date,
        activation_metrics.has_workforce_data,
        activation_metrics.total_workforce,
        activation_metrics.active_count,
        legacy_activation_metrics.is_deel_hr_feature_active_on_date,
        activation_metrics.has_setup_moment_on_date,
        activation_metrics.has_aha_moment_on_date,
        activation_metrics.has_habit_moment_on_date,
        activation_metrics.is_meeting_habit_conditions,
        activation_metrics.is_num_habit_features_used_above_threshold,
        activation_metrics.workforce_source,
        activation_metrics.percentage_workers_on_deel,
        activation_metrics.is_percentage_workers_on_deel_above_threshold,
        activation_metrics.has_workforce_decreased,
        activation_metrics.have_active_workers_increased,
        activation_metrics.n_days_from_deel_hr_first_snapshot,
        activation_metrics.n_days_from_first_workforce_data,
        activation_metrics.setup_reached_reason,
        activation_metrics.workforce_source_on_setup_date,
        activation_metrics.sum_habit_features_adopted_30d,
        activation_metrics.habit_organization_engagement_status,
        activation_metrics.habit_organization_engagement_decrease_reason,
        activation_metrics.number_days_since_engagement_decrease,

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

        coalesce(
            lag(deel_hr_product_events.is_deel_hr_activated) ignore nulls
                over (partition by cross_join.organization_id order by cross_join.date),
            false
        ) as is_deel_hr_enabled,

        coalesce(
            lag(deel_plugins_product_events.is_deel_plugins_activated) ignore nulls
                over (partition by cross_join.organization_id order by cross_join.date),
            false
        ) as is_deel_plugins_enabled,

        -- return true if there is at least one true in the set, and false only if all values are false
        max(legacy_activation_metrics.is_custom_data_reports_used_on_date)
            over (partition by cross_join.organization_id order by cross_join.date rows between 29 preceding and current row)
            as has_retained_custom_report_last_30d,

        --time off activity
        {% for contract_type in contract_types %}
            time_off_activity_final.{{ contract_type }}_active_workers,
            time_off_activity_final.count_recipients_last_6_months_{{ contract_type }},
        {% endfor %}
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
        demo.count_workers_eligible_for_ethnicity_field,
        --org chart settings
        (
            sum(coalesce(org_chart_settings.count_disabled_org_chart, 0))
                over (partition by cross_join.organization_id order by cross_join.date)
        ) = 0 as is_org_chart_enabled,
        (
            sum(coalesce(org_chart_settings.count_disabled_org_chart_for_any_worker_type, 0))
                over (partition by cross_join.organization_id order by cross_join.date)
        ) > 0 as is_org_chart_disabled_for_any_worker_type,

        --workforce planning
        iff(
            wfp.organization_id is not null
            and cross_join.date between wfp.workforce_planning_last_enabled_from and wfp.workforce_planning_last_enabled_to,
            true,
            false
        ) as has_workforce_planning_enabled_on_date,
        iff(job_requests.organization_id is not null and cross_join.date >= job_requests.first_job_request_created_date, true, false)
            as has_created_first_job_request,
        iff(job_positions.organization_id is not null and cross_join.date >= job_positions.first_job_position_created_date, true, false)
            as has_created_first_job_position,
        iff(job_profiles.organization_id is not null and cross_join.date >= job_profiles.first_job_profile_created_date, true, false)
            as has_created_first_job_profile,


        --time_tracking_api
        time_tracking_api.shift_entries as time_tracking_shift_entries,
        time_tracking_api.api_base_url as time_tracking_api_base_url,
        time_tracking_api.count_api_requests as time_tracking_api_requests,
        time_tracking_api.failed_api_requests as time_tracking_failed_api_requests


    from cross_join
        left join active_workers
            on
                cross_join.organization_id = active_workers.organization_id
                and cross_join.date = active_workers.date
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
        left join org_rev_daily
            on
                cross_join.organization_id = org_rev_daily.organization_id
                and cross_join.date = org_rev_daily.reporting_date
        left join organization_contracts_daily
            on
                cross_join.organization_id = organization_contracts_daily.organization_id
                and cross_join.date = organization_contracts_daily.reporting_date
        left join hris_demographic_fields as demo
            on
                cross_join.organization_id = demo.organization_id
                and cross_join.date = demo.date
        left join mass_edit
            on
                cross_join.organization_id = mass_edit.organization_id
                and cross_join.date = mass_edit.created_date
        left join org_structure
            on
                cross_join.organization_id = org_structure.organization_id
                and cross_join.date = org_structure.team_created_date
        left join worker_relationships
            on
                cross_join.organization_id = worker_relationships.organization_id
                and cross_join.date = worker_relationships.created_date
        left join hr__workers_w_org_structure
            on
                cross_join.organization_id = hr__workers_w_org_structure.organization_id
                and cross_join.date = hr__workers_w_org_structure.date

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
        left join legacy_activation_metrics
            on
                cross_join.organization_id = legacy_activation_metrics.organization_id
                and cross_join.date = legacy_activation_metrics.reporting_date
        left join activation_metrics_with_habit_engagement as activation_metrics
            on
                cross_join.organization_id = activation_metrics.organization_id
                and cross_join.date = activation_metrics.reporting_date
        left join org_chart_settings
            on
                cross_join.organization_id = org_chart_settings.organization_id
                and cross_join.date = org_chart_settings.date
        left join job_requests
            on
                cross_join.organization_id = job_requests.organization_id
        left join job_positions
            on
                cross_join.organization_id = job_positions.organization_id
        left join job_profiles
            on
                cross_join.organization_id = job_profiles.organization_id
        left join workforce_planning_activations as wfp
            on
                cross_join.organization_id = wfp.organization_id
        left join time_tracking_api
            on
                cross_join.organization_id = time_tracking_api.organization_id
                and cross_join.date = time_tracking_api.reporting_date
        left join local_workflows
            on
                cross_join.organization_id = local_workflows.organization_id
        left join global_workflows
            on
                cross_join.organization_id = global_workflows.organization_id
),

final as (
    select
        unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        company_segment,
        company_size_segment,
        is_matching_setup_conditions,
        has_gp_or_hris_active_workers,
        has_used_hris_integration_l90d,
        active_count,
        earliest_time_off_approved_date,
        has_workforce_data,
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
        count_custom_fields_used,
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
        sum_habit_features_adopted_30d,
        count_active_workers,
        count_workers_with_assigned_relationships_to_date,
        count_workers_with_assigned_manager_to_date,
        count_workers_with_assigned_other_relationships_to_date,
        has_majority_worker_relationships,
        count_relationships_assigned,
        count_teams_created,
        count_workers_with_assigned_structures_to_date,
        has_majority_org_structure_assigned,
        has_reached_org_structure_setup,
        perc_workers_assigned_manager,
        perc_workers_assigned_other_relationships,
        perc_workers_assigned_org_structure,
        perc_workers_assigned_relationships,
        is_org_chart_enabled,
        is_org_chart_disabled_for_any_worker_type,
        {% for contract_type in contract_types %}
            {{ contract_type }}_active_workers,
            count_recipients_last_6_months_{{ contract_type }},
        {% endfor %}
        has_time_off_sync_last_90d,
        has_workforce_planning_enabled_on_date,
        has_created_first_job_request,
        has_created_first_job_position,
        has_created_first_job_profile,
        has_created_first_workflow,
        has_executed_first_global_workflow,
        count_demographic_fields_enabled_to_date,
        count_demographic_fields_disabled_to_date,
        count_demographic_fields_filled_on_date,
        count_demographic_fields_filled_to_date,
        count_workers_eligible_for_demographic_fields,
        count_gender_fields_filled_to_date,
        count_workers_eligible_for_gender_field,
        count_ethnicity_fields_filled_to_date,
        count_workers_eligible_for_ethnicity_field,

        time_tracking_shift_entries,
        time_tracking_api_base_url,
        time_tracking_api_requests,
        time_tracking_failed_api_requests,

        is_meeting_habit_conditions,
        is_num_habit_features_used_above_threshold,
        workforce_source,
        is_percentage_workers_on_deel_above_threshold,
        percentage_workers_on_deel,
        has_workforce_decreased,
        have_active_workers_increased,
        n_days_from_deel_hr_first_snapshot,
        n_days_from_first_workforce_data,
        setup_reached_reason,
        workforce_source_on_setup_date,

        -- activation moments
        has_setup_moment_on_date,
        has_aha_moment_on_date,
        has_habit_moment_on_date,

        -- habit engagement
        habit_organization_engagement_status,
        habit_organization_engagement_decrease_reason,
        number_days_since_engagement_decrease

    from aggregated_results
)

select *
from final
