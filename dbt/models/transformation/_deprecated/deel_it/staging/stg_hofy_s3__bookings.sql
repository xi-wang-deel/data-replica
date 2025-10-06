-- stg_hofy_s3__bookings.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_bookings') }}

),

renamed as (

    select
        "account_executive_owner" as account_executive_owner,
        "attainment_billing_uplift" as attainment_billing_uplift,
        "attainment_multiplier" as attainment_multiplier,
        "attainment_usd" as attainment_usd,
        "billing_entity_country_name" as billing_entity_country_name,
        "billing_entity_default_country_name" as billing_entity_default_country_name,
        "billing_entity_default_country_region" as billing_entity_default_country_region,
        "billing_entity_region" as billing_entity_region,
        "bundle_type" as bundle_type,
        "cohort_name" as cohort_name,
        "cohort_start_date" as cohort_start_date,
        "company_size_segment" as company_size_segment,
        "contract_addon_id" as contract_addon_id,
        "contract_id" as contract_id,
        "currency" as currency,
        "customer_acquisition_channel_l1" as customer_acquisition_channel_l1,
        "customer_success_owner" as customer_success_owner,
        "deel_customer_type" as deel_customer_type,
        "end_user_country_code" as end_user_country_code,
        "end_user_country_name" as end_user_country_name,
        "end_user_region" as end_user_region,
        "first_order_date" as first_order_date,
        "fx_rate_date" as fx_rate_date,
        "fx_rate_to_usd" as fx_rate_to_usd,
        "handover_date" as handover_date,
        "hofy_account_owner" as hofy_account_owner,
        "hofy_opportunity_owner" as hofy_opportunity_owner,
        "hofy_sales_territory" as hofy_sales_territory,
        "industry_l1" as industry_l1,
        "industry_l1_top_20" as industry_l1_top_20,
        "initial_term" as initial_term,
        "invoice_entry_id" as invoice_entry_id,
        "is_deel" as is_deel,
        "is_shipment_from_hofy_warehouse" as is_shipment_from_hofy_warehouse,
        "is_shipment_from_main_hofy_warehouse" as is_shipment_from_main_hofy_warehouse,
        "is_shipment_warehouse_in_core_country" as is_shipment_warehouse_in_core_country,
        "is_within_org_first_3_months" as is_within_org_first_3_months,
        "new_or_expansion_tcv" as new_or_expansion_tcv,
        "onboarding_specialist_owner" as onboarding_specialist_owner,
        "org_decile_all_time" as org_decile_all_time,
        "org_decile_monthly" as org_decile_monthly,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "partner_organization_id" as partner_organization_id,
        "payment_schema" as payment_schema,
        "product_type" as product_type,
        "purchase_contract_id" as purchase_contract_id,
        "recurring_vs_one_off" as recurring_vs_one_off,
        "rental_contract_id" as rental_contract_id,
        "reporting_date"::date as reporting_date,
        "reporting_month"::date as reporting_month,
        "reporting_quarter"::date as reporting_quarter,
        "reporting_quarter_reverse_age" as reporting_quarter_reverse_age,
        "reporting_type" as reporting_type,
        "salesforce_account_id" as salesforce_account_id,
        "shipment_type" as shipment_type,
        "shipment_warehouse_country_name" as shipment_warehouse_country_name,
        "shipment_warehouse_country_region" as shipment_warehouse_country_region,
        "shipment_warehouse_name" as shipment_warehouse_name,
        "shipment_warehouse_type" as shipment_warehouse_type,
        "supplier_name" as supplier_name,
        "tcv" as tcv,
        "tcv_discount_usd" as tcv_discount_usd,
        "tcv_source_type" as tcv_source_type,
        "tcv_usd" as tcv_usd
    from source

),

final as (

    select
        {{
            dbt_utils.generate_surrogate_key([
                'reporting_date',
                'reporting_type',
                'organization_id',
                'contract_id',
                'rental_contract_id',
                'contract_addon_id',
                'invoice_entry_id'
            ])
        }} as unique_key,
        *
    from renamed

)

select * from final
