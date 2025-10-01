{% snapshot revenue_daily_forecast_snapshot %}

{{ config(
    target_database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['bi_daily'],
    target_schema = 'deel_it',
    unique_key = ['revenue_date', 'revenue_stream'],
    strategy = 'check',
    check_cols = ['unique_key']
) }}
--Snapshot of daily revenue changes in the forecast model for deel it
    select *
    from {{ ref('int_deel_it_revenue_forecast') }}

{% endsnapshot %}
