-- int_deel_it_contract_addons_tcv

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contract_addons as (

    select
        id,
        created_date,
        contract_id,
        rental_contract_id,
        purchase_contract_id,
        addon_type,
        billing_start_date,
        billing_end_date,
        organization_id,
        organization_name,
        duration,
        initial_duration as initial_term,
        payment_schema,
        monthly_price_amount as price_amount,
        price_currency,
        total_contract_initial_value_amount as tcv,
        country_code,
        country_name,
        region,
        is_core,
        billing_entity_id,
        billing_entity_name,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        custom_discount_value_amount
    from {{ ref('int_deel_it_contract_addons') }}
    where status != 'cancelled'

),

fx_rate as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

final as (

    select
        null as invoice_entry_id,
        contract_addons.contract_id,
        contract_addons.rental_contract_id,
        contract_addons.purchase_contract_id,
        contract_addons.id as contract_addon_id,
        contract_addons.addon_type as reporting_type,
        contract_addons.created_date as reporting_date,
        contract_addons.billing_start_date,
        contract_addons.billing_end_date,
        contract_addons.organization_id,
        contract_addons.organization_name,
        contract_addons.payment_schema,
        contract_addons.initial_term as quantity,
        contract_addons.price_amount,
        contract_addons.tcv,
        contract_addons.price_currency,
        coalesce(fx_rate_to_gbp.apply_on, contract_addons.created_date) as exchange_rate_date,
        coalesce(fx_rate_to_gbp.rate, 1) as exchange_rate_from_local_currency_to_gbp,
        coalesce(fx_rate_to_usd.rate, 1) as exchange_rate_from_local_currency_to_usd,
        round(
            (
                coalesce(fx_rate_to_gbp.rate, 1)
                * contract_addons.tcv
            ),
            2
        ) as gbp_tcv,
        contract_addons.country_code as country,
        contract_addons.country_name,
        contract_addons.region,
        contract_addons.is_core,
        contract_addons.billing_entity_id,
        contract_addons.billing_entity_name,
        contract_addons.hofy_subsidiary_id,
        contract_addons.hofy_subsidiary_name,
        contract_addons.initial_term,
        contract_addons.custom_discount_value_amount as tcv_discount
    from contract_addons
        left join fx_rate as fx_rate_to_gbp
            on
                contract_addons.created_date = fx_rate_to_gbp.apply_on
                and contract_addons.price_currency = fx_rate_to_gbp.from_currency
                and fx_rate_to_gbp.to_currency = 'GBP'
        left join fx_rate as fx_rate_to_usd
            on
                contract_addons.created_date = fx_rate_to_usd.apply_on
                and contract_addons.price_currency = fx_rate_to_usd.from_currency
                and fx_rate_to_usd.to_currency = 'USD'

)

select *
from final
