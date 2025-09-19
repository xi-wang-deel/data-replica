{% snapshot revenue_daily_forecast_snapshot %}

{{ config(
    target_database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['bi_daily'],
    target_schema = 'deel_it',
    unique_key = ['revenue_date', 'revenue_stream'],
    strategy = 'check',
    check_cols = ['revenue_in_usd']
) }}

    select *
    from {{ ref('int_deel_it_revenue_forecast') }}

{% endsnapshot %}
