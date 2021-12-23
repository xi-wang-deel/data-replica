{% snapshot treasury_financial_institutions_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'financial_institution_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as financial_institution_id,
    country,
    zipcode as zip_code,
    address,
    city,
    type,
    legalname as legal_name,
    provider,
    state,

    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_treasury', 'financialinstitutions') }}

{% endsnapshot %}