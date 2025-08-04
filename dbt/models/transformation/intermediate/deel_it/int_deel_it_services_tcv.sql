-- int_deel_it_services_tcv

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate as fx_rate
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

organizations as (

    select
        id as organization_id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

attainment_multipliers as (

    select
        reporting_type,
        attainment_multiplier
    from {{ ref('stg_seeds__deel_it_attainment_multipliers') }}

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

tcv as (

    select
        id as invoice_entry_id,
        invoice_entry_type,
        invoice_time,
        organization_id,
        billing_entity_id,
        quantity,
        price_amount,
        price_currency,
        case
            when invoice_entry_type in ('mdm', 'saas') then 'invoiced'
            else 'invoiced'
        end as payment_schema
    from {{ ref('stg_deel_it_public__invoice_entries') }}
    where
        invoice_entry_type in (
            'mdm',
            'saas',
            'non_hofy_device_charge',
            'shipping',
            'store_and_reuse_fee'
        )

),

final as (

    select
        tcv.invoice_entry_id,
        tcv.invoice_entry_type,
        tcv.invoice_entry_type as reporting_type,
        billing_entities.billing_entity_region,
        billing_entities.billing_entity_country_name,
        billing_entities.billing_entity_default_country_name,
        billing_entities.billing_entity_default_country_region,
        tcv.invoice_time,
        cast(tcv.invoice_time as date) as reporting_date,
        quarters.date_month as reporting_month,
        quarters.hofy_quarter_start_date as reporting_quarter,
        quarters.hofy_quarter_reverse_age_sequence as reporting_quarter_reverse_age,
        tcv.organization_id,
        organizations.organization_name,
        cohorts.cohort_start_date,
        cohorts.cohort_name,
        cohorts.is_deel,
        tcv.quantity,
        tcv.price_amount,
        tcv.price_currency,
        tcv.payment_schema,
        tcv.invoice_time as fx_rate_date,
        round(
            (
                tcv.price_amount
                * tcv.quantity
            ),
            2
        ) as tcv,
        fx_rates_to_gbp.fx_rate as fx_rate_to_gbp,
        round(
            (
                fx_rates_to_gbp.fx_rate
                * tcv.price_amount
                * tcv.quantity
            ),
            2
        ) as tcv_gbp,
        fx_rates_to_usd.fx_rate as fx_rate_to_usd,
        round(
            (
                fx_rates_to_usd.fx_rate
                * tcv.price_amount
                * tcv.quantity
            ),
            2
        ) as tcv_usd,
        fx_rates_to_eur.fx_rate as fx_rate_to_eur,
        round(
            (
                fx_rates_to_eur.fx_rate
                * tcv.price_amount
                * tcv.quantity
            ),
            2
        ) as tcv_eur,
        coalesce(attainment_multipliers.attainment_multiplier, 1) as attainment_multiplier,
        round(
            (
                fx_rates_to_gbp.fx_rate
                * tcv.price_amount
                * tcv.quantity
                * coalesce(attainment_multipliers.attainment_multiplier, 1)
            ),
            2
        ) as attainment_gbp,
        round(
            (
                fx_rates_to_usd.fx_rate
                * tcv.price_amount
                * tcv.quantity
                * coalesce(attainment_multipliers.attainment_multiplier, 1)
            ),
            2
        ) as attainment_usd
    from tcv
        inner join fx_rates as fx_rates_to_usd
            on
                tcv.invoice_time = fx_rates_to_usd.apply_on
                and tcv.price_currency = fx_rates_to_usd.from_currency
                and fx_rates_to_usd.to_currency = 'USD'
        inner join fx_rates as fx_rates_to_gbp
            on
                tcv.invoice_time = fx_rates_to_gbp.apply_on
                and tcv.price_currency = fx_rates_to_gbp.from_currency
                and fx_rates_to_gbp.to_currency = 'GBP'
        inner join fx_rates as fx_rates_to_eur
            on
                tcv.invoice_time = fx_rates_to_eur.apply_on
                and tcv.price_currency = fx_rates_to_eur.from_currency
                and fx_rates_to_eur.to_currency = 'EUR'
        left join organizations
            on tcv.organization_id = organizations.organization_id
        left join billing_entities
            on tcv.billing_entity_id = billing_entities.id
        left join cohorts
            on tcv.organization_id = cohorts.organization_id
        left join quarters
            on tcv.invoice_time = quarters.date_day
        left join attainment_multipliers
            on tcv.invoice_entry_type = attainment_multipliers.reporting_type

)

select *
from final
