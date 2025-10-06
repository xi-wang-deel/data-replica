{% snapshot treasury_balances_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'balance_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}


-- this snapshot is disabled

select
    id as balance_id,
    creator_id as creator_user_id,
    creator_type as creator_type,
    case
        when financial_account_id is null
        then {{ dbt_utils.generate_surrogate_key(['provider', 'name','currency']) }}
        else {{ dbt_utils.generate_surrogate_key(['financial_account_id']) }}
    end as financial_account_key,
    financial_account_id as financial_account_id,
    balance,
    provider,
    name,
    currency,
    usd_balance as usd_balance,
    --last_balance_of_day as is_last_balance_of_day,

    created_at as created_at,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'date_balances') }}

{% endsnapshot %}
