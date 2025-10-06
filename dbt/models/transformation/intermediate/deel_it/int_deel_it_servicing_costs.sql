-- int_deel_it_servicing_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with rental_contracts as (

    select
        id,
        variant_id,
        product_category,
        price_amount,
        price_currency,
        procurement_amount,
        procurement_currency,
        created_date,
        rental_length
    from {{ ref('int_deel_it_rental_contracts') }}
    where is_margin_cogs_applicable

),

purchase_contracts as (

    select
        id,
        variant_id,
        product_category,
        price_amount,
        price_currency,
        procurement_amount,
        procurement_currency,
        pending_on as created_date
    from {{ ref('int_deel_it_purchase_contracts') }}

),

contract_items as (

    select
        id as rental_contract_id,
        null as purchase_contract_id,
        procurement_amount,
        procurement_currency,
        created_date
    from rental_contracts
    union distinct
    select
        null as rental_contract_id,
        id as purchase_contract_id,
        procurement_amount,
        procurement_currency,
        created_date
    from purchase_contracts

),

service_addons as (

    select
        id as contract_addon_id,
        addon_id,
        duration,
        rental_contract_id,
        purchase_contract_id,
        price_amount,
        price_currency
    from {{ ref('stg_deel_it_public__contract_addons') }}
    where addon_type = 'service'

),

addon_service_costs as (

    select
        addon_id,
        duration,
        lag(duration)
            over (
                partition by addon_id
                order by duration
            )
            as duration_lag,
        lead(duration)
            over (
                partition by addon_id
                order by duration
            )
            as duration_lead,
        service_cost_fixed_usd,
        service_cost_prc_of_purchase
    from {{ ref('stg_seeds__deel_it_addon_service_costs') }}

),

_service_service_costs as (

    select
        service_addons.contract_addon_id,
        service_addons.rental_contract_id,
        service_addons.purchase_contract_id,
        addon_service_costs.service_cost_fixed_usd,
        addon_service_costs.service_cost_prc_of_purchase,
        row_number() over (
            partition by service_addons.contract_addon_id
            order by addon_service_costs.duration asc
        ) as idx_duration_seq
    from service_addons
        inner join addon_service_costs
            on service_addons.addon_id = addon_service_costs.addon_id
            -- duration must be exact, in the bucket above or the bucket below. This means for each contract_addon we might get two records (above one val and below the next)
            and (
                service_addons.duration = addon_service_costs.duration
                or (
                    service_addons.duration > addon_service_costs.duration
                    and (
                        service_addons.duration < addon_service_costs.duration_lead
                        or addon_service_costs.duration_lead is null
                    )
                )
                or (
                    service_addons.duration < addon_service_costs.duration
                    and (
                        service_addons.duration > addon_service_costs.duration_lag
                        or addon_service_costs.duration_lag is null
                    )
                )

            )

),

service_service_costs as (

    select
        rental_contract_id,
        purchase_contract_id,
        service_cost_fixed_usd,
        service_cost_prc_of_purchase
    from _service_service_costs
    where idx_duration_seq = 1  -- In cases where the duration of the addon is less than a pricing entry, take the next lowest pricing entry by duration if exists, else take the bucket above

),

contract_items_with_service_addons as (

    select
        contract_items.rental_contract_id,
        contract_items.purchase_contract_id,
        contract_items.procurement_amount,
        contract_items.procurement_currency,
        contract_items.created_date,
        service_service_costs.service_cost_fixed_usd,
        service_service_costs.service_cost_prc_of_purchase,
        coalesce(rental_addons.contract_addon_id, purchase_addons.contract_addon_id) as contract_addon_id,
        coalesce(rental_addons.addon_id, purchase_addons.addon_id) as addon_id,
        coalesce(rental_addons.price_amount, purchase_addons.price_amount) as addon_price_amount,
        coalesce(rental_addons.price_currency, purchase_addons.price_currency) as addon_price_currency
    from contract_items
        left join service_addons as rental_addons
            on contract_items.rental_contract_id = rental_addons.rental_contract_id
        left join service_addons as purchase_addons
            on contract_items.purchase_contract_id = purchase_addons.purchase_contract_id
        left join service_service_costs
            on
                contract_items.rental_contract_id = service_service_costs.rental_contract_id
                or contract_items.purchase_contract_id = service_service_costs.purchase_contract_id
    where
        coalesce(rental_addons.addon_id, purchase_addons.addon_id) is not null
        and coalesce(rental_addons.price_amount, purchase_addons.price_amount) > 0

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

-- If a contract has a paid service addon then compute cost using simple lookup
unbundled_service_costs as (

    select
        'unbundled' as service_cost_type,
        contract_items_with_service_addons.contract_addon_id,
        contract_items_with_service_addons.rental_contract_id,
        contract_items_with_service_addons.purchase_contract_id,
        (
            contract_items_with_service_addons.service_cost_fixed_usd
            + (
                contract_items_with_service_addons.procurement_amount
                * fx_rates.rate
                * contract_items_with_service_addons.service_cost_prc_of_purchase
            )
        ) as service_cost
    from contract_items_with_service_addons
        inner join fx_rates
            on
                contract_items_with_service_addons.created_date = fx_rates.apply_on
                and contract_items_with_service_addons.procurement_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'USD'

),

failure_rates as (

    select
        product_category,
        rental_length,
        failure_rate
    from {{ ref('stg_seeds__deel_it_failure_rates') }}

),

failure_rates_with_costs as (

    select
        fr.product_category,
        fr.rental_length,
        fr.failure_rate,
        rl.repair_logistics,
        hw.hardware_support,
        tpf.tickets_per_fail,
        lf.loaner_frequency
    from failure_rates as fr
        left join {{ ref('stg_seeds__deel_it_repair_logistics') }} as rl
            on fr.product_category = rl.product_category
        left join {{ ref('stg_seeds__deel_it_hardware_support') }} as hw
            on fr.rental_length = hw.rental_length
        left join {{ ref('stg_seeds__deel_it_tickets_per_fail') }} as tpf
            on fr.product_category = tpf.product_category
        left join {{ ref('stg_seeds__deel_it_loaner_frequency') }} as lf
            on fr.product_category = lf.product_category

),

repair_logistics_costs as (

    select
        product_category,
        repair_logistics
    from {{ ref('stg_seeds__deel_it_repair_logistics') }}

),

tickets_per_fail_rates as (

    select
        product_category,
        tickets_per_fail
    from {{ ref('stg_seeds__deel_it_tickets_per_fail') }}

),

loaner_frequency_values as (

    select
        product_category,
        loaner_frequency
    from {{ ref('stg_seeds__deel_it_loaner_frequency') }}

),

bundled_service_costs as (

    select
        rental_contracts.id,
        'bundled' as service_cost_type,
        (
            (
                failure_rates_with_costs.failure_rate
                * failure_rates_with_costs.repair_logistics
            )
            + coalesce(failure_rates_with_costs.hardware_support, 0)
            + (
                failure_rates_with_costs.failure_rate
                * failure_rates_with_costs.tickets_per_fail
                * 32.76  -- From Ajay's GM spreadsheet
            )
            + (
                failure_rates_with_costs.failure_rate
                * failure_rates_with_costs.loaner_frequency
                * rental_contracts.procurement_amount
                * fx_rates.rate
            )

        ) as service_cost
    from rental_contracts
        inner join failure_rates_with_costs
            on
                rental_contracts.product_category = failure_rates_with_costs.product_category
                and rental_contracts.rental_length = failure_rates_with_costs.rental_length
        inner join repair_logistics_costs
            on rental_contracts.product_category = repair_logistics_costs.product_category
        inner join tickets_per_fail_rates
            on rental_contracts.product_category = tickets_per_fail_rates.product_category
        inner join loaner_frequency_values
            on rental_contracts.product_category = loaner_frequency_values.product_category
        inner join fx_rates
            on
                rental_contracts.created_date = fx_rates.apply_on
                and rental_contracts.procurement_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'USD'

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'contract_items.rental_contract_id',
            'contract_items.purchase_contract_id',
            'contract_addon_id'
        ]) }} as unique_key,
        contract_items.rental_contract_id,
        contract_items.purchase_contract_id,
        unbundled_service_costs.contract_addon_id,
        coalesce(
            unbundled_service_costs.service_cost_type,
            bundled_service_costs.service_cost_type
        ) as service_cost_type,
        coalesce(
            unbundled_service_costs.service_cost,
            bundled_service_costs.service_cost,
            0
        ) as service_cost_usd
    from contract_items
        left join unbundled_service_costs
            on
                contract_items.rental_contract_id = unbundled_service_costs.rental_contract_id
                or contract_items.purchase_contract_id = unbundled_service_costs.purchase_contract_id
        left join bundled_service_costs
            on contract_items.rental_contract_id = bundled_service_costs.id
    group by all

)

select * from final
