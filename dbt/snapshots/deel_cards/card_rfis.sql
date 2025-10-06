{% snapshot card_rfis_snapshot %}

{{ config(
    tags = ['hourly', 'card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_rfi_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select 
    id as card_rfi_id,
    userid as card_user_id,
    externalid as external_id,
    externalservice as external_service,
    type,
    description,
    remarks,
    mandatory as is_mandatory,
    provided as is_provided,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_cards', 'requestforinformations') }}

{% endsnapshot %}
