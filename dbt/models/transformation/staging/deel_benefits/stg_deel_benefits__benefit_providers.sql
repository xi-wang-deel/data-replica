-- stg_deel_benefits__benefit_providers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as ba_benefit_provider_id,
        legal_entity_id,
        payroll_report_column_id,
        benefit_id,
        carrier_id,
        old_id,
        payroll_mapping_owner,

        -- Strings
        benefit_type,
        name as benefit_provider_name,
        country,
        currency::text as currency,
        broker_name,
        website_url,
        pricing_info_url,
        quote_banner,
        onboarding_banner_for_client,
        onboarding_banner_for_employee,
        after_onboarding_banner_for_client,
        after_onboarding_banner_for_employee,
        note_title,
        note_description,
        state,
        policy_number,
        managed_by,
        contribution_settings,
        enrollment_expiration_policy,
        billing_termination_strategy,
        coverage_termination_strategy,
        coverage_start_rule,
        new_benefit_type,

        -- Numerics
        billing_period_rule,
        eligibility_rule,
        eligibility_value,
        contribution_increase_percentage,
        benefit_contribution_flat_limit,
        franchise_amount,
        billing_termination_value,
        coverage_termination_value,
        billing_period_value,
        coverage_start_value,

        -- Booleans
        coalesce(administered_by_deel, false) as is_administered_by_deel,
        is_active,
        admin_only as is_visible_to_admin_only,
        is_plan_price_fixed,
        is_unisure,
        allows_changes_on_coverage,
        are_change_events_allowed_anytime,
        dependents_and_waivers_required as is_dependents_and_waivers_required,
        available_on_g2n_report as is_available_on_g2n_report,
        processed_as_a_benefit_in_kind as is_processed_as_a_benefit_in_kind,
        can_coincide_with_current_month,
        qle_applicable as is_qle_applicable,
        automatic_qle_applicable as is_automatic_qle_applicable,
        payroll_mapping_enabled as is_payroll_mapping_enabled,

        -- Dates
        renewal_date,

        -- Timestamps
        created_at,
        deleted_at,
        updated_at,
        administered_by_deel_starting_at,
        coverage_start_date,
        coverage_end_date,
        payroll_mapping_updated_at

        -- Semi-structured data
    from {{ source('deel_benefits', 'benefit_providers') }}
    where _fivetran_deleted = false
)

select *
from final
