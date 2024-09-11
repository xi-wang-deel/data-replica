{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with final as (
    select *
    from
        {{ ref('int_braze_canvas_step_names') }}
)

select * from final
