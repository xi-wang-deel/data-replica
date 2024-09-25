-- fact_deel_it_bookings.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "deel_it",
    tags = ["daily", "hofy"],
) }}

with deel_it_account_owners as (

    select
        accounts.hofy_organization_id,
        users.name as hofy_account_owner
    from {{ ref('stg_salesforce_deel__accounts') }} as accounts
        left join {{ ref('stg_salesforce_deel__users') }} as users
            on accounts.account_owner_id = users.user_id

),

bookings as (

    select
        {{
            dbt_utils.star(
                from=ref('stg_hofy_s3__bookings'),
                except=['hofy_account_owner']
            )
        }},
        coalesce(
            bookings.hofy_account_owner,
            deel_it_account_owners.hofy_account_owner
        ) as hofy_account_owner
    from {{ ref('stg_hofy_s3__bookings') }} as bookings
        left join deel_it_account_owners
            on bookings.organization_id = deel_it_account_owners.hofy_organization_id

),

final as (

    select

        -- ids
        unique_key,
        contract_addon_id,
        contract_id,
        invoice_entry_id,
        organization_id,
        partner_organization_id,
        purchase_contract_id,
        rental_contract_id,
        salesforce_account_id,

        -- strings
        account_executive_owner,
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region,
        billing_entity_region,
        bundle_type,
        cohort_name,
        company_size_segment,
        customer_acquisition_channel_l1,
        customer_success_owner,
        deel_customer_type,
        end_user_country_code,
        end_user_country_name,
        end_user_region,
        hofy_account_owner,
        hofy_opportunity_owner,
        hofy_sales_territory,
        industry_l1,
        industry_l1_top_20,
        new_or_expansion_tcv,
        onboarding_specialist_owner,
        organization_name,
        payment_schema,
        product_type,
        recurring_vs_one_off,
        reporting_type,
        shipment_type,
        shipment_warehouse_country_name,
        shipment_warehouse_country_region,
        shipment_warehouse_name,
        shipment_warehouse_type,
        supplier_name,
        tcv_source_type,

        -- numerics
        attainment_billing_uplift,
        attainment_multiplier,
        attainment_usd,
        currency,
        fx_rate_to_usd,
        initial_term,
        org_decile_all_time,
        org_decile_monthly,
        reporting_quarter_reverse_age,
        tcv,
        tcv_discount_usd,
        tcv_usd,

        -- booleans
        is_deel,
        is_shipment_from_hofy_warehouse,
        is_shipment_from_main_hofy_warehouse,
        is_shipment_warehouse_in_core_country,
        is_within_org_first_3_months,

        -- dates
        cohort_start_date,
        first_order_date,
        fx_rate_date,
        handover_date,
        reporting_date,
        reporting_month,
        reporting_quarter

    from bookings

)

select * from final
