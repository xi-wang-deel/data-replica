{% snapshot card_balance_snapshot %}

{{ config(
    tags = ['card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_balance_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as card_balance_id,
    ownerid as cards_user_id,
    balance,
    holder,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_cards', 'balances') }}

{% endsnapshot %}