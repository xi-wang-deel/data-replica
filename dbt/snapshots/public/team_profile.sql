{% snapshot team_profile_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "profile_id || ' - ' || team_id",
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    profileid as profile_id,
    teamid as team_id,
    role,
    approver,
    itemapprover as has_item_approver,
    itemadjuster as has_item_adjuster,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'teamprofiles') }}

{% endsnapshot %}