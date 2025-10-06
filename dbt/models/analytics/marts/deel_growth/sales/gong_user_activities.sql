-- gong_user_activities.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['bi_daily']
) }}

with final as (
    select *
    from {{ ref('int_gong_user_activities') }}
)

select * from final
