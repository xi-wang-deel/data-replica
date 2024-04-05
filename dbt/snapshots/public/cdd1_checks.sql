{% snapshot cdd1_checks_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'cdd1_check_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as cdd1_check_id,
    createdat as created_at,
    screeningid as screening_id,
    type as check_type,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('deel_public', 'cdd1checks') }}

{% endsnapshot %}