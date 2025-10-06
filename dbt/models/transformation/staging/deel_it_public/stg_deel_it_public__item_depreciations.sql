-- stg_deel_it_public__item_depreciations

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
        journal_id,
        item_id,
        fixed_asset_id,
        hofy_subsidiary_id,
        created_by,
        updated_by,

        -- strings
        currency,

        -- numerics
        amount,
        net_book_value_amount,
        net_book_value_currency,
        days_in_period,

        -- dates
        period_start,
        period_end,

        -- timestamps
        calculated_at,
        created_at,
        submitted_at,
        updated_at

    from {{ source('deelit_public_stream', 'item_depreciations') }}
    -- Remove deleted rows
    where "_meta/op" != 'd'

)

select * from final
