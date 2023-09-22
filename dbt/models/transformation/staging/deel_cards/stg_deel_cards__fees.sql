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
        cf.id as fee_id,
        cf.cardid as card_id,
        initcap(replace(replace(
            cf.description, 'new card fee', 'Deel Inc. - New Card Fee'),
                'delivery fee', 'Deel Inc. - Card Delivery Fee')) as description,
        cf.currency,
        cf.amount,
        cf.paid as is_paid,
        cf.paymentdate as payment_date,
        cf.createdat as created_at,
        cf.updatedat as updated_at,
        cf.deletedat as deleted_at,
        cf._fivetran_synced
    from
        {{ source('deel_cards', 'fees') }} cf
    where
        _fivetran_deleted = false
        and deleted_at is null
        and description != 'TEST'
        and exists (select 1 as v from {{ ref('stg_deel_cards__cards') }} cc where cc.card_id = cf.cardid) -- prod
)

select *
from final
