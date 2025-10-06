-- stg_deel_cards__fees.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as fee_id,
        cardid as card_id,

        -- Strings
        initcap(replace(replace(
            description, 'new card fee', 'Deel Inc. - New Card Fee'
        ),
        'delivery fee', 'Deel Inc. - Card Delivery Fee')) as description,
        currency,

        -- Numerics
        try_to_number(amount::varchar) as amount,

        -- Booleans
        paid as is_paid,

        -- Dates

        -- Timestamps
        paymentdate::timestamp_tz as payment_date,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_cards_stream', 'fees') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
        and description != 'TEST'
)

select *
from final
