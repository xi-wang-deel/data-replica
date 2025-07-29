-- stg_deel_it_public__organization_contracts

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as contract_id,
        organization_id,
        addon_id,
        -- Strings
        created_by,
        updated_by,
        status as contract_status,
        type as contract_type,
        term as contract_term,
        monthly_seat_price_currency,
        asset_value_currency,
        -- Numerics
        paid_seats,
        monthly_seat_price_amount,
        asset_value_from,
        asset_value_to,
        -- Dates
        start_on,
        end_on,
        durations_from,
        durations_to,
        -- Timestamps
        created_at,
        updated_at,
        -- Semi-structured data
        payment_schemas,
        product_categories,
        platform_tiers
    from {{ source('deelit_public_stream', 'organization_contracts') }}
    /* Remove deleted rows */
    where "_meta/op" != 'd'

)

select *
from final
