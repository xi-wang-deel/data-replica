{% snapshot treasury_balances_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'balance_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as balance_id,
    creatorid as creator_user_id,
    creatortype as creator_type,
    financialaccountid as financial_account_id,
    balance,
    provider,
    name,
    currency,

    createdat as created_at,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_treasury', 'balances') }}

{% endsnapshot %}