-- dim_deel_engage_ai_generation_request_generations.sql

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
        ai_generation_request_generation_id,
        ai_generation_request_id,
        generation_id::varchar as generation_id,
        generation_type,
        ai_generation_finished_at,
        ai_generation_failed_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__ai_generation_request_generations') }}
)

select * from final
