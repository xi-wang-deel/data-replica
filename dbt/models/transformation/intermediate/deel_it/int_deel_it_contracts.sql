-- int_deel_it_contracts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_contracts as (

    select
        id,
        public_id,
        organization_id,
        created_at,
        created_date,
        contract_type,
        main_item_id,
        term_and_condition_id,
        budget_amount,
        budget_currency,
        budget_exchange_rate,
        budget_from_currency,
        rollover_price,
        rollover_price_currency
    from {{ ref('stg_deel_it_public__contracts') }}

),

initial_rental_terms as (

    select
        contract_id,
        initial_rental_term
    from {{ ref('int_deel_it_rental_contracts_initial_term') }}

),

term_and_conditions as (

    select
        id,
        bundle_type
    from {{ ref('stg_deel_it_public__term_and_conditions') }}

),

rental_length as (

    select
        rentals.contract_id,
        min(rentals.created_at) as rental_contract_started_on,
        max(
            case
                when rentals.is_main = true
                    then rentals.ended_on
            end
        ) as rental_contract_ended_on,
        min(rentals.active_on) as rental_contract_active_on,
        sum(rentals.rental_length) as rental_contract_length
    from {{ ref('int_deel_it_rental_contracts') }} as rentals
    where rentals.status != 'cancelled'
    group by rentals.contract_id

),

rental_contracts as (

    select
        contract_id,
        price_currency as rental_price_currency,
        price_amount as rental_price_amount,
        end_of_contract_purchase_fee_amount,
        end_of_contract_purchase_fee_currency,
        end_of_contract_cancellation_fee_amount,
        end_of_contract_cancellation_fee_currency,
        executed_contract_end_option,
        billing_entity_id
    from {{ ref('int_deel_it_rental_contracts') }}
    where id = original_rental_contract_id

),

_rental_contract_statuses as (

    select
        contract_id,
        status,
        row_number() over (
            partition by contract_id
            order by created_at
        ) as idx_contract_rentals_reversed
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

rental_contract_statuses as (

    select
        contract_id,
        status
    from _rental_contract_statuses
    where idx_contract_rentals_reversed = 1

),

purchase_contracts as (

    select
        contract_id,
        status,
        initial_service_addon_duration,
        billing_entity_id
    from {{ ref('int_deel_it_purchase_contracts') }}

),

acquisition_channels as (

    select
        organization_id,
        customer_acquisition_channel_l1
    from {{ ref('int_deel_it_organizations_acquisition_channel') }}

),

expiry_settings as (

    select
        organization_id,
        parent_product_category_group,
        contract_end_option,
        contract_extend_option
    from {{ ref('stg_deel_it_public__contract_expiry_settings') }}

),

variants as (

    select
        id as variant_id,
        sku,
        manufacturer_part_code,
        product_name,
        product_brand,
        product_category,
        product_operating_system,
        parent_product_category,
        parent_product_category_group,
        variant_style,
        product_tier,
        is_refurbished,
        variant_price_created_date,
        variant_price_rrp_amount,
        variant_price_rrp_currency,
        variant_price_rrp_gbp,
        variant_price_rrp_usd,
        variant_price_rrp_eur
    from {{ ref('int_deel_it_variants') }}

),

contract_to_variant as (

    select
        contract_id,
        variant_id,
        contracted_variant_id
    from {{ ref('int_deel_it_contract_to_variant') }}

),

final as (

    select
        raw_contracts.id,
        raw_contracts.public_id,
        coalesce(
            rental_contract_statuses.status,
            purchase_contracts.status
        ) as contract_status,
        raw_contracts.organization_id,
        coalesce(
            rental_contracts.billing_entity_id,
            purchase_contracts.billing_entity_id
        ) as billing_entity_id,
        raw_contracts.created_at,
        raw_contracts.created_date,
        raw_contracts.contract_type,
        raw_contracts.main_item_id,
        raw_contracts.term_and_condition_id,
        term_and_conditions.bundle_type,
        acquisition_channels.customer_acquisition_channel_l1,
        raw_contracts.budget_amount,
        raw_contracts.budget_currency,
        raw_contracts.budget_exchange_rate,
        div0(
            raw_contracts.budget_amount,
            raw_contracts.budget_exchange_rate
        ) as budget_used,
        raw_contracts.budget_from_currency,
        expiry_settings.contract_end_option,
        expiry_settings.contract_extend_option,
        raw_contracts.rollover_price,
        raw_contracts.rollover_price_currency,
        rental_contracts.end_of_contract_purchase_fee_amount,
        rental_contracts.end_of_contract_purchase_fee_currency,
        rental_contracts.end_of_contract_cancellation_fee_amount,
        rental_contracts.end_of_contract_cancellation_fee_currency,
        rental_contracts.executed_contract_end_option,
        initial_rental_terms.initial_rental_term,
        coalesce(
            initial_rental_terms.initial_rental_term,
            purchase_contracts.initial_service_addon_duration
        ) as initial_term,
        rental_length.rental_contract_started_on,
        rental_length.rental_contract_ended_on,
        rental_length.rental_contract_length,
        (
            rental_length.rental_contract_length
            - initial_rental_terms.initial_rental_term
        ) as rental_lost_months,
        rental_contracts.rental_price_amount,
        rental_contracts.rental_price_currency,
        rental_length.rental_contract_active_on,
        variants.sku,
        variants.manufacturer_part_code,
        variants.product_name,
        variants.product_brand,
        variants.product_category,
        variants.parent_product_category,
        variants.parent_product_category_group,
        variants.product_operating_system,
        variants.variant_style,
        variants.product_tier,
        contracted_variant.is_refurbished,
        variants.variant_price_rrp_amount,
        variants.variant_price_rrp_currency,
        variants.variant_price_rrp_gbp,
        variants.variant_price_rrp_usd,
        variants.variant_price_rrp_eur
    from raw_contracts
        left join initial_rental_terms
            on raw_contracts.id = initial_rental_terms.contract_id
        left join term_and_conditions
            on raw_contracts.term_and_condition_id = term_and_conditions.id
        left join rental_length
            on raw_contracts.id = rental_length.contract_id
        left join rental_contracts
            on raw_contracts.id = rental_contracts.contract_id
        left join rental_contract_statuses
            on raw_contracts.id = rental_contract_statuses.contract_id
        left join purchase_contracts
            on raw_contracts.id = purchase_contracts.contract_id
        left join acquisition_channels
            on raw_contracts.organization_id = acquisition_channels.organization_id
        left join contract_to_variant
            on raw_contracts.id = contract_to_variant.contract_id
        left join variants
            on contract_to_variant.variant_id = variants.variant_id
        left join variants as contracted_variant
            on contract_to_variant.contracted_variant_id = contracted_variant.variant_id
        left join expiry_settings
            on
                raw_contracts.organization_id = expiry_settings.organization_id
                and variants.parent_product_category_group = expiry_settings.parent_product_category_group

)

select *
from final
