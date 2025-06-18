-- dim_ba_benefit_providers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'benefits',
    tags = ['daily', 'eor']
) }}

with benefit_providers_cleaned as (

    select
        *,
        case
            when benefit_provider_name like '%Unisure%' then 'Unisure'
            else benefit_provider_name
        end as benefit_provider_name_final
    from {{ ref('stg_deel_benefits__benefit_providers') }}

),

country_counts as (

    select
        benefit_provider_name_final,
        benefit_id,
        count(distinct country) as country_count
    from benefit_providers_cleaned
    group by 1, 2

),

final as (
    select
        -- IDs
        bp.ba_benefit_provider_id,
        bp.legal_entity_id,
        bp.payroll_report_column_id,
        bp.benefit_id,
        bp.carrier_id,
        bp.old_id,
        bp.payroll_mapping_owner,

        -- Strings
        bp.benefit_type,
        bp.benefit_provider_name_final as benefit_provider_name,
        bp.country,
        bp.currency,
        bp.broker_name,
        bp.website_url,
        bp.pricing_info_url,
        bp.quote_banner,
        bp.onboarding_banner_for_client,
        bp.onboarding_banner_for_employee,
        bp.after_onboarding_banner_for_client,
        bp.after_onboarding_banner_for_employee,
        bp.note_title,
        bp.note_description,
        bp.state,
        bp.policy_number,
        bp.managed_by,
        bp.contribution_settings,
        bp.enrollment_expiration_policy,
        bp.billing_termination_strategy,
        bp.coverage_termination_strategy,
        bp.coverage_start_rule,
        bp.new_benefit_type,

        -- Numerics
        bp.billing_period_rule,
        bp.eligibility_rule,
        bp.eligibility_value,
        bp.contribution_increase_percentage,
        bp.benefit_contribution_flat_limit,
        bp.franchise_amount,
        bp.billing_termination_value,
        bp.coverage_termination_value,
        bp.billing_period_value,
        bp.coverage_start_value,

        -- Booleans
        bp.is_administered_by_deel,
        bp.is_active,
        bp.is_visible_to_admin_only,
        bp.is_plan_price_fixed,
        bp.is_unisure,
        bp.allows_changes_on_coverage,
        bp.are_change_events_allowed_anytime,
        bp.is_dependents_and_waivers_required,
        bp.is_available_on_g2n_report,
        bp.is_processed_as_a_benefit_in_kind,
        bp.can_coincide_with_current_month,
        bp.is_qle_applicable,
        bp.is_automatic_qle_applicable,
        bp.is_payroll_mapping_enabled,
        iff(cc.country_count > 1, true, false) as is_global,

        -- Dates
        bp.renewal_date,

        -- Timestamps
        bp.created_at,
        bp.deleted_at,
        bp.updated_at,
        bp.administered_by_deel_starting_at,
        bp.coverage_start_date,
        bp.coverage_end_date,
        bp.payroll_mapping_updated_at

    from benefit_providers_cleaned as bp
        left join country_counts as cc
            on
                bp.benefit_provider_name_final = cc.benefit_provider_name_final
                and bp.benefit_id = cc.benefit_id
)

select *
from final
