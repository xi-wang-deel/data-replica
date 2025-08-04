-- int_deel_it_bookings

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_equipment_tcv as (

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
        billing_entity_id,
        'booked' as tcv_source_type,
        organization_id,
        organization_name,
        cohort_start_date,
        cohort_name,
        is_deel,
        payment_schema,
        tcv,
        price_currency as currency,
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
    from {{ ref('int_deel_it_equipment_tcv') }}

),

equipment_tcv as (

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
        invoice_entry_id,
        contract_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        case
            when reporting_type in (
                'rental',
                'service',
                'warranty'
            ) then 'Recurring'
            when reporting_type in (
                'assembled_delivery',
                'custom_shipping',
                'custom_sourcing',
                'end_of_contract_purchase',
                'express_shipping',
                'laptop_config',
                'other',
                'packaging',
                'purchase',
                'redistribution_fee',
                'repair',
                'replacement',
                'single_item_fee',
                'store_and_reuse_customer_owned_fee',
                'store_and_reuse_customer_owned_storage_fee',
                'store_and_reuse_fee',
                'shipping',
                'certified_data_erasure'
            ) then 'One Off'
            when reporting_type in (
                'cancellation',
                'early_rental_end',
                'credit_note'
            ) then 'Cancellation'
            else 'Unmapped'
        end as recurring_vs_one_off,
        case
            when reporting_type in (
                'purchase',
                'rental',
                'end_of_contract_purchase'
            ) then 'Equipment'
            when reporting_type in (
                'service',
                'warranty',
                'laptop_config',
                'assembled_delivery',
                'redistribution_fee',
                'custom_shipping',
                'custom_sourcing',
                'express_shipping',
                'other',
                'packaging',
                'single_item_fee',
                'store_and_reuse_fee',
                'shipping',
                'certified_data_erasure',
                'replacement',
                'repair'
            ) then 'Services'
            when reporting_type in (
                'store_and_reuse_customer_owned_fee',
                'store_and_reuse_customer_owned_storage_fee'
            ) then 'Platform'
            when reporting_type in (
                'early_rental_end',
                'cancellation',
                'credit_note'
            ) then 'Cancellation'
            else 'Unmapped'
        end as product_type,
        bundle_type,
        attainment_multiplier,
        attainment_billing_uplift,
        attainment_gbp,
        attainment_usd
    from raw_equipment_tcv

),

raw_services_tcv as (

    select
        reporting_date,
        reporting_month,
        reporting_quarter,
        reporting_quarter_reverse_age,
        reporting_type,
        'xx' as end_user_country_code,
        'Global' as end_user_country_name,
        'Global' as end_user_region,
        billing_entity_region,
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region,
        'invoiced' as tcv_source_type,
        invoice_entry_type,
        organization_id,
        organization_name,
        cohort_start_date,
        cohort_name,
        is_deel,
        payment_schema,
        tcv,
        price_currency as currency,
        tcv_gbp,
        tcv_usd,
        tcv_eur,
        null as tcv_discount_gbp,
        null as tcv_discount_usd,
        null as tcv_discount_eur,
        fx_rate_date,
        fx_rate_to_gbp,
        fx_rate_to_usd,
        fx_rate_to_eur,
        invoice_entry_id,
        null as contract_id,
        null as rental_contract_id,
        null as purchase_contract_id,
        null as contract_addon_id,
        '' as bundle_type,
        attainment_multiplier,
        null as attainment_billing_uplift,
        attainment_gbp,
        attainment_usd
    from {{ ref('int_deel_it_services_tcv') }}

),

services_tcv as (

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
        invoice_entry_id,
        contract_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        case
            when invoice_entry_type in (
                'saas',
                'mdm',
                'it_seat'
            ) then 'Recurring'
            when invoice_entry_type in (
                'non_hofy_device_charge',
                'shipping',
                'store_and_reuse_fee'
            ) then 'One Off'
            else 'Unmapped'
        end as recurring_vs_one_off,
        case
            when invoice_entry_type in (
                'saas',
                'mdm'
            ) then 'Platform'
            when invoice_entry_type in (
                'non_hofy_device_charge',
                'shipping',
                'store_and_reuse_fee'
            ) then 'Services'
            else 'Unmapped'
        end as product_type,
        bundle_type,
        attainment_multiplier,
        attainment_billing_uplift,
        attainment_gbp,
        attainment_usd
    from raw_services_tcv

),

bookings as (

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
    from equipment_tcv
    union all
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
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        cast(contract_addon_id as string) as contract_addon_id,
        bundle_type,
        attainment_multiplier,
        attainment_billing_uplift,
        attainment_gbp,
        attainment_usd
    from services_tcv

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'organization_id',
            'reporting_date',
            'invoice_entry_id',
            'rental_contract_id',
            'purchase_contract_id',
            'contract_addon_id',
            'reporting_type'
        ]) }} as unique_key,
        *
    from bookings

)

select *
from final
