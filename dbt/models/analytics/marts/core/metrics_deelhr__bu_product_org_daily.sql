-- metrics_deelhr__bu_product_org_daily

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}


with final as (
    select
        unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,

        count_custom_data_reports,
        count_custom_fields_used,
        count_dashboards,
        count_direct_employees,
        count_direct_employees_logged_in,
        count_direct_employees_offboarded,
        count_direct_employees_onboarded,
        count_lightweight_profiles,
        count_lightweight_profiles_offboarded,
        count_lightweight_profiles_onboarded,
        count_mass_edits,
        count_number_of_workers_mass_edited,
        count_org_chart,
        count_time_offs,
        count_workflows_used,
        count_custom_role_assignments,
        count_relationships_assigned,
        count_teams_created,

        has_org_structure_or_worker_relations_adopted,
        has_majority_worker_relationships,
        is_organization_active_on_date,
        is_custom_data_reports_used_on_date,
        is_custom_fields_used_on_date,
        is_dashboards_used_on_date,
        is_deel_hr_auto_enabled,
        is_deel_hr_enabled,
        is_mass_edits_used_on_date,
        is_org_chart_used_on_date,
        is_time_offs_used_on_date,
        is_workflow_used_on_date,
        is_deel_hr_active_on_date,
        is_custom_role_assigned_on_date,
        has_active_approval_policy_on_date,
        has_sub_feature_adoption_on_date,
        has_policy_engagement_on_date,
        has_substitute_approver_configured_on_date,
        is_deel_hr_feature_active_on_date,
        are_direct_employees_logged_in_on_date,
        are_direct_employees_offboarded_on_date,
        are_direct_employees_onboarded_on_date,
        are_lightweight_profiles_offboarded_on_date,
        are_lightweight_profiles_onboarded_on_date,
        has_setup_moment_on_date,
        has_aha_moment_on_date,
        has_habit_moment_on_date,
        has_retained_custom_report_last_30d,
        count_demographic_fields_enabled_to_date,
        count_demographic_fields_disabled_to_date,
        count_demographic_fields_filled_on_date,
        count_demographic_fields_filled_to_date,
        count_workers_eligible_for_demographic_fields,
        count_gender_fields_filled_to_date,
        count_workers_eligible_for_gender_field,
        count_ethnicity_fields_filled_to_date,
        count_workers_eligible_for_ethnicity_field,
        count_active_workers_eor,
        count_active_workers_gp,
        count_recipients_last_6_months_eor,
        count_recipients_last_6_months_gp,
        has_time_off_sync_last_90d,
        daily_sum_features_used,
        sum_features_used_28d,
        company_segment,
        company_size_segment,
        active_count,
        earliest_time_off_approved_date,
        has_workforce_data,
        cognism_workforce_size,
        user_workforce_size,
        csm_edited_workforce_size,
        total_workforce,
        is_deel_plugins_enabled


    from {{ ref('int_organization_deelhr_daily') }}
)

select * from final
