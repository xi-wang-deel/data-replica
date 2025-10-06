{% snapshot treasury_financial_institutions_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'financial_institution_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}


-- this snapshot is disabled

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
    _fivetran_synced
from
    {{ source('deel_treasury', 'financial_institutions') }}

{% endsnapshot %}
