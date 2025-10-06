-- int_deel_it_warranty_costs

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
        contract_id,
        variant_id,
        product_category,
        procurement_amount,
        procurement_currency,
        country_multiplier,
        created_date,
        rental_length
    from {{ ref('int_deel_it_rental_contracts') }}
    where is_margin_cogs_applicable

),

purchase_contracts as (

    select
        id,
        contract_id,
        variant_id,
        product_category,
        procurement_amount,
        procurement_currency,
        country_multiplier,
        pending_on as purchased_on
    from {{ ref('int_deel_it_purchase_contracts') }}

),

warranty_addons as (

    select
        id,
        addon_id,
        duration,
        rental_contract_id,
        purchase_contract_id,
        price_amount,
        price_currency
    from {{ ref('stg_deel_it_public__contract_addons') }}
    where addon_type = 'warranty'

),

warranty_periods as (

    select
        product_category,
        warranty_months
    from {{ ref('stg_seeds__deel_it_warranty_periods') }}

),

are_devices as (

    select
        product_category,
        is_device
    from {{ ref('stg_deel_it_public__product_category_hierarchy') }}

),

warranty_failure_severity as (

    select
        are_devices.product_category,
        severity.warranty_failure_severity
    from {{ ref('stg_seeds__deel_it_warranty_failure_severity') }} as severity
        inner join are_devices
            on severity.is_device = are_devices.is_device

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

_warranty_service_costs as (

    select
        warranty_addons.id,
        warranty_addons.rental_contract_id,
        warranty_addons.purchase_contract_id,
        addon_service_costs.service_cost_fixed_usd,
        addon_service_costs.service_cost_prc_of_purchase,
        row_number() over (
            partition by warranty_addons.id
            order by addon_service_costs.duration asc
        ) as idx_duration_seq
    from warranty_addons
        inner join addon_service_costs
            on warranty_addons.addon_id = addon_service_costs.addon_id
            -- duration must be exact, in the bucket above or the bucket below. This means for each contract_addon we might get two records (above one val and below the next)
            and (
                warranty_addons.duration = addon_service_costs.duration
                or (
                    warranty_addons.duration > addon_service_costs.duration
                    and (
                        warranty_addons.duration < addon_service_costs.duration_lead
                        or addon_service_costs.duration_lead is null
                    )
                )
                or (
                    warranty_addons.duration < addon_service_costs.duration
                    and (
                        warranty_addons.duration > addon_service_costs.duration_lag
                        or addon_service_costs.duration_lag is null
                    )
                )

            )

),

warranty_service_costs as (

    select
        rental_contract_id,
        purchase_contract_id,
        service_cost_fixed_usd,
        service_cost_prc_of_purchase
    from _warranty_service_costs
    where idx_duration_seq = 1  -- In cases where the duration of the addon is less than a pricing entry, take the next lowest pricing entry by duration if exists, else take the bucket above

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

failure_rates as (

    select
        product_category,
        rental_length,
        failure_rate
    from {{ ref('stg_seeds__deel_it_failure_rates') }}

),

rental_warranties as (

    select
        rental_contracts.contract_id,
        rental_contracts.id as rental_contract_id,
        null as purchase_contract_id,
        rental_contracts.procurement_amount,
        rental_contracts.country_multiplier,
        warranty_addons.price_amount as warranty_price,
        warranty_service_costs.service_cost_prc_of_purchase,
        fx_rates.rate as fx_rate_to_usd,
        rental_contracts.rental_length,
        warranty_periods.warranty_months,
        warranty_failure_severity.warranty_failure_severity,
        failure_rates.failure_rate
    from rental_contracts
        left join warranty_addons
            on rental_contracts.id = warranty_addons.rental_contract_id
        left join warranty_periods
            on rental_contracts.product_category = warranty_periods.product_category
        left join warranty_failure_severity
            on rental_contracts.product_category = warranty_failure_severity.product_category
        left join failure_rates
            on
                rental_contracts.product_category = failure_rates.product_category
                and rental_contracts.rental_length = failure_rates.rental_length
        left join warranty_service_costs
            on rental_contracts.id = warranty_service_costs.rental_contract_id
        left join fx_rates
            on
                rental_contracts.created_date = fx_rates.apply_on
                and rental_contracts.procurement_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'USD'

),

purchase_warranties as (

    select
        purchase_contracts.contract_id,
        null as rental_contract_id,
        purchase_contracts.id as purchase_contract_id,
        purchase_contracts.procurement_amount,
        purchase_contracts.country_multiplier,
        warranty_addons.price_amount as warranty_price,
        warranty_service_costs.service_cost_prc_of_purchase,
        fx_rates.rate as fx_rate_to_usd,
        null as rental_length,
        warranty_periods.warranty_months,
        warranty_failure_severity.warranty_failure_severity,
        null as failure_rate
    from purchase_contracts
        left join warranty_addons
            on purchase_contracts.id = warranty_addons.purchase_contract_id
        left join warranty_periods
            on purchase_contracts.product_category = warranty_periods.product_category
        left join warranty_failure_severity
            on purchase_contracts.product_category = warranty_failure_severity.product_category
        left join warranty_service_costs
            on purchase_contracts.id = warranty_service_costs.rental_contract_id
        left join fx_rates
            on
                purchase_contracts.purchased_on = fx_rates.apply_on
                and purchase_contracts.procurement_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'USD'

),

contract_warranties as (

    select
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        procurement_amount,
        country_multiplier,
        warranty_price,
        service_cost_prc_of_purchase,
        fx_rate_to_usd,
        rental_length,
        warranty_months,
        warranty_failure_severity,
        failure_rate
    from rental_warranties
    union all
    select
        cast(contract_id as string) as contract_id,
        cast(rental_contract_id as string) as rental_contract_id,
        cast(purchase_contract_id as string) as purchase_contract_id,
        procurement_amount,
        country_multiplier,
        warranty_price,
        service_cost_prc_of_purchase,
        fx_rate_to_usd,
        rental_length,
        warranty_months,
        warranty_failure_severity,
        failure_rate
    from purchase_warranties

),

calc_contract_warranty_costs as (

    select
        contract_id,
        rental_contract_id,
        purchase_contract_id,
        procurement_amount,
        country_multiplier,
        warranty_price,
        service_cost_prc_of_purchase,
        fx_rate_to_usd,
        rental_length,
        warranty_months,
        warranty_failure_severity,
        failure_rate,
        (
            coalesce(
                warranty_price is not null
                and warranty_price > 0, false
            )
        ) as has_purchased_unbundled_warranty,
        (
            service_cost_prc_of_purchase
            * procurement_amount
            * fx_rate_to_usd
            * country_multiplier
        ) as unbundled_warranty_cost_usd,
        (
            case
                when rental_length < warranty_months
                    then 0
                else (
                    failure_rate
                    * warranty_failure_severity
                    * procurement_amount
                    * fx_rate_to_usd
                )
            end
        ) as bundled_warranty_cost_usd
    from contract_warranties

),

final as (

    select
        contract_id,
        rental_contract_id,
        purchase_contract_id,
        procurement_amount,
        country_multiplier,
        warranty_price,
        service_cost_prc_of_purchase,
        fx_rate_to_usd,
        rental_length,
        warranty_months,
        warranty_failure_severity,
        failure_rate,
        has_purchased_unbundled_warranty,
        unbundled_warranty_cost_usd,
        bundled_warranty_cost_usd,
        (
            case
                when has_purchased_unbundled_warranty
                    then unbundled_warranty_cost_usd
                else bundled_warranty_cost_usd
            end
        ) as warranty_cost_usd
    from calc_contract_warranty_costs

)

select * from final
