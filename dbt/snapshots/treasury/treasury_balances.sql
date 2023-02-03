{% snapshot treasury_balances_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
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
    case
        when financialaccountid is null
        then {{ dbt_utils.surrogate_key(['provider', 'name','currency']) }}
        else {{ dbt_utils.surrogate_key(['financialaccountid']) }}
    end as financial_account_key,
    financialaccountid as financial_account_id,
    balance,
    provider,
    name,
    currency,
    usdbalance as usd_balance,
    last_balance_of_day as is_last_balance_of_day,

    createdat as created_at,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'balances') }}

{% endsnapshot %}