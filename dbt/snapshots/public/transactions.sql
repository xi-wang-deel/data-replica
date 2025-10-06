{% snapshot transactions_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'transaction_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    t.id as transaction_id,
    t.user_id as profile_id,
    t.contract_id,
    i.id as invoice_id,
    i.invoice_id as invoice_oid,
    coalesce(i.team_id, c.team_id, c2.team_id) as team_id,

    t.advance_id,
    t.item_id,

    t.deel_card_tx_id,
    t.repayment_id,
    
    t.transaction_type,
    t.amount,
    t.currency,
    t.pending,
    t.completed_at::timestamp_tz as completed_at,

    t.created_at::timestamp_ntz as created_at,
    t.updated_at::timestamp_tz as updated_at,
    t.deleted_at::timestamp_tz as deleted_at,
    t."_meta/op" = 'd' as _fivetran_deleted,
    t._record_merged_at::timestamp_tz as _fivetran_synced
from 
    {{ source('deel_public_stream', 'transaction') }} t
    left join {{ source('deel_public', 'invoice') }} i
        on try_to_number(t.item_id) = i.id
    left join {{ source('deel_public', 'contract') }} c
        on c.id = i.contract_id
    left join {{ source('deel_public', 'contract') }} c2
        on c2.id = t.contract_id
    
    -- -- https://github.com/letsdeel/reporting/blob/00c5df9568ee400d7acd32922bd45b0f610d4b21/Finance/Revenue%20Total.sql#L115
    -- left join {{ source('deel_public', 'invoice') }} tx
    --     on try_to_number(t.item_id) = tx.internal_tx_id    

{% endsnapshot %}
