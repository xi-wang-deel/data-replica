-- dim_deel_engage_completions.sql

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
        completion_id,
        completable_id,
        completion_by_hris_organization_user_id,
        forced_completion_by_hris_organization_user_id,
        completable_type_slug as completable_type,
        percentage,
        created_at,
        updated_at
    from {{ ref('stg_deel_hr_suite__completions') }}
)

select * from final
