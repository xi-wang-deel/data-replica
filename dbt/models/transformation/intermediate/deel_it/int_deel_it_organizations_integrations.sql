-- int_deel_it_organizations_integrations

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

-- =============================================================================
-- CONFIGURATION: MDM Feature Tracking Columns
-- =============================================================================
-- This model tracks MDM feature enablement status and management flags
-- for organizations, providing historical timestamps of when features
-- were enabled/disabled

{% set mdm_features = [
    'mdm',
    'platform',
    'identity'
] %}

with organizations_mapped as (

    select *
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}

),

mdm_configurations as (

    select
        organization_id,
        {%- for feature in mdm_features %}
            max(iff(feature_name = '{{ feature }}', is_enabled, null)) as is_{{ feature }}_enabled,
            max(iff(feature_name = '{{ feature }}', is_managed, null)) as is_{{ feature }}_managed,
            min(iff(feature_name = '{{ feature }}', enabled_at, null)) as first_{{ feature }}_enabled_at,
        {%- endfor %}
        {%- for feature in mdm_features %}
            max(iff(feature_name = '{{ feature }}', disabled_at, null)) as last_{{ feature }}_disabled_at
            {%- if not loop.last %},{% endif %}
        {%- endfor %}
    from {{ ref('stg_deel_integrations__mdm_configurations') }}
    group by 1

),

final as (

    select
        -- IDs
        mapped.organization_id,
        mapped.hofy_organization_id,

        -- MDM Feature Statuses
        coalesce(mdm.is_mdm_enabled, false) as is_mdm_enabled,
        coalesce(mdm.is_mdm_managed, false) as is_mdm_managed,
        coalesce(mdm.is_platform_enabled, false) as is_platform_enabled,
        coalesce(mdm.is_platform_managed, false) as is_platform_managed,
        coalesce(mdm.is_identity_enabled, false) as is_identity_enabled,
        coalesce(mdm.is_identity_managed, false) as is_identity_managed,

        -- MDM Feature Timestamps
        mdm.first_mdm_enabled_at,
        mdm.first_platform_enabled_at,
        mdm.first_identity_enabled_at,
        mdm.last_mdm_disabled_at,
        mdm.last_platform_disabled_at,
        mdm.last_identity_disabled_at,

        -- Organization Mapping Fields
        mapped.match_type,
        mapped.hofy_organization_int_id,
        mapped.extracted_domain,
        mapped.region,
        mapped.sub_region,
        mapped.account_company_size_segment,
        mapped.organization_uuid,
        mapped.account_company_segment,
        mapped.is_deel_it_ready,
        mapped.deel_last_updated_at,
        mapped.id_deprecated,
        mapped.created_at,
        mapped.created_date,
        mapped.organization_name,
        mapped.organization_type,
        mapped.status,
        mapped.customer_since,
        mapped.cohort_start_date,
        mapped.customer_starting_terms_type,
        mapped.partner_organization_id,
        mapped.hofy_opportunity_owner,
        mapped.deel_customer_type,
        mapped.is_deel,
        mapped.referral_partner_account_id,
        mapped.referral_partner_organization_name,
        mapped.is_currently_inactive,
        mapped.pursuit_started_date,
        mapped.contract_signed_date,
        mapped.opportunity_close_date,
        mapped.number_of_assets,
        mapped.number_of_devices,
        mapped.number_of_devices_added_last_6m,
        mapped.number_of_assets_uploaded,
        mapped.number_of_devices_uploaded,
        mapped.device_acquisition_type,
        mapped.device_rental_term,
        mapped.device_rental_payment_schema,
        mapped.device_service_bundle_name,
        mapped.device_service_length,
        mapped.device_service_has_loaner,
        mapped.device_service_payment_schema,
        mapped.device_has_extended_warranty,
        mapped.device_warranty_payment_schema,
        mapped.first_terms_and_conditions_name,
        mapped.latest_terms_and_conditions_name,
        mapped.count_laptop_equipped_users,
        mapped.is_self_sign_up,
        mapped.id_to_md5_to_hex,
        mapped.host_agent_enabled,
        mapped.devices_with_hofy_agent_installed,
        mapped.rental_cancellation_discount,
        mapped.count_dse_completed_users,
        mapped.domain,
        mapped.byod_activation_fee_amount,
        mapped.byod_activation_fee_currency,
        mapped.byod_storage_fee_amount,
        mapped.byod_storage_fee_currency,
        mapped.has_salesforce_account,
        mapped.hofy_salesforce_account_id,
        mapped.hofy_account_owner,
        mapped.onboarding_specialist_owner,
        mapped.customer_success_owner,
        mapped.account_executive_owner,
        mapped.hofy_sales_territory,
        mapped.account_website_domain,
        mapped.cognism_id,
        mapped.days_since_onboarded,
        mapped.salesforce_account_classification,
        mapped.industry_l1,
        mapped.industry_l1_source,
        mapped.company_headcount_salesforce,
        mapped.default_subsidiary_id,
        mapped.default_subsidiary_name,
        mapped.default_subsidiary_registered_company_number,
        mapped.default_subsidiary_country,
        mapped.default_subsidiary_country_code,
        mapped.org_has_duplicate_salesforce_accounts,
        mapped.days_pursuit_to_signed,
        mapped.days_pursuit_to_first_order,
        mapped.days_signed_to_first_order,
        mapped.has_device_config_requirements,
        mapped.devices_requiring_config,
        mapped.has_used_rentals,
        mapped.device_has_extended_service,
        mapped.currency,
        mapped.mdm_enabled,
        mapped.mdm_count,
        mapped.mdm_fee_amount,
        mapped.mdm_fee_currency,
        mapped.laptop_config_fee_amount,
        mapped.laptop_config_fee_currency,
        mapped.credit_limit_amount,
        mapped.credit_limit_currency,
        mapped.count_all_contracts,
        mapped.count_managers,
        mapped.count_managers_logged_in,
        mapped.count_managers_logged_in_more_then_once,
        mapped.count_all_users,
        mapped.count_users_first_three_months,
        mapped.count_equipped_users,
        mapped.tcv_gbp_per_user_equipped,
        mapped.org_tcv_all_time_usd,
        mapped.org_tcv_all_time_gbp,
        mapped.org_tcv_first_56days_usd,
        mapped.org_tcv_first_7days_gbp,
        mapped.org_tcv_first_30days_gbp,
        mapped.org_tcv_first_56days_gbp,
        mapped.org_tcv_first_90days_gbp,
        mapped.org__mdm__tcv_first_90days_gbp,
        mapped.org__laptop_config__tcv_first_90days_gbp,
        mapped.org__store_and_reuse__tcv_first_90days_gbp,
        mapped.final_deal_target_amount_gbp,
        mapped.first_90_days_pct_of_target,
        mapped.welcome_packs_enabled,
        mapped.service_desk_enabled,
        mapped.first_order_date,
        mapped.handover_date,
        mapped.default_payment_type,
        mapped.default_subsidiary_address,
        mapped.default_subsidiary_post_code

    from organizations_mapped as mapped
        left join mdm_configurations as mdm
            on mapped.organization_id = mdm.organization_id
)

select * from final
