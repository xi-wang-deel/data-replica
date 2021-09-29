{% snapshot transactions_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'transaction_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    t.id as transaction_id,
    t.user_id as profile_id,
    t.contract_id,
    i.id as invoice_id,
    t.advance_id,

    t.item_id,

    t.deel_card_tx_id,
    t.repayment_id,
    
    t.transaction_type,
    t.amount,
    t.currency,
    t.pending,
    t.completed_at,
    
    t.created_at,
    t.updated_at,
    t.deleted_at,
    t._fivetran_deleted,
    t._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'transaction') }} t
    left join {{ source('postgres_rds_public', 'invoice') }} i
        on t.contract_id = i.contract_id
        and try_to_number(t.item_id) = i.id
    
    -- -- https://github.com/letsdeel/reporting/blob/00c5df9568ee400d7acd32922bd45b0f610d4b21/Finance/Revenue%20Total.sql#L115
    -- left join {{ source('postgres_rds_public', 'invoice') }} tx
    --     on try_to_number(t.item_id) = tx.internal_tx_id

    -- this does not look right
    -- left join {{ source('postgres_rds_public', 'profile') }} p
    --     on try_to_number(t.item_id) = p.id
    

{% endsnapshot %}


/***

https://github.com/letsdeel/backend/blob/38e27a74c675f875c70c3569f71e8c8f9a1d9930/migrations/20210113141832-transaction_hisotry_uplift.js
UPDATE "invoice"
SET contractor_tx_id = t.id
FROM "transaction" t
WHERE
t.item_id ~ '^[0-9\.]+$' AND item_id::INTEGER IN (SELECT id from invoice) AND
t.item_id::INTEGER = invoice.id


-- Profile does not look right
select * from transaction
where try_to_number(item_id) = 71983

select * from profile where id = 71983

select * from users where email = 'prissillya@sparelabs.com'
-- user_id = 47458

select * from transaction
where try_to_number(item_id) = 47458


***/