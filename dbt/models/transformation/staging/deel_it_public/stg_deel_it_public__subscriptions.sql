-- stg_deel_it_public__subscriptions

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
        id as subscription_id,
        organization_id,
        created_by,
        updated_by,

        -- strings
        billing_frequency,
        billing_type,
        price_currency,
        unit_price_currency,
        version,

        -- numerics
        billed_amount,
        price_amount,
        quantity,
        unit_price_amount,

        -- dates
        start_on as start_date,
        end_on as end_date,

        -- timestamps
        created_at,
        updated_at,
        deleted_at

    from {{ source('deelit_public_stream', 'subscriptions') }}
    -- Remove deleted rows
    where "_meta/op" != 'd'

)

select * from final
