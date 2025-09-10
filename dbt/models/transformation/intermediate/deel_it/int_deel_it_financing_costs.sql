-- int_deel_it_financing_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with financing_cost_uplifts as (

    select
        lower(payment_type) as payment_schema,
        rental_length,
        financing_cost_uplift
    from {{ ref('stg_seeds__deel_it_financing_cost_uplifts') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

tcv as (

    select
        tcv.reporting_date,
        tcv.rental_contract_id,
        tcv.tcv * fx_rates.rate as tcv_usd
    from {{ ref('int_deel_it_equipment_tcv') }} as tcv
        inner join fx_rates
            on
                tcv.reporting_date = fx_rates.apply_on
                and tcv.price_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'USD'
    where tcv.reporting_type = 'rental'

),

rental_contracts as (

    select
        id,
        variant_id,
        rental_length,
        country_multiplier,
        contract_type,
        payment_schema
    from {{ ref('stg_deel_it_public__rental_contracts') }}
    where status != 'cancelled'

),

final as (

    select
        tcv.rental_contract_id,
        financing_cost_uplifts.financing_cost_uplift * tcv.tcv_usd as financing_cost_usd
    from tcv
        inner join rental_contracts
            on tcv.rental_contract_id = rental_contracts.id
        inner join financing_cost_uplifts
            on
                rental_contracts.payment_schema = financing_cost_uplifts.payment_schema
                and rental_contracts.rental_length = financing_cost_uplifts.rental_length

)

select * from final
