-- stg_deel_it_public__fixed_assets

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- ids
        id,
        item_id,
        assigned_user_id,
        assigned_warehouse_id,
        hofy_subsidiary_id,
        created_by,
        updated_by,

        -- strings
        fixed_asset_type,
        status,
        location,
        value_at_activation_currency,
        current_value_currency,

        -- numerics
        value_at_activation_amount,
        current_value_amount,
        asset_lifetime_months,
        remaining_lifetime_months,

        -- dates
        depreciation_start,
        last_depreciated_on,
        disposed_at,

        -- timestamps
        created_at,
        updated_at

    from {{ source('deelit_public_stream', 'fixed_assets') }}
    -- Remove deleted rows
    where "_meta/op" != 'd'

)

select * from final
