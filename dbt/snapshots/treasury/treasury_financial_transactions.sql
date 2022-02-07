{% snapshot treasury_financial_transactions_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'financial_transaction_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as financial_transaction_id,
    amount,
    currency,
    creatortype as creator_type,
    creatorid as creator_id,
    description,
    providerref as provider_ref,
    provider,
    financialaccountid as financial_account_id,
    account as account_no,
    direction,
    usdamount as usd_amount,

    createdat as created_at,
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_treasury', 'financialtransactions') }}

{% endsnapshot %}