-- dim_legacy_job_profiles

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['people']
    )
}}

with final as (
    select *
    from {{ ref('legacy_job_profiles') }}
)

select * from final
