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
        cf.id as fee_id,
        cf.cardid as card_id,

        -- Strings
        initcap(replace(replace(
            cf.description, 'new card fee', 'Deel Inc. - New Card Fee'
        ),
        'delivery fee', 'Deel Inc. - Card Delivery Fee')) as description,
        cf.currency,

        -- Numerics
        cf.amount,

        -- Booleans
        cf.paid as is_paid,

        -- Dates

        -- Timestamps
        cf.paymentdate as payment_date,
        cf.createdat as created_at,
        cf.updatedat as updated_at,
        cf.deletedat as deleted_at,
        cf._fivetran_synced

        -- Semi-structured data

    from
        {{ source('deel_cards', 'fees') }} as cf
    where
        cf._fivetran_deleted = false
        and deleted_at is null
        and description != 'TEST'
        and exists (select 1 as v from {{ ref('stg_deel_cards__cards') }} as cc where cc.card_id = cf.cardid) -- prod
)

select *
from final
