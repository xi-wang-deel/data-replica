-- int_deel_it_rental_contracts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_rental_contracts as (

    select
        rental_contracts.id,
        rental_contracts.is_main,
        rental_contracts.parent_rental_contract_id,
        rental_contracts.contract_id,
        rental_contracts.contract_type,
        rental_contracts.status,
        rental_contracts.organization_id,
        rental_contracts.billing_to_address_id,
        rental_contracts.billing_entity_id,
        rental_contracts.hofy_subsidiary_id,
        rental_contracts.variant_id,
        rental_contracts.payment_schema,
        rental_contracts.payment_schema_discount,
        rental_contracts.custom_discount,
        rental_contracts.discount_reason,
        rental_contracts.base_price_amount,
        rental_contracts.base_price_currency,
        rental_contracts.unit_price_amount,
        rental_contracts.unit_price_currency,
        rental_contracts.price_amount,
        rental_contracts.price_currency,
        rental_contracts.created_at,
        cast(rental_contracts.created_at as date) as created_date,
        rental_contracts.active_on,
        rental_contracts.pending_on,
        rental_contracts.ended_on,
        rental_contracts.rental_length,
        rental_contracts.country_multiplier,
        rental_contracts.storefront_fee,
        rental_contracts.end_of_contract_purchase_fee_amount,
        rental_contracts.end_of_contract_purchase_fee_currency,
        rental_contracts.end_of_contract_cancellation_fee_amount,
        rental_contracts.end_of_contract_cancellation_fee_currency,
        rental_contracts.executed_contract_end_option,
        rental_contracts.store_and_reuse_fee_amount,
        rental_contracts.store_and_reuse_status,
        rental_contracts.store_and_reuse_is_child,
        rental_contracts.store_and_reuse_collect_to_location,
        rental_contracts.resell_price_amount,
        rental_contracts.resell_price_currency,
        rental_contracts.cancellation_discount,
        dateadd(
            'month',
            rental_contracts.rental_length,
            rental_contracts.active_on
        ) as expected_ended_on
    from {{ ref('stg_deel_it_public__rental_contracts') }} as rental_contracts
    where case
        when rental_contracts.organization_id not in (
            select excluded_orgs.organization_id from {{ ref('stg_seeds__deel_it_excluded_organizations') }} as excluded_orgs
        ) then true
        else false
    end
    and rental_contracts.id is not null
    and rental_contracts.status != 'cancelled'

),

contracts as (

    select
        contracts.id,
        contracts.public_id,
        contracts.created_at,
        contracts.created_date,
        term_and_conditions.bundle_type,
        contracts.term_and_condition_id,
        contracts.rollover_price,
        contracts.rollover_price_currency,
        initial_terms.initial_rental_term
    from {{ ref('stg_deel_it_public__contracts') }} as contracts
        left join {{ ref('int_deel_it_rental_contracts_initial_term') }} as initial_terms
            on contracts.id = initial_terms.contract_id
        left join {{ ref('stg_deel_it_public__term_and_conditions') }} as term_and_conditions
            on contracts.term_and_condition_id = term_and_conditions.id

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

original_rental_contracts as (

    select
        contract_id,
        min(id) as original_rental_contract_id
    from raw_rental_contracts
    where
        contract_type = 'rental'
        and status != 'cancelled'
    group by contract_id

),

credit_note_cancels as (

    select
        rental_contract_id,
        has_full_credit_note,
        has_prior_chain_entry_full_credit_note
    from {{ ref('int_deel_it_rental_contracts_with_full_credit_note') }}

),

contracts_that_stored_and_reused as (

    select distinct contract_id
    from raw_rental_contracts
    where store_and_reuse_status is not null

),

contracts_that_rolled as (

    select distinct contract_id
    from raw_rental_contracts
    where contract_type = 'rolling'

),

billing_dates as (

    select
        id as rental_contract_id,
        (
            case
                when active_on is null
                    then date_trunc('month', created_at)
                else date_trunc('month', active_on)
            end
        ) as billing_start_date,
        (
            case
                when active_on is null
                    then dateadd(
                        'day',
                        -1,
                        dateadd('month', rental_length, date_trunc('month', created_at))
                    )
                else dateadd(
                    'day',
                    -1,
                    dateadd('month', rental_length, date_trunc('month', active_on))
                )
            end
        ) as billing_end_date
    from raw_rental_contracts

),

remaining_months as (

    select
        rental_contract_id,
        billing_start_date,
        billing_end_date,
        greatest(
            0,
            datediff(
                'month',
                dateadd('month', -1, date_trunc('month', current_date())),
                billing_end_date
            )
        ) as remaining_months
    from billing_dates

),

contract_first_invoice_dates as (

    select
        raw_rental_contracts.id,
        dateadd('day', -1, dateadd('month', 1, date_trunc('month', contracts.created_date))) as contract_first_invoice_date
    from raw_rental_contracts
        inner join contracts
            on raw_rental_contracts.contract_id = contracts.id

),

equipment_monthly_prices as (

    select
        r.id as rental_contract_id,
        r.price_amount * fx_gbp.rate as equipment_monthly_price_gbp,
        r.price_amount * fx_usd.rate as equipment_monthly_price_usd
    from raw_rental_contracts as r
        inner join contract_first_invoice_dates as c
            on r.id = c.id
        inner join fx_rates as fx_gbp
            on
                c.contract_first_invoice_date = fx_gbp.apply_on
                and r.price_currency = fx_gbp.from_currency
                and fx_gbp.to_currency = 'GBP'
        inner join fx_rates as fx_usd
            on
                c.contract_first_invoice_date = fx_usd.apply_on
                and r.price_currency = fx_usd.from_currency
                and fx_usd.to_currency = 'USD'

),

procurement_prices as (

    select
        rental_contract_id,
        item_id,
        procurement_amount,
        procurement_currency
    from {{ ref('int_deel_it_item_procurement_prices') }}
    where rental_contract_id is not null

),

variants as (

    select
        id,
        sku,
        variant_style,
        product_name,
        product_brand,
        product_category,
        parent_product_category
    from {{ ref('int_deel_it_variants') }}

),

rental_latest_assignment_id as (

    select
        rental_contract_id,
        max(id) as latest_assignment_id
    from {{ ref('int_deel_it_assignments') }}
    where status != 'cancelled'
    group by rental_contract_id

),

rental_latest_assignment_details as (

    select
        id as assignment_id,
        item_id,
        serial_number,
        item_ownership,
        user_id,
        status,
        is_loaner,
        is_replacement
    from {{ ref('int_deel_it_assignments') }}

),

rental_assignments as (

    select distinct
        rental_contract_id,
        was_ever_delivered
    from {{ ref('int_deel_it_assignments') }}
    where
        rental_contract_id is not null
        and item_id is not null

),

rental_shipment_map as (

    select
        rental_contract_id,
        delivery_shipment_id as first_shipment_id
    from {{ ref('int_deel_it_assignments') }}
    where item_assignment_sequence = 1

),

assigned_rental_contract_ids as (

    select rental_contract_id
    from rental_assignments

),

delivered_rental_contract_ids as (

    select rental_contract_id
    from rental_assignments
    where was_ever_delivered

),

discounts as (

    select
        id as rental_contract_id,
        discount_amount,
        discount_currency,
        list_price_amount,
        list_price_currency
    from {{ ref('int_deel_it_list_pricing_rental_contracts') }}

),

terms as (

    select
        id,
        name
    from {{ ref('stg_deel_it_public__term_and_conditions') }}

),

expected_end_of_rental_contract_prices as (

    select
        rental_contract_id,
        expected_end_of_contract_purchase_price,
        expected_early_cancellation_fee
    from {{ ref('int_deel_it_expected_end_of_rental_contract_prices') }}

),

rental_exchange_rate_dates as (

    select
        rental_contract_id,
        case
            when min(invoice_time) > current_date() then null
            else min(invoice_time)
        end as invoice_exchange_rate_date
    from {{ ref('stg_deel_it_public__invoice_entries') }}
    where invoice_entry_type = 'rental'
    group by rental_contract_id

),

_is_main_patch as (

    select
        id as rental_contract_id,
        row_number() over (
            partition by contract_id
            order by created_at desc
        ) as is_main_created_at_desc
    from raw_rental_contracts
    where is_main

),

is_main_patch as (

    select
        rental_contract_id,
        is_main_created_at_desc = 1 as is_main
    from _is_main_patch

),

final as (

    select
        raw_rental_contracts.id,
        coalesce(
            original_rental_contracts.original_rental_contract_id,
            raw_rental_contracts.id
        ) as original_rental_contract_id,
        coalesce(is_main_patch.is_main, false) as is_main,
        contracts.bundle_type,
        raw_rental_contracts.parent_rental_contract_id,
        raw_rental_contracts.contract_id,
        contracts.public_id as contract_public_id,
        raw_rental_contracts.organization_id,
        raw_rental_contracts.billing_to_address_id,
        raw_rental_contracts.billing_entity_id,
        raw_rental_contracts.hofy_subsidiary_id,
        raw_rental_contracts.contract_type,
        raw_rental_contracts.status,
        contracts.created_at as contract_created_at,
        contracts.created_date as contract_created_date,
        raw_rental_contracts.created_at,
        raw_rental_contracts.created_date,
        billing_dates.billing_start_date,
        billing_dates.billing_end_date,
        remaining_months.remaining_months,
        raw_rental_contracts.pending_on,
        raw_rental_contracts.active_on,
        raw_rental_contracts.expected_ended_on,
        raw_rental_contracts.ended_on,
        raw_rental_contracts.rental_length != contracts.initial_rental_term as was_ended_early,
        raw_rental_contracts.variant_id,
        raw_rental_contracts.country_multiplier,
        raw_rental_contracts.storefront_fee,
        contracts.initial_rental_term,
        raw_rental_contracts.rental_length,
        raw_rental_contracts.base_price_amount,
        raw_rental_contracts.base_price_currency,
        raw_rental_contracts.unit_price_amount,
        raw_rental_contracts.unit_price_currency,
        raw_rental_contracts.price_amount,
        raw_rental_contracts.price_currency,
        equipment_monthly_prices.equipment_monthly_price_gbp,
        equipment_monthly_prices.equipment_monthly_price_usd,
        coalesce(
            rental_exchange_rate_dates.invoice_exchange_rate_date,
            contracts.created_date
        ) as invoice_exchange_rate_date,
        fx_gbp.rate as invoice_exchange_rate_from_local_currency_to_gbp,
        (
            raw_rental_contracts.price_amount * contracts.initial_rental_term
        ) as total_contract_initial_value_amount,
        raw_rental_contracts.price_currency as total_contract_initial_value_currency,
        (
            raw_rental_contracts.price_amount
            * contracts.initial_rental_term
            * fx_gbp.rate
        ) as total_contract_initial_value_gbp,
        (
            raw_rental_contracts.price_amount
            * contracts.initial_rental_term
            * fx_usd.rate
        ) as total_contract_initial_value_usd,
        (
            raw_rental_contracts.price_amount * raw_rental_contracts.rental_length
        ) as total_contract_current_value_amount,
        raw_rental_contracts.price_currency as total_contract_current_value_currency,
        (
            raw_rental_contracts.price_amount
            * raw_rental_contracts.rental_length
            * fx_gbp.rate
        ) as total_contract_current_value_gbp,
        procurement_prices.item_id as procured_item_id,
        procurement_prices.procurement_amount,
        procurement_prices.procurement_currency,
        rental_shipment_map.first_shipment_id,
        raw_rental_contracts.store_and_reuse_fee_amount,
        raw_rental_contracts.store_and_reuse_status,
        raw_rental_contracts.store_and_reuse_is_child,
        raw_rental_contracts.store_and_reuse_collect_to_location,
        raw_rental_contracts.payment_schema,
        raw_rental_contracts.payment_schema_discount,
        raw_rental_contracts.custom_discount,
        raw_rental_contracts.discount_reason,
        discounts.discount_amount,
        (
            discounts.discount_amount * contracts.initial_rental_term
        ) as total_contract_discount_amount,
        discounts.discount_currency,
        discounts.list_price_amount,
        discounts.list_price_currency,
        raw_rental_contracts.resell_price_amount,
        raw_rental_contracts.resell_price_currency,
        raw_rental_contracts.end_of_contract_purchase_fee_amount,
        raw_rental_contracts.end_of_contract_purchase_fee_currency,
        raw_rental_contracts.end_of_contract_cancellation_fee_amount,
        raw_rental_contracts.end_of_contract_cancellation_fee_currency,
        raw_rental_contracts.executed_contract_end_option,
        credit_note_cancels.has_full_credit_note,
        credit_note_cancels.has_prior_chain_entry_full_credit_note,
        (
            coalesce(raw_rental_contracts.id = original_rental_contracts.original_rental_contract_id, false)
        ) as is_rental_contract_root,
        (
            coalesce(
                raw_rental_contracts.status != 'cancelled'
                and (
                    (
                    -- Usually we take the is_main entry unless its a store_and_reuse or a rolling
                        raw_rental_contracts.is_main = true
                        and raw_rental_contracts.contract_id not in (
                            select contracts_that_stored_and_reused.contract_id from contracts_that_stored_and_reused
                        )
                        and raw_rental_contracts.contract_id not in (
                            select contracts_that_rolled.contract_id from contracts_that_rolled
                        )
                    )
                    or (
                    -- When it was a store and reuse rental take the first entry in the store and reuse chain
                        raw_rental_contracts.is_main = false
                        and raw_rental_contracts.contract_id in (
                            select contracts_that_stored_and_reused.contract_id from contracts_that_stored_and_reused
                        )
                        and raw_rental_contracts.store_and_reuse_status is not null
                        and raw_rental_contracts.id = original_rental_contracts.original_rental_contract_id -- if it is a store and reuse take the first row for computing the margin
                    )
                    or (
                    -- When it was a rolling contract, take the first entry so long as it wasn't store and reused
                        raw_rental_contracts.is_main = false
                        and raw_rental_contracts.contract_id in (
                            select contracts_that_rolled.contract_id from contracts_that_rolled
                        )
                        and raw_rental_contracts.store_and_reuse_status is null
                        and raw_rental_contracts.id = original_rental_contracts.original_rental_contract_id
                        and raw_rental_contracts.id in (
                            select assigned_rental_contract_ids.rental_contract_id from assigned_rental_contract_ids
                        ) -- ignore non cancelled rows that never got an assignment eg rental_contract_id 1694
                    )
                ), false
            )
        ) as is_margin_cogs_applicable,
        (
            coalesce(raw_rental_contracts.id in (
                select assigned_rental_contract_ids.rental_contract_id from assigned_rental_contract_ids
            ), false)
        ) as was_ever_assigned,
        (
            coalesce(raw_rental_contracts.id in (
                select delivered_rental_contract_ids.rental_contract_id from delivered_rental_contract_ids
            ), false)
        ) as was_ever_delivered,
        rental_latest_assignment_id.latest_assignment_id,
        rental_latest_assignment_details.item_id as latest_assignment_item_id,
        rental_latest_assignment_details.serial_number as latest_assignment_item_serial_number,
        rental_latest_assignment_details.item_ownership as latest_assignment_item_ownership,
        rental_latest_assignment_details.user_id as latest_assignment_user_id,
        rental_latest_assignment_details.status as latest_assignment_status,
        rental_latest_assignment_details.is_loaner as latest_assignment_is_loaner,
        rental_latest_assignment_details.is_replacement as latest_assignment_is_replacement,
        contracts.rollover_price,
        contracts.rollover_price_currency,
        contracts.term_and_condition_id,
        terms.name as terms_and_conditions_name,
        expected_end_of_rental_contract_prices.expected_early_cancellation_fee,
        expected_end_of_rental_contract_prices.expected_end_of_contract_purchase_price,
        variants.sku,
        variants.variant_style,
        variants.product_name,
        variants.product_brand,
        variants.product_category,
        variants.parent_product_category,
        raw_rental_contracts.cancellation_discount
    from raw_rental_contracts
        left join is_main_patch
            on raw_rental_contracts.id = is_main_patch.rental_contract_id
        left join contracts
            on raw_rental_contracts.contract_id = contracts.id
        left join billing_dates
            on raw_rental_contracts.id = billing_dates.rental_contract_id
        left join remaining_months
            on raw_rental_contracts.id = remaining_months.rental_contract_id
        inner join original_rental_contracts
            on raw_rental_contracts.contract_id = original_rental_contracts.contract_id
        left join equipment_monthly_prices
            on raw_rental_contracts.id = equipment_monthly_prices.rental_contract_id
        left join procurement_prices
            on raw_rental_contracts.id = procurement_prices.rental_contract_id
        left join credit_note_cancels
            on raw_rental_contracts.id = credit_note_cancels.rental_contract_id
        left join rental_shipment_map
            on raw_rental_contracts.id = rental_shipment_map.rental_contract_id
        left join discounts
            on raw_rental_contracts.id = discounts.rental_contract_id
        left join rental_latest_assignment_id
            on raw_rental_contracts.id = rental_latest_assignment_id.rental_contract_id
        left join rental_latest_assignment_details
            on rental_latest_assignment_id.latest_assignment_id = rental_latest_assignment_details.assignment_id
        left join terms
            on contracts.term_and_condition_id = terms.id
        left join expected_end_of_rental_contract_prices
            on raw_rental_contracts.id = expected_end_of_rental_contract_prices.rental_contract_id
        left join variants
            on raw_rental_contracts.variant_id = variants.id
        left join rental_exchange_rate_dates
            on raw_rental_contracts.id = rental_exchange_rate_dates.rental_contract_id
        left join fx_rates as fx_gbp
            on fx_gbp.apply_on = coalesce(
                rental_exchange_rate_dates.invoice_exchange_rate_date,
                contracts.created_date
            )
            and raw_rental_contracts.price_currency = fx_gbp.from_currency
            and fx_gbp.to_currency = 'GBP'
        left join fx_rates as fx_usd
            on fx_usd.apply_on = coalesce(
                rental_exchange_rate_dates.invoice_exchange_rate_date,
                contracts.created_date
            )
            and raw_rental_contracts.price_currency = fx_usd.from_currency
            and fx_usd.to_currency = 'USD'

)

select *
from final
