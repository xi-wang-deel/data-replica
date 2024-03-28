--fact_activation_revenue_contributors.sql
{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with final as (
    select
        revenue_activation_key,
        date_month,
        contract_id,
        revenue_stream_id,
        is_revenue_contributor,
        is_activated,
        is_deactivated
    from {{ ref('int_activation_revenue_contributors') }}
)

select * from final
