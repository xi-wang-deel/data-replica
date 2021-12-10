{% snapshot card_addresses_snapshot %}

{{ config(
    tags = ['card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'address_id',
    strategy='timestamp',
    updated_at='_fivetran_synced'
  )
}}


select
    id as address_id,
    country,
    zipcode as zip_code,
    address1,
    address2,
    city,
    state,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_cards', 'addresses') }}

{% endsnapshot %}