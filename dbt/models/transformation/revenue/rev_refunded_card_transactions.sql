-- rev_refunded_card_transactions.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- Need to move this one outside of revenue
-- At the moment only one dup exists | card_id = 5013 and (original_authorization_code= '543298' or auth_code = '543298')
select distinct
    r.card_transaction_id,
    coalesce(t.card_transaction_id, ta.card_transaction_id, th.card_transaction_id, tr.card_transaction_id) as original_card_transaction_id,
    r.type as transaction_type,
    r.card_id,
    r.account_amount as transaction_amount_usd,
    r.transaction_amount,
    r.transaction_currency,
    r.status,
    nullif(r.auth_code, '') as auth_code,
    nullif(r.original_authorization_code, '') as original_authorization_code,
    r.created_at,
    coalesce(t.created_at, ta.created_at, th.created_at, tr.created_at) as original_created_at,
    r.dbt_valid_from as valid_from
from
    {{ active_snapshot('card_transactions_snapshot') }} as r
    left join {{ active_snapshot('card_transactions_snapshot') }} as t
        on
            r.card_id = t.card_id
            and r.original_authorization_code = t.auth_code
            and r.status = t.status
            and t.type = 'pos_tx'
    left join {{ active_snapshot('card_transactions_snapshot') }} as ta
        on
            r.card_id = ta.card_id
            and r.auth_code = ta.auth_code
            and r.status = ta.status
            and t.type = ta.type
    left join {{ active_snapshot('card_transactions_snapshot') }} as th
        on
            r.card_id = th.card_id
            and left(r.original_authorization_code, charindex('_', r.original_authorization_code) - 1) = th.auth_code
            and r.status = th.status
            and t.type = th.type
    left join {{ active_snapshot('card_transactions_snapshot') }} as tr
        on
            r.card_id = tr.card_id
            and r.status = tr.status
            and (r.auth_code = tr.auth_code || 'R' or r.auth_code = tr.auth_code || 'CC')
            and t.type = tr.type
where
    r.type = 'refund'
    and r.status = 'approved'
    and r.card_id is not null
qualify row_number() over (partition by r.card_transaction_id order by original_created_at) = 1
