{% snapshot card_fees_snapshot %}

{{ config(
    tags = ['hourly', 'card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'fee_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    cf.id as fee_id,
    cf.cardid as card_id,
    initcap(replace(replace(
        cf.description, 'new card fee', 'Deel Inc. - New Card Fee'),
            'delivery fee', 'Deel Inc. - Card Delivery Fee')) as description,
    cf.paymentdate as payment_date,
    cf.paid as is_paid,
    cf.currency,
    cf.amount,
    cf.createdat as created_at,
    cf.updatedat as updated_at,
    cf.deletedat as deleted_at,
    cf._fivetran_deleted,
    cf._fivetran_synced
from 
    {{ source('deel_cards', 'fees') }} cf
where 
    description != 'TEST'
    and exists (select 1 as v from {{ ref('cards_snapshot') }} cc where cc.card_id = cf.cardid) -- prod

{% endsnapshot %}
