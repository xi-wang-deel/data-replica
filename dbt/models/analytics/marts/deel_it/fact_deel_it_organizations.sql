-- fact_deel_it_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with raw_orgs as (

    select
        id,
        deel_uuid,
        is_deel_it_ready,
        deel_last_updated_at,
        id_deprecated,
        created_at,
        created_date,
        partner_organization_id,
        organization_name,
        organization_type,
        status,
        customer_since,
        cohort_start_date,
        currency,
        mdm_enabled,
        mdm_count,
        mdm_fee_amount,
        mdm_fee_currency,
        device_config_required,
        laptop_config_fee_amount,
        laptop_config_fee_currency,
        credit_limit_amount,
        credit_limit_currency,
        welcome_packs_enabled,
        service_desk_enabled,
        count_all_contracts,
        count_managers,
        count_managers_logged_in,
        count_managers_logged_in_more_then_once,
        count_all_users,
        count_users_first_three_months,
        count_equipped_users,
        tcv_gbp_per_user_equipped,
        org_tcv_all_time_usd,
        org_tcv_all_time_gbp,
        org_tcv_first_56days_usd,
        org_tcv_first_7days_gbp,
        org_tcv_first_30days_gbp,
        org_tcv_first_56days_gbp,
        org_tcv_first_90days_gbp,
        org__mdm__tcv_first_90days_gbp,
        org__laptop_config__tcv_first_90days_gbp,
        org__store_and_reuse__tcv_first_90days_gbp,
        final_deal_target_amount_gbp,
        first_90_days_pct_of_target,
        first_order_date,
        handover_date,
        default_payment_type,
        hofy_opportunity_owner,
        deel_customer_type,
        is_deel,
        referral_partner_account_id,
        referral_partner_organization_name,
        is_currently_inactive,
        pursuit_started_date,
        contract_signed_date,
        opportunity_close_date,
        number_of_assets,
        number_of_devices,
        number_of_devices_added_last_6m,
        number_of_assets_uploaded,
        number_of_devices_uploaded,
        customer_starting_terms_type,
        device_acquisition_type,
        device_rental_term,
        device_rental_payment_schema,
        device_service_bundle_name,
        device_service_length,
        device_service_has_loaner,
        device_service_payment_schema,
        device_has_extended_warranty,
        device_warranty_payment_schema,
        first_terms_and_conditions_name,
        latest_terms_and_conditions_name,
        count_laptop_equipped_users,
        is_self_sign_up,
        id_to_md5_to_hex,
        host_agent_enabled,
        devices_with_hofy_agent_installed,
        rental_cancellation_discount,
        count_dse_completed_users,
        domain,
        byod_activation_fee_amount,
        byod_activation_fee_currency,
        byod_storage_fee_amount,
        byod_storage_fee_currency
    from {{ ref('int_deel_it_organizations') }}

),

salesforce_accounts as (

    select
        organization_id,
        id as salesforce_account_id,
        account_owner_name as hofy_account_owner,
        territory as hofy_sales_territory,
        domain as account_website_domain,
        cognism_id,
        company_headcount_salesforce,
        days_since_onboarded,
        idx_org_linked_reverse_seq,
        classification as salesforce_account_classification,
        industry_l1,
        industry_l1_source,
        onboarding_specialist_owner,
        customer_success_owner,
        account_executive_owner
    from {{ ref('int_deel_it_accounts') }}
    where is_customer and not is_deleted

),

org_email_domains as (

    select
        organization_id,
        email_domain
    from {{ ref('int_deel_it_organization_user_email_domain') }}

),

org_has_duplicate_accounts as (

    select
        organization_id,
        coalesce(count(*) > 1, false) as org_has_duplicate_salesforce_accounts
    from salesforce_accounts
    group by organization_id

),

billing_entities as (

    select
        organization_id,
        billing_address_id,
        id as default_subsidiary_id,
        billing_entity_name as default_subsidiary_name,
        registered_company_number as default_subsidiary_registered_company_number
    from {{ ref('stg_deel_it_public__billing_entities') }}
    where is_default
    qualify row_number() over (partition by organization_id order by created_at desc) = 1
    -- let's keep this for now since this basically gets the latest default billing entity per org. 
    -- that said, we should note that can be more than one billing entity per org, but the need for it to be able to see that is so far, limited

),

addresses as (

    select
        id,
        country
    from {{ ref('stg_deel_it_public__addresses') }}

),

org_to_country as (

    select
        organization_id,
        country_code
    from {{ ref('int_deel_it_organization_to_country') }}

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
        raw_orgs.id as hofy_organization_id,
        100000000 + abs(hash(raw_orgs.id)) as hofy_organization_int_id,
        raw_orgs.deel_uuid as deel_organization_uuid,
        raw_orgs.is_deel_it_ready,
        raw_orgs.deel_last_updated_at,
        raw_orgs.id_deprecated,
        raw_orgs.created_at,
        raw_orgs.created_date,
        raw_orgs.organization_name,
        raw_orgs.organization_type,
        raw_orgs.status,
        acquisition_channels.customer_acquisition_channel_l1,
        raw_orgs.customer_since,
        raw_orgs.cohort_start_date,
        platform_tier_configs.platform_tier,
        raw_orgs.customer_starting_terms_type,
        raw_orgs.partner_organization_id,
        partner_org.organization_name as partner_organization_name,
        billing_entities.default_subsidiary_id,
        billing_entities.default_subsidiary_name,
        billing_entities.default_subsidiary_registered_company_number,
        addresses.country as default_subsidiary_country,
        org_to_country.country_code as default_subsidiary_country_code,
        salesforce_accounts.salesforce_account_id is not null as has_salesforce_account,
        salesforce_accounts.salesforce_account_id as hofy_salesforce_account_id,
        salesforce_accounts.hofy_account_owner,
        salesforce_accounts.onboarding_specialist_owner,
        salesforce_accounts.customer_success_owner,
        salesforce_accounts.account_executive_owner,
        raw_orgs.hofy_opportunity_owner,
        salesforce_accounts.hofy_sales_territory,
        salesforce_accounts.account_website_domain,
        salesforce_accounts.cognism_id,
        org_email_domains.email_domain as user_email_domain,
        size_segments.company_size_segment,
        size_segments.company_size_segment as company_size_segment_simple,
        salesforce_accounts.days_since_onboarded,
        salesforce_accounts.salesforce_account_classification,
        salesforce_accounts.industry_l1,
        salesforce_accounts.industry_l1_source,
        hris_configs.platform as hris_platform,
        penetration.active_employees as company_headcount_salesforce,
        penetration.employees_on_hofy,
        penetration.frac_penetration as pct_employees_on_hofy,
        raw_orgs.currency,
        raw_orgs.mdm_enabled,
        raw_orgs.mdm_count,
        raw_orgs.mdm_fee_amount,
        raw_orgs.mdm_fee_currency,
        case
            when
                raw_orgs.device_config_required is null
                or raw_orgs.device_config_required = '{}'
                or raw_orgs.device_config_required = '""'
                then false
            else array_size(strtok_to_array(trim(raw_orgs.device_config_required, '{}'), ',')) > 0
        end as has_device_config_requirements,
        case
            when
                raw_orgs.device_config_required is null
                or raw_orgs.device_config_required = '{}'
                or raw_orgs.device_config_required = '""'
                then array_construct()
            else strtok_to_array(trim(raw_orgs.device_config_required, '{}'), ',')
        end as devices_requiring_config,
        raw_orgs.laptop_config_fee_amount,
        raw_orgs.laptop_config_fee_currency,
        raw_orgs.credit_limit_amount,
        raw_orgs.credit_limit_currency,
        raw_orgs.count_all_contracts,
        raw_orgs.count_managers,
        raw_orgs.count_managers_logged_in,
        raw_orgs.count_managers_logged_in_more_then_once,
        raw_orgs.count_all_users,
        raw_orgs.count_users_first_three_months,
        raw_orgs.count_equipped_users,
        raw_orgs.tcv_gbp_per_user_equipped,
        raw_orgs.org_tcv_all_time_usd,
        raw_orgs.org_tcv_all_time_gbp,
        raw_orgs.org_tcv_first_56days_usd,
        raw_orgs.org_tcv_first_7days_gbp,
        raw_orgs.org_tcv_first_30days_gbp,
        raw_orgs.org_tcv_first_56days_gbp,
        raw_orgs.org_tcv_first_90days_gbp,
        raw_orgs.org__mdm__tcv_first_90days_gbp,
        raw_orgs.org__laptop_config__tcv_first_90days_gbp,
        raw_orgs.org__store_and_reuse__tcv_first_90days_gbp,
        raw_orgs.final_deal_target_amount_gbp,
        raw_orgs.first_90_days_pct_of_target,
        platform_tier_configs.auto_approval_enabled,
        raw_orgs.welcome_packs_enabled,
        platform_tier_configs.manager_only_organization_enabled as manager_only_organization,
        raw_orgs.service_desk_enabled,
        org_has_duplicate_accounts.org_has_duplicate_salesforce_accounts,
        raw_orgs.first_order_date,
        raw_orgs.handover_date,
        raw_orgs.default_payment_type,
        raw_orgs.deel_customer_type,
        raw_orgs.is_deel,
        raw_orgs.referral_partner_account_id,
        raw_orgs.referral_partner_organization_name,
        raw_orgs.is_currently_inactive,
        raw_orgs.pursuit_started_date,
        raw_orgs.contract_signed_date,
        raw_orgs.opportunity_close_date,
        datediff(
            day,
            raw_orgs.pursuit_started_date,
            raw_orgs.contract_signed_date
        ) as days_pursuit_to_signed,
        datediff(
            day,
            raw_orgs.pursuit_started_date,
            raw_orgs.first_order_date
        ) as days_pursuit_to_first_order,
        datediff(
            day,
            raw_orgs.contract_signed_date,
            raw_orgs.first_order_date
        ) as days_signed_to_first_order,
        raw_orgs.number_of_assets,
        platform_tier_configs.device_tracked_limit,
        greatest(
            0,
            (
                raw_orgs.number_of_assets
                - platform_tier_configs.device_tracked_limit
            )
        ) as count_devices_over_platform_tier_limit,
        raw_orgs.number_of_devices,
        raw_orgs.number_of_devices_added_last_6m,
        raw_orgs.number_of_assets_uploaded,
        raw_orgs.number_of_devices_uploaded,
        raw_orgs.device_acquisition_type,
        raw_orgs.device_rental_term,
        raw_orgs.device_rental_payment_schema,
        raw_orgs.device_service_bundle_name,
        raw_orgs.device_service_length,
        raw_orgs.device_service_has_loaner,
        raw_orgs.device_service_payment_schema,
        raw_orgs.device_has_extended_warranty,
        raw_orgs.device_warranty_payment_schema,
        raw_orgs.first_terms_and_conditions_name,
        raw_orgs.latest_terms_and_conditions_name,
        contract_settings.default_contract_extend_option_devices,
        contract_settings.default_contract_end_option_devices,
        contract_settings.default_contract_extend_option_accessories,
        contract_settings.default_contract_end_option_accessories,
        raw_orgs.count_laptop_equipped_users,
        raw_orgs.device_acquisition_type = 'purchase' as has_used_rentals,
        coalesce(
            raw_orgs.device_acquisition_type = 'purchase'
            and raw_orgs.device_service_length > 12,
            false
        ) as device_has_extended_service,
        coalesce(orgs_with_data_erasures.has_used_data_erasure, false) as has_used_data_erasure,
        coalesce(orgs_with_asset_clearances.has_used_asset_clearance, false) as has_used_asset_clearance,
        coalesce(orgs_with_store_and_reuse.has_used_store_and_reuse, false) as has_used_store_and_reuse,
        coalesce(allows_non_manager_orders.has_non_manager_orders, false) as has_non_manager_orders,
        coalesce(hris_configs.platform is not null, false) as has_enabled_hris,
        coalesce(raw_orgs.number_of_assets_uploaded > 0, false) as has_uploaded_own_assets,
        org_country_counts.count_contract_regions,
        org_country_counts.count_contract_countries,
        org_country_penetration.country_penetration,
        raw_orgs.is_self_sign_up,
        coalesce(platform_tier_configs.platform_tier in (
            'org_based_free',
            'org_based_trial'
        ), false) as is_self_service,
        org_quarters.created_quarter,
        org_quarters.pursuit_started_quarter,
        org_quarters.contract_signed_quarter,
        org_quarters.first_order_quarter,
        raw_orgs.id_to_md5_to_hex,
        raw_orgs.host_agent_enabled,
        raw_orgs.devices_with_hofy_agent_installed,
        raw_orgs.rental_cancellation_discount,
        raw_orgs.count_dse_completed_users,
        raw_orgs.domain,
        raw_orgs.byod_activation_fee_amount,
        raw_orgs.byod_activation_fee_currency,
        raw_orgs.byod_storage_fee_amount,
        raw_orgs.byod_storage_fee_currency,
        orgs_per_seat_pricing.num_users_on_free_policy,
        orgs_per_seat_pricing.num_users_on_paid_policy
    from raw_orgs
        left join raw_orgs as partner_org
            on raw_orgs.partner_organization_id = partner_org.id
        left join billing_entities
            on raw_orgs.id = billing_entities.organization_id
        left join addresses
            on billing_entities.billing_address_id = addresses.id
        left join hris_configs
            on raw_orgs.id = hris_configs.organization_id
        left join platform_tier_configs
            on raw_orgs.id = platform_tier_configs.organization_id
        left join salesforce_accounts
            on
                raw_orgs.id = salesforce_accounts.organization_id
                and salesforce_accounts.idx_org_linked_reverse_seq = 1
        left join org_has_duplicate_accounts
            on raw_orgs.id = org_has_duplicate_accounts.organization_id
        left join penetration
            on raw_orgs.id = penetration.organization_id
        left join acquisition_channels
            on raw_orgs.id = acquisition_channels.organization_id
        left join size_segments
            on raw_orgs.id = size_segments.organization_id
        left join orgs_with_data_erasures
            on raw_orgs.id = orgs_with_data_erasures.organization_id
        left join orgs_with_asset_clearances
            on raw_orgs.id = orgs_with_asset_clearances.organization_id
        left join orgs_with_store_and_reuse
            on raw_orgs.id = orgs_with_store_and_reuse.organization_id
        left join org_to_country
            on raw_orgs.id = org_to_country.organization_id
        left join org_country_counts
            on raw_orgs.id = org_country_counts.organization_id
        left join org_country_penetration
            on raw_orgs.id = org_country_penetration.organization_id
        left join allows_non_manager_orders
            on raw_orgs.id = allows_non_manager_orders.organization_id
        left join org_quarters
            on raw_orgs.id = org_quarters.organization_id
        left join org_email_domains
            on raw_orgs.id = org_email_domains.organization_id
        left join contract_settings
            on raw_orgs.id = contract_settings.organization_id
        left join orgs_per_seat_pricing
            on raw_orgs.id = orgs_per_seat_pricing.organization_id
)

select * from final
