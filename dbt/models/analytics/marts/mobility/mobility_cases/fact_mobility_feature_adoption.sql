-- fact_mobility_feature_adoption

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['daily', 'mobility'],
  )
}}

with final as (
    select *
    from {{ ref('int_mobility_feature_adoption') }}
)

select * from final
