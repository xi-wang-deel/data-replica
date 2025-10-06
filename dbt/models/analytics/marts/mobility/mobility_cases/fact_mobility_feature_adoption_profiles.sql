-- fact_mobility_feature_adoption_profiles

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'activity_event_id',
    tags = ['daily', 'mobility'],
  )
}}

with final as (
    select *
    from {{ ref('int_mobility_feature_adoption_profiles') }}
)

select * from final
