{% snapshot treasury_legal_entities_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'treasury_legal_entity_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
)}}

-- this snapshot is disabled

select 
    id as treasury_legal_entity_id,
    ownedby as owner_user_id,
    platformlegalentityid as legal_entity_id,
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
    _fivetran_synced
from
    {{ source('deel_treasury', 'deel_legal_entities') }}

{% endsnapshot %}
