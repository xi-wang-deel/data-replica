-- revenue_forecast_snapshot
{% snapshot revenue_forecast_snapshot %}

{{ config(
    target_database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['bi_daily'], 
    target_schema = 'deel_it',
    unique_key = 'unique_key',
    strategy = 'check',
    check_cols = 'all',
) }}

select * 
from {{ ref('int_deel_it_revenue_forecast') }}

{% endsnapshot %}

