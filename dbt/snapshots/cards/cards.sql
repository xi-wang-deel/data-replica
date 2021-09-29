{% snapshot cards_snapshot %}

{{ config(
    tags = ['card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as card_id,
    userid as card_user_id,
    externalid as external_card_id,
    logoid as logo_id,
    issuer,
    name,
    pin,
    active as is_active,
    nullIf(last4, '----')::int as last_4,
    type,
    blocked as is_blocked,
    expiration as expiration_date,
    terminationdate as termination_date,
    createdat as created_at,
    updatedat updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_cards', 'cards') }} c
where 
    exists (select 1 from {{ ref('card_user_snapshot') }} cu where cu.card_user_id = c.UserId) -- prod

{% endsnapshot %}