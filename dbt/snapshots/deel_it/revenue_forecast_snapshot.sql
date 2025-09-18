{% snapshot revenue_forecast_snapshot %}

{{ config(
    target_database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['bi_daily'],
    target_schema = 'deel_it',
    unique_key = ['REVENUE_STREAM', 'REVENUE_IN_USD'],
    strategy = 'timestamp',
    updated_at = 'REVENUE_DATE'
) }}

    select *
    from {{ ref('int_deel_it_revenue_forecast') }}

{% endsnapshot %}
