-- int_deel_it_equipment_tcv

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contract_union as (

    select
        cast(invoice_entry_id as string) as invoice_entry_id,
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        cast(contract_addon_id as string) as contract_addon_id,
        reporting_type,
        reporting_date,
        organization_id,
        organization_name,
        quantity,
        price_amount,
        tcv,
        null as tcv_discount,
        price_currency,
        exchange_rate_date,
        exchange_rate_from_local_currency_to_gbp,
        gbp_tcv,
        country,
        country_name,
        region,
        is_core,
        billing_entity_id,
        billing_entity_name,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        'invoiced' as payment_schema,
        initial_term
    from {{ ref('int_deel_it_invoiced_tcv_equipment') }}
    union all
    select
        cast(invoice_entry_id as string) as invoice_entry_id,
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        cast(contract_addon_id as string) as contract_addon_id,
        reporting_type,
        reporting_date,
        organization_id,
        organization_name,
        quantity,
        price_amount,
        tcv,
        tcv_discount,
        price_currency,
        exchange_rate_date,
        exchange_rate_from_local_currency_to_gbp,
        gbp_tcv,
        country,
        country_name,
        region,
        is_core,
        billing_entity_id,
        billing_entity_name,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        payment_schema,
        initial_term
    from {{ ref('int_deel_it_original_rental_contracts_tcv') }}
    union all
    select
        cast(invoice_entry_id as string) as invoice_entry_id,
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        cast(contract_addon_id as string) as contract_addon_id,
        reporting_type,
        reporting_date,
        organization_id,
        organization_name,
        quantity,
        price_amount,
        tcv,
        null as tcv_discount,
        price_currency,
        exchange_rate_date,
        exchange_rate_from_local_currency_to_gbp,
        gbp_tcv,
        country,
        country_name,
        region,
        is_core,
        billing_entity_id,
        billing_entity_name,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        payment_schema,
        initial_term
    from {{ ref('int_deel_it_rental_contracts_lost_revenue') }}
    union all
    select
        cast(invoice_entry_id as string) as invoice_entry_id,
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        cast(contract_addon_id as string) as contract_addon_id,
        reporting_type,
        reporting_date,
        organization_id,
        organization_name,
        quantity,
        price_amount,
        tcv,
        tcv_discount,
        price_currency,
        exchange_rate_date,
        exchange_rate_from_local_currency_to_gbp,
        gbp_tcv,
        country,
        country_name,
        region,
        is_core,
        billing_entity_id,
        billing_entity_name,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        payment_schema,
        initial_term
    from {{ ref('int_deel_it_purchase_contracts_tcv') }}
    union all
    select
        cast(invoice_entry_id as string) as invoice_entry_id,
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        cast(contract_addon_id as string) as contract_addon_id,
        reporting_type,
        reporting_date,
        organization_id,
        organization_name,
        quantity,
        price_amount,
        tcv,
        tcv_discount,
        price_currency,
        exchange_rate_date,
        exchange_rate_from_local_currency_to_gbp,
        gbp_tcv,
        country,
        country_name,
        region,
        is_core,
        billing_entity_id,
        billing_entity_name,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        payment_schema,
        initial_term
    from {{ ref('int_deel_it_contract_addons_tcv') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

quarters as (

    select
        date_day,
        date_month,
        hofy_quarter_start_date,
        hofy_quarter_name,
        hofy_quarter_reverse_age_sequence
    from {{ ref('int_deel_it_calender') }}

),

cohorts as (

    select distinct
        organization_id,
        cohort_start_date,
        cohort_name,
        is_deel
    from {{ ref('int_deel_it_cohorts') }}

),

billing_entities as (

    select
        id,
        billing_entity_region,
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region
    from {{ ref('int_deel_it_billing_entities') }}

),

contracts as (

    select
        id,
        bundle_type
    from {{ ref('int_deel_it_contracts') }}

),

attainment_multipliers as (

    select
        reporting_type,
        attainment_multiplier
    from {{ ref('stg_seeds__deel_it_attainment_multipliers') }}

),

attainment_billing_uplifts as (

    select
        payment_schema,
        initial_term,
        attainment_billing_uplift
    from {{ ref('stg_seeds__deel_it_attainment_billing_uplifts') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'contract_union.invoice_entry_id',
            'contract_union.contract_id',
            'contract_union.rental_contract_id',
            'contract_union.purchase_contract_id',
            'contract_union.contract_addon_id',
            'contract_union.reporting_type',
            'contract_union.reporting_date'
        ]) }} as unique_key,
        contract_union.invoice_entry_id,
        contract_union.contract_id,
        contract_union.rental_contract_id,
        contract_union.purchase_contract_id,
        contract_union.contract_addon_id,
        contract_union.reporting_type,
        contract_union.reporting_date,
        quarters.date_month as reporting_month,
        quarters.hofy_quarter_start_date as reporting_quarter,
        quarters.hofy_quarter_reverse_age_sequence as reporting_quarter_reverse_age,
        contract_union.organization_id,
        contract_union.organization_name,
        cohorts.cohort_start_date,
        cohorts.cohort_name,
        cohorts.is_deel,
        contract_union.payment_schema,
        contract_union.quantity,
        contract_union.tcv,
        contract_union.price_currency,
        contract_union.exchange_rate_date,
        contract_union.exchange_rate_date as fx_rate_date,
        fx_rates_to_gbp.rate as fx_rate_to_gbp,
        fx_rates_to_usd.rate as fx_rate_to_usd,
        fx_rates_to_eur.rate as fx_rate_to_eur,
        -- Convert TCV to GBP using exchange rate
        round(
            (
                fx_rates_to_gbp.rate
                * contract_union.tcv
            ),
            2
        ) as tcv_gbp,
        -- Convert TCV to USD using exchange rate
        round(
            (
                fx_rates_to_usd.rate
                * contract_union.tcv
            ),
            2
        ) as tcv_usd,
        -- Convert TCV to EUR using exchange rate
        round(
            (
                fx_rates_to_eur.rate
                * contract_union.tcv
            ),
            2
        ) as tcv_eur,
        round(
            (
                fx_rates_to_gbp.rate
                * contract_union.tcv_discount
            ),
            2
        ) as tcv_discount_gbp,
        round(
            (
                fx_rates_to_usd.rate
                * contract_union.tcv_discount
            ),
            2
        ) as tcv_discount_usd,
        round(
            (
                fx_rates_to_eur.rate
                * contract_union.tcv_discount
            ),
            2
        ) as tcv_discount_eur,
        contract_union.gbp_tcv,  -- legacy
        contract_union.tcv * fx_rates_to_usd.rate as usd_tcv,  -- legacy
        contract_union.country as end_user_country_code,
        contract_union.country_name as end_user_country_name,
        contract_union.region as end_user_region,
        contract_union.is_core as end_user_is_core_region,
        contract_union.billing_entity_id,
        contract_union.billing_entity_name,
        billing_entities.billing_entity_region,
        billing_entities.billing_entity_country_name,
        billing_entities.billing_entity_default_country_name,
        billing_entities.billing_entity_default_country_region,
        contract_union.hofy_subsidiary_id,
        contract_union.hofy_subsidiary_name,
        contracts.bundle_type,
        round(
            coalesce(attainment_multipliers.attainment_multiplier, 1)
            *
            (case
                when (contracts.bundle_type = 'bundled' and contract_union.reporting_type = 'rental')
                    then 1.333333
                else 1
            end),
            2
        ) as attainment_multiplier,
        coalesce(attainment_billing_uplifts.attainment_billing_uplift, 0) as attainment_billing_uplift,
        round(
            (
                fx_rates_to_gbp.rate
                * contract_union.tcv
                * coalesce(attainment_multipliers.attainment_multiplier, 1)
                * case when
                    (contracts.bundle_type = 'bundled' and contract_union.reporting_type = 'rental')
                    then 1.333333
                else 1 end
                * (1 + coalesce(attainment_billing_uplifts.attainment_billing_uplift, 0))
            ),
            2
        ) as attainment_gbp,
        round(
            (
                fx_rates_to_usd.rate
                * contract_union.tcv
                * coalesce(attainment_multipliers.attainment_multiplier, 1)
                * case when
                    (contracts.bundle_type = 'bundled' and contract_union.reporting_type = 'rental')
                    then 1.333333
                else 1 end
                * (1 + coalesce(attainment_billing_uplifts.attainment_billing_uplift, 0))
            ),
            2
        ) as attainment_usd
    from contract_union
        inner join fx_rates as fx_rates_to_gbp
            on
                contract_union.exchange_rate_date = fx_rates_to_gbp.apply_on
                and contract_union.price_currency = fx_rates_to_gbp.from_currency
                and fx_rates_to_gbp.to_currency = 'GBP'
        inner join fx_rates as fx_rates_to_usd
            on
                contract_union.exchange_rate_date = fx_rates_to_usd.apply_on
                and contract_union.price_currency = fx_rates_to_usd.from_currency
                and fx_rates_to_usd.to_currency = 'USD'
        inner join fx_rates as fx_rates_to_eur
            on
                contract_union.exchange_rate_date = fx_rates_to_eur.apply_on
                and contract_union.price_currency = fx_rates_to_eur.from_currency
                and fx_rates_to_eur.to_currency = 'EUR'
        inner join cohorts
            on contract_union.organization_id = cohorts.organization_id
        inner join quarters
            on contract_union.reporting_date = quarters.date_day
        left join billing_entities
            on contract_union.billing_entity_id = billing_entities.id
        left join contracts
            on contract_union.contract_id = contracts.id
        left join attainment_multipliers
            on contract_union.reporting_type = attainment_multipliers.reporting_type
        left join attainment_billing_uplifts
            on
                contract_union.payment_schema = attainment_billing_uplifts.payment_schema
                and contract_union.initial_term = attainment_billing_uplifts.initial_term

)

select *
from final
