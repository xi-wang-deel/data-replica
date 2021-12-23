{% snapshot treasury_legal_entities_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'treasury_legal_entity_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as treasury_legal_entity_id,
    ownedby as owner_user_id,
    country,
    zipcode as zip_code,
    address,
    city,
    displayname as display_name,
    legalname as legal_name,
    vatid as vat_id,
    taxcode as tax_code,
    state,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_treasury', 'deellegalentities') }}

{% endsnapshot %}