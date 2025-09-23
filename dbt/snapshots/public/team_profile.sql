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
    null::boolean as approver,
    null::boolean as has_item_approver,
    null::boolean as has_item_adjuster,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'teamprofiles') }}

{% endsnapshot %}