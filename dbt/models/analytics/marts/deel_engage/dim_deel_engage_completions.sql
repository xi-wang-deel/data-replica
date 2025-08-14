-- dim_deel_engage_completions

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
        completable_type,
        percentage,
        created_at,
        updated_at,
        user_organization_id
    from {{ ref('int_deel_engage_completions') }}
)

select * from final
