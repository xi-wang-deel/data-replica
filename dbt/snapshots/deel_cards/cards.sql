{% snapshot cards_snapshot %}

{{ config(
    tags = ['hourly', 'card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    id as card_id,
    userid as card_user_id,
    externalid as external_card_id,
    logoid as logo_id,
    issuer,
    name,
    pin,
    active as is_active,
    -- nullif(last4, '----')::int as last_4,
    case when last4 = '----' or last4 = '****' then null
    else last4
    end::int as last_4,
    type,
    blocked as is_blocked,
    expiration as expiration_date,
    terminationdate as termination_date,
    deliveryaddressid as delivery_address_id,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_cards', 'cards') }} c
where 
    exists (select 1 as v from {{ ref('card_user_snapshot') }} cu where cu.card_user_id = c.userid) -- prod

{% endsnapshot %}
