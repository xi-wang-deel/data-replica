
{% snapshot export_deel_snowflake__dim_organization_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'export_deel_snowflake',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true,
    post_hook = "delete from {{this}} where dbt_valid_to < date_trunc(hour, current_timestamp) - interval '24 hour'"
  )
}}

select
    {{ dbt_utils.star(ref('dim_organization')) }}
from {{ ref('dim_organization') }}

{% endsnapshot %}
