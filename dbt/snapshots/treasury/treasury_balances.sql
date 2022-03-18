{% snapshot treasury_balances_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'balance_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as balance_id,
    creatorid as creator_user_id,
    creatortype as creator_type,
    {{ dbt_utils.surrogate_key(['financialaccountid', 'provider' , 'name', 'currency']) }} as financial_account_key,
    financialaccountid as financial_account_id,
    balance,
    provider,
    name,
    currency,
    usdbalance as usd_balance,

    createdat as created_at,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'balances') }}

{% endsnapshot %}