-- int_deel_it_misc_equipment_costs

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

tcv as (

    select
        invoice_entries.id as invoice_entry_id,
        invoice_entries.rental_contract_id,
        invoice_entries.purchase_contract_id,
        invoice_entries.contract_addon_id,
        invoice_entries.invoice_entry_type,
        invoice_entries.invoice_time,
        invoice_entries.end_user_country_code,
        invoice_entries.contract_id,
        invoice_entries.price_amount,
        invoice_entries.price_currency,
        invoice_entries.quantity,
        invoice_entries.price_amount * invoice_entries.quantity * fx_rates.fx_rate as tcv_usd
    from {{ ref('int_deel_it_invoice_entries') }} as invoice_entries -- also ok since these are all non-deferred and one-time charges —i.e. single row and no dupes
        inner join fx_rates
            on
                invoice_entries.invoice_time = fx_rates.apply_on
                and invoice_entries.price_currency = fx_rates.from_currency
    where
        invoice_entries.invoice_entry_type in (
            'other',
            'custom_sourcing',
            'shipping',
            'express_shipping',
            'custom_shipping',
            'store_and_reuse',
            'redistribution_fee',
            'repair',
            'replacement'
        )

),

transfer_costs as (

    select
        country_code,
        transfer_cost_usd
    from {{ ref('stg_seeds__deel_it_transfer_costs') }}

),

cogs as (

    select
        tcv.contract_id,
        tcv.invoice_entry_id,
        tcv.invoice_entry_type,
        case
            when tcv.invoice_entry_type = 'other'
                then tcv.tcv_usd * 0.5
            when tcv.invoice_entry_type = 'custom_sourcing'
                then tcv.tcv_usd * 0.5
            when tcv.invoice_entry_type = 'express_shipping'
                then tcv.tcv_usd * 1.0
            when tcv.invoice_entry_type = 'custom_shipping'
                then transfer_costs.transfer_cost_usd
            when tcv.invoice_entry_type = 'redistribution_fee'
                then 25.81
            when tcv.invoice_entry_type = 'repair'
                then tcv.tcv_usd * 1.0
            when tcv.invoice_entry_type = 'replacement'
                then tcv.tcv_usd * 1.0
        end as cogs_usd
    from tcv
        left join transfer_costs
            on tcv.end_user_country_code = transfer_costs.country_code

),

{% set invoice_entry_types = [
    'other',
    'custom_sourcing',
    'express_shipping',
    'custom_shipping',
    'redistribution_fee',
    'repair',
    'replacement'
] %}

pivot_table as (

    select
        contract_id,
        invoice_entry_id,
        -- Generate surrogate key for testing when contract_id is null
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'invoice_entry_id']) }} as unique_key,
        {{ dbt_utils.pivot(
            'invoice_entry_type',
            invoice_entry_types,
            agg='sum',
            then_value='cogs_usd',
            suffix='_cost_usd'
        ) }}
    from cogs
    group by
        contract_id,
        invoice_entry_id

),

final as (

    select
        contract_id,
        invoice_entry_id,
        unique_key,
        "other_cost_usd" as other_cost_usd,
        "custom_sourcing_cost_usd" as custom_sourcing_cost_usd,
        "express_shipping_cost_usd" as express_shipping_cost_usd,
        "custom_shipping_cost_usd" as custom_shipping_cost_usd,
        "redistribution_fee_cost_usd" as redistribution_fee_cost_usd,
        "repair_cost_usd" as repair_cost_usd,
        "replacement_cost_usd" as replacement_cost_usd
    from pivot_table

)

select * from final
