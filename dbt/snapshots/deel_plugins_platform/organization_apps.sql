{% snapshot deel_plugins_platform__organization_apps_snapshot %}

{{ config(
    tags = ['daily'],
    target_schema = 'deel_plugins_platform',
    unique_key = 'id',
    strategy = 'check',
    check_cols = ['status', 'updated_at', '_fivetran_deleted']
  )
}}

select
    {{ dbt_utils.star(source('deel_plugins_platform_stream', 'organization_apps'), except=["last_permission_update_at", "created_at", "updated_at"]) }},
    "_meta/op" = 'd' as _fivetran_deleted,
    last_permission_update_at::timestamp_tz as last_permission_update_at,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at
from
    {{ source('deel_plugins_platform_stream', 'organization_apps') }}

{% endsnapshot %}
