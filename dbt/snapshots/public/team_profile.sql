{% snapshot team_profile_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "profile_id || ' - ' || team_id",
    strategy = 'check',
    check_cols = ['_fivetran_synced', 'has_item_approver'],
  )
}}

select 
    profileid as profile_id,
    teamid as team_id,
    role,
    approver,
    itemapprover as has_item_approver,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'teamprofiles') }}

{% endsnapshot %}