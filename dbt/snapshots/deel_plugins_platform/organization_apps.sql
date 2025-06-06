{% snapshot deel_plugins_platform__organization_apps_snapshot %}

{{ config(
    tags = 'daily',
    target_schema = 'deel_plugins_platform',
    unique_key = 'id',
    strategy = 'check',
    check_cols = ['status', 'updated_at', '_fivetran_deleted']
  )
}}

select
    {{ dbt_utils.star(source('deel_plugins_platform', 'organization_apps')) }}
from
    {{ source('deel_plugins_platform', 'organization_apps') }}

{% endsnapshot %}
