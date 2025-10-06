-- int_deel_it_misc_service_costs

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
        rate as fx_rate
    from {{ ref('int_deel_it_fx_spine') }}
    where to_currency = 'USD'

),

final as (

    select
        invoice_entries.id as invoice_entry_id,
        (
            invoice_entries.price_amount
            * invoice_entries.quantity
            * 0.5
            * fx_rates.fx_rate
        ) as non_hofy_device_charge_cost_usd
    from {{ ref('stg_deel_it_public__invoice_entries') }} as invoice_entries
        inner join fx_rates
            on
                invoice_entries.invoice_time = fx_rates.apply_on
                and invoice_entries.price_currency = fx_rates.from_currency
    where
        invoice_entries.invoice_entry_type in (
            'non_hofy_device_charge'
        )

)

select * from final
