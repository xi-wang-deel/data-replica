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
        amount,

        -- Booleans
        paid as is_paid,

        -- Dates

        -- Timestamps
        paymentdate as payment_date,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_cards', 'fees') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
        and description != 'TEST'
)

select *
from final
