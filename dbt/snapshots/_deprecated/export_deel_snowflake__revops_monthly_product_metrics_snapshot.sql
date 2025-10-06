
{% snapshot export_deel_snowflake__revops_monthly_product_metrics_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'export_deel_snowflake',
    unique_key = 'revops_monthly_product_metrics_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true,
    post_hook = "delete from {{this}} where dbt_valid_to < date_trunc(hour, current_timestamp) - interval '24 hour'",
    enabled = false
  )
}}

select
    {{ dbt_utils.star(ref('revops_monthly_product_metrics')) }}
from {{ ref('revops_monthly_product_metrics') }}

{% endsnapshot %}
