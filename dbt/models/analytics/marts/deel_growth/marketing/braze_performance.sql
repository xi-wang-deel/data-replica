{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing'
  )
}}

with final as (

    select *
    from
        {{ ref('int_braze_performance') }}
)

select * from final
