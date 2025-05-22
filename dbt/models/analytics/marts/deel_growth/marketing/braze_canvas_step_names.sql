-- braze_canvas_step_names

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['bi_daily']
  )
}}

with final as (
    select *
    from
        {{ ref('int_braze_canvas_step_names') }}
)

select * from final
