{% snapshot card_balance_snapshot %}

{{ config(
    tags = ['hourly', 'card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_balance_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select 
    id as card_balance_id,
    ownerid as card_user_id,
    balance,
    holder,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_cards', 'balances') }}

{% endsnapshot %}
