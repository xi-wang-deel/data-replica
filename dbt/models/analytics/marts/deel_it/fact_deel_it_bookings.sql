-- fact_deel_it_bookings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with raw_bookings as (

    select
        reporting_date,
        reporting_month,
        reporting_quarter,
        reporting_quarter_reverse_age,
        reporting_type,
        end_user_country_code,
        end_user_country_name,
        end_user_region,
        billing_entity_region,
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region,
        tcv_source_type,
        organization_id,
        organization_name,
        cohort_start_date,
        cohort_name,
        is_deel,
        payment_schema,
        tcv,
        currency,
        tcv_gbp,
        tcv_usd,
        tcv_eur,
        tcv_discount_gbp,
        tcv_discount_usd,
        tcv_discount_eur,
        fx_rate_date,
        fx_rate_to_gbp,
        fx_rate_to_usd,
        fx_rate_to_eur,
        recurring_vs_one_off,
        product_type,
        invoice_entry_id,
        contract_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        bundle_type,
        attainment_multiplier,
        attainment_billing_uplift,
        attainment_gbp,
        attainment_usd
    from {{ ref('int_deel_it_bookings') }}

),

organizations as (

    select
        id,
        partner_organization_id,
        first_order_date,
        first_order_plus_3_months,
        handover_date,
        deel_customer_type,
        contract_signed_date
    from {{ ref('int_deel_it_organizations') }}

),

salesforce_accounts as (

    select
        organization_id,
        id as salesforce_account_id,
        account_owner_name as hofy_account_owner,
        onboarding_specialist_owner,
        customer_success_owner,
        account_executive_owner,
        territory as hofy_sales_territory,
        company_size_segment,
        days_since_onboarded,
        idx_org_linked_reverse_seq,
        industry_l1
    from {{ ref('int_deel_it_accounts') }}
    where is_customer and not is_deleted

),

organization_opportunity_owner as (
    select
        organization_id,
        hofy_opportunity_owner
    from {{ ref('int_deel_it_organization_new_customer_opportunities') }}
),

acquisition_channels as (

    select
        organization_id,
        customer_acquisition_channel_l1
    from {{ ref('int_deel_it_organizations_acquisition_channel') }}

),

contracts as (

    select
        id,
        shipment_type,
        shipment_warehouse_name,
        shipment_warehouse_country_name,
        shipment_warehouse_country_region,
        is_shipment_warehouse_in_core_country,
        is_shipment_from_hofy_warehouse,
        is_shipment_from_main_hofy_warehouse,
        shipment_warehouse_type,
        initial_term
    from {{ ref('fact_deel_it_contracts') }}

),

suppliers as (

    select
        contract_id,
        supplier_name
    from {{ ref('int_deel_it_contract_to_main_item_supplier') }}

),

top_20_industries as (

    select industry_l1
    from {{ ref('int_deel_it_industry_top_20_by_tcv') }}

),

org_deciles as (

    select
        organization_id,
        date_month,
        org_decile_all_time,
        org_decile_monthly
    from {{ ref('int_deel_it_org_deciles_by_booked_tcv') }}

),

bookings as (

    select
        raw_bookings.reporting_date,
        raw_bookings.reporting_month,
        raw_bookings.reporting_quarter,
        raw_bookings.reporting_quarter_reverse_age,
        raw_bookings.reporting_type,
        raw_bookings.end_user_country_code,
        raw_bookings.end_user_country_name,
        raw_bookings.end_user_region,
        raw_bookings.billing_entity_region,
        raw_bookings.billing_entity_country_name,
        raw_bookings.billing_entity_default_country_name,
        raw_bookings.billing_entity_default_country_region,
        raw_bookings.tcv_source_type,
        salesforce_accounts.salesforce_account_id,
        raw_bookings.organization_id,
        raw_bookings.organization_name,
        org_deciles.org_decile_all_time,
        org_deciles.org_decile_monthly,
        organizations.first_order_date,
        organizations.handover_date,
        organizations.contract_signed_date,
        coalesce(
            acquisition_channels.customer_acquisition_channel_l1,
            'Not in Salesforce'
        ) as customer_acquisition_channel_l1,
        raw_bookings.cohort_start_date,
        raw_bookings.cohort_name,
        raw_bookings.is_deel,
        raw_bookings.payment_schema,
        raw_bookings.tcv,
        raw_bookings.currency,
        raw_bookings.tcv_gbp,
        raw_bookings.tcv_usd,
        raw_bookings.tcv_eur,
        raw_bookings.tcv_discount_gbp,
        raw_bookings.tcv_discount_usd,
        raw_bookings.tcv_discount_eur,
        raw_bookings.fx_rate_date,
        raw_bookings.fx_rate_to_gbp,
        raw_bookings.fx_rate_to_usd,
        raw_bookings.fx_rate_to_eur,
        raw_bookings.recurring_vs_one_off,
        raw_bookings.product_type,
        raw_bookings.invoice_entry_id,
        raw_bookings.contract_id,
        raw_bookings.rental_contract_id,
        raw_bookings.purchase_contract_id,
        raw_bookings.contract_addon_id,
        raw_bookings.bundle_type,
        suppliers.supplier_name,
        contracts.shipment_type,
        contracts.shipment_warehouse_name,
        contracts.shipment_warehouse_country_name,
        contracts.shipment_warehouse_country_region,
        contracts.is_shipment_warehouse_in_core_country,
        contracts.is_shipment_from_hofy_warehouse,
        contracts.is_shipment_from_main_hofy_warehouse,
        coalesce(contracts.shipment_warehouse_type, 'No Shipment') as shipment_warehouse_type,
        coalesce(raw_bookings.reporting_date < organizations.first_order_plus_3_months, false) as is_within_org_first_3_months,
        case
            when raw_bookings.reporting_date >= '2024-05-01' -- changed account ownership from this date
                then
                    case
                        when raw_bookings.reporting_date < organizations.first_order_plus_3_months
                            then 'New TCV'
                        else 'Expansion TCV'
                    end
            when raw_bookings.reporting_date <= organizations.handover_date
                then 'New TCV'
            else 'Expansion TCV'
        end as new_or_expansion_tcv,
        salesforce_accounts.hofy_account_owner,
        organization_opportunity_owner.hofy_opportunity_owner,
        salesforce_accounts.hofy_sales_territory,
        salesforce_accounts.company_size_segment,
        salesforce_accounts.industry_l1,
        case
            when
                salesforce_accounts.industry_l1 in (
                    select top_20_industries.industry_l1
                    from top_20_industries
                )
                then salesforce_accounts.industry_l1
            else 'Other'
        end as industry_l1_top_20,
        raw_bookings.attainment_multiplier,
        raw_bookings.attainment_billing_uplift,
        raw_bookings.attainment_gbp,
        raw_bookings.attainment_usd,
        contracts.initial_term,
        organizations.partner_organization_id,
        organizations.deel_customer_type,
        salesforce_accounts.onboarding_specialist_owner,
        salesforce_accounts.customer_success_owner,
        salesforce_accounts.account_executive_owner
    from raw_bookings
        left join acquisition_channels
            on raw_bookings.organization_id = acquisition_channels.organization_id
        left join organizations
            on raw_bookings.organization_id = organizations.id
        left join contracts
            on raw_bookings.contract_id = contracts.id
        left join suppliers
            on raw_bookings.contract_id = suppliers.contract_id
        left join salesforce_accounts
            on
                raw_bookings.organization_id = salesforce_accounts.organization_id
                and salesforce_accounts.idx_org_linked_reverse_seq = 1
        left join organization_opportunity_owner
            on raw_bookings.organization_id = organization_opportunity_owner.organization_id
        left join org_deciles
            on
                raw_bookings.organization_id = org_deciles.organization_id
                and date_trunc('month', raw_bookings.reporting_date) = org_deciles.date_month
    where raw_bookings.organization_id not in (
        select stg_seeds__deel_it_excluded_organizations.organization_id from {{ ref('stg_seeds__deel_it_excluded_organizations') }}
    )

),

deel_it_account_owners as (

    select
        accounts.hofy_organization_id,
        users.name as hofy_account_owner
    from {{ ref('stg_salesforce_deel__accounts') }} as accounts
        left join {{ ref('stg_salesforce_deel__users') }} as users
            on accounts.account_owner_id = users.user_id

),

bookings_with_account_owner as (

    select
        {{
        dbt_utils.generate_surrogate_key([
            'bookings.reporting_date',
            'bookings.reporting_type',
            'bookings.organization_id',
            'bookings.contract_id',
            'bookings.rental_contract_id',
            'bookings.contract_addon_id',
            'bookings.invoice_entry_id'
        ])
        }} as unique_key,
        bookings.* exclude (hofy_account_owner),
        coalesce(
            bookings.hofy_account_owner,
            deel_it_account_owners.hofy_account_owner
        ) as hofy_account_owner
    from bookings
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
        tcv_gbp,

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

    from bookings_with_account_owner

)

select * from final
