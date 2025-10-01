-- int_deel_it_contract_addons_base

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contract_addons as (
    select
        id as contract_addon_id,
        addon_id,
        rental_contract_id,
        management_contract_id,
        purchase_contract_id,
        addon_type,
        addon_items,
        addon_name,
        is_premium,
        payment_schema,
        duration,
        price_amount,
        price_currency,
        unit_price_amount,
        unit_price_currency,
        active_on as addon_active_at,
        end_at as addon_end_at
    from {{ ref('stg_deel_it_public__contract_addons') }}
),

addons as (
    select
        id as addon_id,
        name as addon_master_name,
        is_premium as addon_master_is_premium
    from {{ ref('stg_deel_it_public__addons') }}
),

final as (
    select
        ca.*,
        a.addon_master_name,
        a.addon_master_is_premium
    from contract_addons as ca
        left join addons as a
            on ca.addon_id = a.addon_id
)

select * from final
