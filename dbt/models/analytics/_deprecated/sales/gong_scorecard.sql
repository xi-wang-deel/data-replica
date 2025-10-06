-- gong_scorecard.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['bi_daily'],
    enabled = false
) }}

with final as (
    select *
    from {{ ref('int_gong_scorecard') }}
)

select * from final
