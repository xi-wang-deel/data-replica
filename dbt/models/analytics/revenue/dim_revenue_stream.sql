{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['hourly']
) }}

select
    revenue_stream_id,
    revenue_stream,
    revenue_category,
    bod_revenue_category,
    revenue_type,
    is_saas,
    active,
    is_mrr,
    is_arr,
    valid_from,
    valid_to,
    business_unit,
    new_revenue_type,
    new_revenue_stream
from {{ ref('int_revenue_stream') }}
