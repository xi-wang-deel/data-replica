-- fact_deel_it_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with orgs_core as (

    select *
    from {{ ref('int_deel_it_organizations_integrations') }}

),

org_email_domains as (

    select
        organization_id,
        email_domain
    from {{ ref('int_deel_it_organization_user_email_domain') }}

),

hris_configs as (

    select
        organization_id,
        platform
    from {{ ref('stg_deel_it_public__hris_configs') }}
    where
        status = 'complete'
        and idx_latest_sync = 1

),

platform_tier_configs as (

    select
        organization_id,
        platform_tier,
        manager_only_organization_enabled,
        auto_approval_enabled,
        device_tracked_limit
    from {{ ref('stg_deel_it_public__platform_tier_configs') }}

),

penetration as (

    select
        organization_id,
        active_employees,
        employees_on_hofy,
        frac_penetration
    from {{ ref('int_deel_it_organization_penetration_by_month') }}
    where is_latest_org_month

),

acquisition_channels as (

    select
        organization_id,
        customer_acquisition_channel_l1
    from {{ ref('int_deel_it_organizations_acquisition_channel') }}

),

size_segments as (

    select
        organization_id,
        company_size_segment
    from {{ ref('int_deel_it_organization_size_segments') }}

),

orgs_with_data_erasures as (

    select distinct
        organization_id,
        true as has_used_data_erasure
    from {{ ref('stg_deel_it_public__data_erasures') }}

),

orgs_with_asset_clearances as (

    select distinct
        organization_id,
        true as has_used_asset_clearance
    from {{ ref('stg_deel_it_public__asset_clearance_requests') }}

),

orgs_with_store_and_reuse as (

    select distinct
        organization_id,
        true as has_used_store_and_reuse
    from {{ ref('int_deel_it_assignments') }}
    where is_store_and_reuse

),

org_country_counts as (

    select
        organization_id,
        count_contract_regions,
        count_contract_countries
    from {{ ref('int_deel_it_organization_country_counts') }}

),

org_country_penetration as (

    select
        organization_id,
        country_penetration
    from {{ ref('int_deel_it_organization_country_penetration') }}

),

allows_non_manager_orders as (

    select distinct
        organization_id,
        true as has_non_manager_orders
    from {{ ref('int_deel_it_requests') }}
    where not is_manager_order

),

org_quarters as (

    select
        organization_id,
        created_quarter,
        pursuit_started_quarter,
        contract_signed_quarter,
        first_order_quarter
    from {{ ref('int_deel_it_organization_quarters') }}

),

contract_settings as (

    select
        organization_id,
        default_contract_extend_option_devices,
        default_contract_end_option_devices,
        default_contract_extend_option_accessories,
        default_contract_end_option_accessories
    from {{ ref('int_deel_it_end_of_contract_settings') }}

),

orgs_per_seat_pricing as (

    select
        organization_id,
        num_users_on_free_policy,
        num_users_on_paid_policy
    from {{ ref('int_deel_it_it_policies') }}

),

final as (

    select
        -- ids
        orgs_core.hofy_organization_id,
        orgs_core.hofy_organization_int_id,
        orgs_core.organization_uuid as deel_organization_uuid,
        orgs_core.is_deel_it_ready,
        orgs_core.deel_last_updated_at,
        orgs_core.id_deprecated,
        orgs_core.created_at,
        orgs_core.created_date,
        orgs_core.organization_name,
        orgs_core.organization_type,
        orgs_core.status,
        acquisition_channels.customer_acquisition_channel_l1,
        orgs_core.customer_since,
        orgs_core.cohort_start_date,
        platform_tier_configs.platform_tier,
        orgs_core.customer_starting_terms_type,
        orgs_core.partner_organization_id,
        partner_org.organization_name as partner_organization_name,
        orgs_core.default_subsidiary_id,
        orgs_core.default_subsidiary_name,
        orgs_core.default_subsidiary_registered_company_number,
        orgs_core.default_subsidiary_country,
        orgs_core.default_subsidiary_country_code,
        orgs_core.has_salesforce_account,
        orgs_core.hofy_salesforce_account_id,
        orgs_core.hofy_account_owner,
        orgs_core.onboarding_specialist_owner,
        orgs_core.customer_success_owner,
        orgs_core.account_executive_owner,
        orgs_core.hofy_opportunity_owner,
        orgs_core.hofy_sales_territory,
        orgs_core.account_website_domain,
        orgs_core.cognism_id,
        org_email_domains.email_domain as user_email_domain,
        size_segments.company_size_segment,
        size_segments.company_size_segment as company_size_segment_simple,
        orgs_core.days_since_onboarded,
        orgs_core.salesforce_account_classification,
        orgs_core.industry_l1,
        orgs_core.industry_l1_source,
        hris_configs.platform as hris_platform,
        penetration.active_employees as company_headcount_salesforce,
        penetration.employees_on_hofy,
        penetration.frac_penetration as pct_employees_on_hofy,
        orgs_core.currency,
        orgs_core.mdm_enabled,
        orgs_core.mdm_count,
        orgs_core.mdm_fee_amount,
        orgs_core.mdm_fee_currency,
        orgs_core.has_device_config_requirements,
        orgs_core.devices_requiring_config,
        orgs_core.laptop_config_fee_amount,
        orgs_core.laptop_config_fee_currency,
        orgs_core.credit_limit_amount,
        orgs_core.credit_limit_currency,
        orgs_core.count_all_contracts,
        orgs_core.count_managers,
        orgs_core.count_managers_logged_in,
        orgs_core.count_managers_logged_in_more_then_once,
        orgs_core.count_all_users,
        orgs_core.count_users_first_three_months,
        orgs_core.count_equipped_users,
        orgs_core.tcv_gbp_per_user_equipped,
        orgs_core.org_tcv_all_time_usd,
        orgs_core.org_tcv_all_time_gbp,
        orgs_core.org_tcv_first_56days_usd,
        orgs_core.org_tcv_first_7days_gbp,
        orgs_core.org_tcv_first_30days_gbp,
        orgs_core.org_tcv_first_56days_gbp,
        orgs_core.org_tcv_first_90days_gbp,
        orgs_core.org__mdm__tcv_first_90days_gbp,
        orgs_core.org__laptop_config__tcv_first_90days_gbp,
        orgs_core.org__store_and_reuse__tcv_first_90days_gbp,
        orgs_core.final_deal_target_amount_gbp,
        orgs_core.first_90_days_pct_of_target,
        platform_tier_configs.auto_approval_enabled,
        orgs_core.welcome_packs_enabled,
        platform_tier_configs.manager_only_organization_enabled as manager_only_organization,
        orgs_core.service_desk_enabled,
        orgs_core.org_has_duplicate_salesforce_accounts,
        orgs_core.first_order_date,
        orgs_core.handover_date,
        orgs_core.default_payment_type,
        orgs_core.deel_customer_type,
        orgs_core.is_deel,
        orgs_core.referral_partner_account_id,
        orgs_core.referral_partner_organization_name,
        orgs_core.is_currently_inactive,
        orgs_core.pursuit_started_date,
        orgs_core.contract_signed_date,
        orgs_core.opportunity_close_date,
        orgs_core.days_pursuit_to_signed,
        orgs_core.days_pursuit_to_first_order,
        orgs_core.days_signed_to_first_order,
        orgs_core.number_of_assets,
        platform_tier_configs.device_tracked_limit,
        greatest(
            0,
            (
                orgs_core.number_of_assets
                - platform_tier_configs.device_tracked_limit
            )
        ) as count_devices_over_platform_tier_limit,
        orgs_core.number_of_devices,
        orgs_core.number_of_devices_added_last_6m,
        orgs_core.number_of_assets_uploaded,
        orgs_core.number_of_devices_uploaded,
        orgs_core.device_acquisition_type,
        orgs_core.device_rental_term,
        orgs_core.device_rental_payment_schema,
        orgs_core.device_service_bundle_name,
        orgs_core.device_service_length,
        orgs_core.device_service_has_loaner,
        orgs_core.device_service_payment_schema,
        orgs_core.device_has_extended_warranty,
        orgs_core.device_warranty_payment_schema,
        orgs_core.first_terms_and_conditions_name,
        orgs_core.latest_terms_and_conditions_name,
        contract_settings.default_contract_extend_option_devices,
        contract_settings.default_contract_end_option_devices,
        contract_settings.default_contract_extend_option_accessories,
        contract_settings.default_contract_end_option_accessories,
        orgs_core.count_laptop_equipped_users,
        orgs_core.has_used_rentals,
        orgs_core.device_has_extended_service,
        coalesce(orgs_with_data_erasures.has_used_data_erasure, false) as has_used_data_erasure,
        coalesce(orgs_with_asset_clearances.has_used_asset_clearance, false) as has_used_asset_clearance,
        coalesce(orgs_with_store_and_reuse.has_used_store_and_reuse, false) as has_used_store_and_reuse,
        coalesce(allows_non_manager_orders.has_non_manager_orders, false) as has_non_manager_orders,
        coalesce(hris_configs.platform is not null, false) as has_enabled_hris,
        coalesce(orgs_core.number_of_assets_uploaded > 0, false) as has_uploaded_own_assets,
        org_country_counts.count_contract_regions,
        org_country_counts.count_contract_countries,
        org_country_penetration.country_penetration,
        orgs_core.is_self_sign_up,
        coalesce(platform_tier_configs.platform_tier in (
            'org_based_free',
            'org_based_trial'
        ), false) as is_self_service,
        org_quarters.created_quarter,
        org_quarters.pursuit_started_quarter,
        org_quarters.contract_signed_quarter,
        org_quarters.first_order_quarter,
        orgs_core.id_to_md5_to_hex,
        orgs_core.host_agent_enabled,
        orgs_core.devices_with_hofy_agent_installed,
        orgs_core.rental_cancellation_discount,
        orgs_core.count_dse_completed_users,
        orgs_core.domain,
        orgs_core.byod_activation_fee_amount,
        orgs_core.byod_activation_fee_currency,
        orgs_core.byod_storage_fee_amount,
        orgs_core.byod_storage_fee_currency,
        orgs_per_seat_pricing.num_users_on_free_policy,
        orgs_per_seat_pricing.num_users_on_paid_policy,
        orgs_core.organization_id, --this is the deel organization id
        orgs_core.match_type,
        orgs_core.default_subsidiary_address,
        orgs_core.default_subsidiary_post_code,

        -- MDM Feature Statuses
        orgs_core.is_mdm_enabled,
        orgs_core.is_mdm_managed,
        orgs_core.is_platform_enabled,
        orgs_core.is_platform_managed,
        orgs_core.is_identity_enabled,
        orgs_core.is_identity_managed,

        -- MDM Feature Timestamps
        orgs_core.first_mdm_enabled_at,
        orgs_core.first_platform_enabled_at,
        orgs_core.first_identity_enabled_at,
        orgs_core.last_mdm_disabled_at,
        orgs_core.last_platform_disabled_at,
        orgs_core.last_identity_disabled_at
    from orgs_core
        left join orgs_core as partner_org
            on orgs_core.partner_organization_id = partner_org.hofy_organization_id
        left join hris_configs
            on orgs_core.hofy_organization_id = hris_configs.organization_id
        left join platform_tier_configs
            on orgs_core.hofy_organization_id = platform_tier_configs.organization_id
        left join penetration
            on orgs_core.hofy_organization_id = penetration.organization_id
        left join acquisition_channels
            on orgs_core.hofy_organization_id = acquisition_channels.organization_id
        left join size_segments
            on orgs_core.hofy_organization_id = size_segments.organization_id
        left join orgs_with_data_erasures
            on orgs_core.hofy_organization_id = orgs_with_data_erasures.organization_id
        left join orgs_with_asset_clearances
            on orgs_core.hofy_organization_id = orgs_with_asset_clearances.organization_id
        left join orgs_with_store_and_reuse
            on orgs_core.hofy_organization_id = orgs_with_store_and_reuse.organization_id
        left join org_country_counts
            on orgs_core.hofy_organization_id = org_country_counts.organization_id
        left join org_country_penetration
            on orgs_core.hofy_organization_id = org_country_penetration.organization_id
        left join allows_non_manager_orders
            on orgs_core.hofy_organization_id = allows_non_manager_orders.organization_id
        left join org_quarters
            on orgs_core.hofy_organization_id = org_quarters.organization_id
        left join org_email_domains
            on orgs_core.hofy_organization_id = org_email_domains.organization_id
        left join contract_settings
            on orgs_core.hofy_organization_id = contract_settings.organization_id
        left join orgs_per_seat_pricing
            on orgs_core.hofy_organization_id = orgs_per_seat_pricing.organization_id
)

select * from final
