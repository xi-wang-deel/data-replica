{% snapshot organizations_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'organization_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    id as organization_id,
    creatorid as creator_profile_id,
    name,
    extractedlegalcompanyname as extracted_legal_company_name,
    extracteddomain as extracted_domain,
    type,
    extractedname as extracted_name,
    canskipdeposit as can_skip_deposit,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'organizations') }}

{% endsnapshot %}