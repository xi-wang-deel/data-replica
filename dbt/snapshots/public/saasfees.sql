{% snapshot saasfees_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'saasfees_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as saasfees_id,
    contractid as contract_id,
    teamid as team_id,
    organizationid as organization_id,
    profileid as profile_id,
    type,
    amount,
    reasonfortrial as reason_for_trial,
    trialend as trial_end_at,

    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'saasfees') }}

{% endsnapshot %}