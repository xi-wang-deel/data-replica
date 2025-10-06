-- gong_conversation_trackers

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['bi_daily']
) }}

with final as (
    select *
    from {{ ref('int_gong_conversation_trackers') }}
)

select * from final
