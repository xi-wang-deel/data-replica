{% snapshot contractor_files_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "profile_id || ' - ' || requirement_id",
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    profileid as profile_id,
    requirementid as requirement_id,
    filename,
    createdat as created_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'contractorfiles') }}

{% endsnapshot %}
