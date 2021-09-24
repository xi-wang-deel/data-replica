{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    cf.id, 
    cf.CardId as card_id, 
    cf.currency, 
    cf.amount, 
    cf.paid as is_paid, 
    cf.description, 
    cf.createdAt as created_at, 
    cf.deletedAt as deleted_at, 
    cf.paymentDate as payment_date
from 
    {{ source('postgres_rds_cards', 'fees') }} cf
    -- filter PROD fees only
    join {{ ref('cards_cards') }} cc
        on cc.id = cf.CardId
where cf.deletedAt is null
