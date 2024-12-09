-- dim_deel_engage_journey_structure

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        unique_key,
        journey_id,
        company_id,
        visibility_id,
        journey_title,
        step_id,
        step_title,
        task_id,
        task_type
    from {{ ref('int_deel_engage_journey_structure') }}
)

select * from final
