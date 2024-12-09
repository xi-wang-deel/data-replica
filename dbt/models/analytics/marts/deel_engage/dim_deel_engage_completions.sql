-- dim_deel_engage_completions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        completion_id,
        completable_id::varchar as completable_id,
        user_id,
        journey_repetition_id,
        assignment_id,
        force_completed_by_company_user_id,
        completable_type,
        percentage,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__completions') }}
)

select * from final
