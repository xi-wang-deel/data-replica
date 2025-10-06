-- stg_hofy_s3__organizations

/*

NOTE ON HOFY ORGANIZATION_INT_ID
For Deel IT orgs that don't exist in the deel core platform we need to generate
an integer organization_id to be used in downstream joins (as the DBT models
use numeric(38,0) organization_id values as the main joining field). For Deel
IT organizations there no longer is a concept of a unique integer ID so we need
to create one here. We do so by:

- Taking a repeatable hash of the org_uuid yielding a 12 digit integer
- Ensuring it is positive and greater than the max feasible Deel customer
organization count - currently at 160,000 so we start at 100,000,000

This should yield a consistent over time id for each Deel IT customer. There
is the possibility of hash collision here which we check for with a uniqueness
test on the organization_id field.
*/

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'dim_organizations') }}

),

final as (

    select

        -- ids
        "cognism_id" as cognism_id,
        "deel_uuid" as deel_organization_uuid,
        "default_subsidiary_id" as default_subsidiary_id,
        "hofy_organization_id" as hofy_organization_id,
        100000000 + abs(hash("hofy_organization_id")) as hofy_organization_int_id,
        "hofy_salesforce_account_id" as hofy_salesforce_account_id,
        "id_deprecated" as id_deprecated,
        "id_to_md5_to_hex" as id_to_md5_to_hex,
        "partner_organization_id" as partner_organization_id,
        "referral_partner_account_id" as referral_partner_account_id,

        -- strings
        "account_executive_owner" as account_executive_owner,
        "account_website_domain" as account_website_domain,
        "byod_activation_fee_currency" as byod_activation_fee_currency,
        "byod_storage_fee_currency" as byod_storage_fee_currency,
        "company_size_segment" as company_size_segment,
        "company_size_segment_simple" as company_size_segment_simple,
        "credit_limit_currency" as credit_limit_currency,
        "currency" as currency,
        "customer_acquisition_channel_l1" as customer_acquisition_channel_l1,
        "customer_starting_terms_type" as customer_starting_terms_type,
        "customer_success_owner" as customer_success_owner,
        "deel_customer_type" as deel_customer_type,
        "default_contract_end_option_accessories" as default_contract_end_option_accessories,
        "default_contract_end_option_devices" as default_contract_end_option_devices,
        "default_contract_extend_option_accessories" as default_contract_extend_option_accessories,
        "default_contract_extend_option_devices" as default_contract_extend_option_devices,
        "default_payment_type" as default_payment_type,
        "default_subsidiary_country" as default_subsidiary_country,
        "default_subsidiary_country_code" as default_subsidiary_country_code,
        "default_subsidiary_name" as default_subsidiary_name,
        "default_subsidiary_registered_company_number" as default_subsidiary_registered_company_number,
        "device_acquisition_type" as device_acquisition_type,
        "device_rental_payment_schema" as device_rental_payment_schema,
        "device_service_bundle_name" as device_service_bundle_name,
        "device_service_payment_schema" as device_service_payment_schema,
        "device_warranty_payment_schema" as device_warranty_payment_schema,
        "domain" as domain,
        "first_terms_and_conditions_name" as first_terms_and_conditions_name,
        "hofy_account_owner" as hofy_account_owner,
        "hofy_opportunity_owner" as hofy_opportunity_owner,
        "hofy_sales_territory" as hofy_sales_territory,
        "hris_platform" as hris_platform,
        "industry_l1" as industry_l1,
        "industry_l1_source" as industry_l1_source,
        "laptop_config_fee_currency" as laptop_config_fee_currency,
        "latest_terms_and_conditions_name" as latest_terms_and_conditions_name,
        "mdm_fee_currency" as mdm_fee_currency,
        "onboarding_specialist_owner" as onboarding_specialist_owner,
        "organization_name" as organization_name,
        "organization_type" as organization_type,
        "partner_organization_name" as partner_organization_name,
        "platform_tier" as platform_tier,
        "referral_partner_organization_name" as referral_partner_organization_name,
        "salesforce_account_classification" as salesforce_account_classification,
        "status" as status,
        "user_email_domain" as user_email_domain,

        -- numerics
        "byod_activation_fee_amount" as byod_activation_fee_amount,
        "byod_storage_fee_amount" as byod_storage_fee_amount,
        "company_headcount_salesforce" as company_headcount_salesforce,
        "count_all_contracts" as count_all_contracts,
        "count_all_users" as count_all_users,
        "count_contract_countries" as count_contract_countries,
        "count_contract_regions" as count_contract_regions,
        "count_devices_over_platform_tier_limit" as count_devices_over_platform_tier_limit,
        "count_dse_completed_users" as count_dse_completed_users,
        "count_equipped_users" as count_equipped_users,
        "count_laptop_equipped_users" as count_laptop_equipped_users,
        "count_managers" as count_managers,
        "count_managers_logged_in" as count_managers_logged_in,
        "count_managers_logged_in_more_then_once" as count_managers_logged_in_more_then_once,
        "count_users_first_three_months" as count_users_first_three_months,
        "country_penetration" as country_penetration,
        "credit_limit_amount" as credit_limit_amount,
        "days_pursuit_to_first_order" as days_pursuit_to_first_order,
        "days_pursuit_to_signed" as days_pursuit_to_signed,
        "days_signed_to_first_order" as days_signed_to_first_order,
        "days_since_onboarded" as days_since_onboarded,
        "device_rental_term" as device_rental_term,
        "device_service_length" as device_service_length,
        "device_tracked_limit" as device_tracked_limit,
        "devices_requiring_config" as devices_requiring_config,
        "devices_with_hofy_agent_installed" as devices_with_hofy_agent_installed,
        "employees_on_hofy" as employees_on_hofy,
        "final_deal_target_amount_gbp" as final_deal_target_amount_gbp,
        "first_90_days_pct_of_target" as first_90_days_pct_of_target,
        "laptop_config_fee_amount" as laptop_config_fee_amount,
        "mdm_count" as mdm_count,
        "mdm_fee_amount" as mdm_fee_amount,
        "number_of_assets" as number_of_assets,
        "number_of_assets_uploaded" as number_of_assets_uploaded,
        "number_of_devices" as number_of_devices,
        "number_of_devices_added_last_6m" as number_of_devices_added_last_6m,
        "number_of_devices_uploaded" as number_of_devices_uploaded,
        "org__laptop_config__tcv_first_90days_gbp" as org__laptop_config__tcv_first_90days_gbp,
        "org__mdm__tcv_first_90days_gbp" as org__mdm__tcv_first_90days_gbp,
        "org__store_and_reuse__tcv_first_90days_gbp" as org__store_and_reuse__tcv_first_90days_gbp,
        "org_tcv_all_time_gbp" as org_tcv_all_time_gbp,
        "org_tcv_all_time_usd" as org_tcv_all_time_usd,
        "org_tcv_first_30days_gbp" as org_tcv_first_30days_gbp,
        "org_tcv_first_56days_gbp" as org_tcv_first_56days_gbp,
        "org_tcv_first_56days_usd" as org_tcv_first_56days_usd,
        "org_tcv_first_7days_gbp" as org_tcv_first_7days_gbp,
        "org_tcv_first_90days_gbp" as org_tcv_first_90days_gbp,
        "pct_employees_on_hofy" as pct_employees_on_hofy,
        "rental_cancellation_discount" as rental_cancellation_discount,
        "tcv_gbp_per_user_equipped" as tcv_gbp_per_user_equipped,
        "num_users_on_free_policy" as num_users_on_free_policy,
        "num_users_on_paid_policy" as num_users_on_paid_policy,

        -- booleans
        "auto_approval_enabled" as auto_approval_enabled,
        "device_has_extended_service" as device_has_extended_service,
        "device_has_extended_warranty" as device_has_extended_warranty,
        "device_service_has_loaner" as device_service_has_loaner,
        "has_device_config_requirements" as has_device_config_requirements,
        "has_enabled_hris" as has_enabled_hris,
        "has_non_manager_orders" as has_non_manager_orders,
        "has_salesforce_account" as has_salesforce_account,
        "has_uploaded_own_assets" as has_uploaded_own_assets,
        "has_used_asset_clearance" as has_used_asset_clearance,
        "has_used_data_erasure" as has_used_data_erasure,
        "has_used_rentals" as has_used_rentals,
        "has_used_store_and_reuse" as has_used_store_and_reuse,
        "host_agent_enabled" as host_agent_enabled,
        "is_currently_inactive" as is_currently_inactive,
        "is_deel" as is_deel,
        "is_revenue_generating" as is_revenue_generating,
        "is_self_service" as is_self_service,
        "is_self_sign_up" as is_self_sign_up,
        "manager_only_organization" as manager_only_organization,
        "mdm_enabled" as mdm_enabled,
        "org_has_duplicate_salesforce_accounts" as org_has_duplicate_salesforce_accounts,
        "service_desk_enabled" as service_desk_enabled,
        "welcome_packs_enabled" as welcome_packs_enabled,
        "is_deel_it_ready" as is_deel_it_ready,

        -- dates
        "cohort_start_date" as cohort_start_date,
        "contract_signed_date" as contract_signed_date,
        "contract_signed_quarter" as contract_signed_quarter,
        "created_date" as created_date,
        "created_quarter" as created_quarter,
        "customer_since" as customer_since,
        "first_order_date" as first_order_date,
        "first_order_quarter" as first_order_quarter,
        "handover_date" as handover_date,
        "opportunity_close_date" as opportunity_close_date,
        "pursuit_started_date" as pursuit_started_date,
        "pursuit_started_quarter" as pursuit_started_quarter,
        "deel_last_updated_at" as deel_last_updated_at,

        -- timestamps
        "created_at" as created_at

    from source

)

select * from final
