{% snapshot card_fees_snapshot %}

{{ config(
    tags = ['card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'fee_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    cf.id as fee_id,
    cf.cardid as card_id,
    initCap(replace(replace(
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
    cf._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_cards', 'fees') }} cf
where 
    description != 'TEST'
    and exists (select 1 from {{ ref('cards_snapshot') }} cc where cc.card_id = cf.CardId) -- prod

{% endsnapshot %}
