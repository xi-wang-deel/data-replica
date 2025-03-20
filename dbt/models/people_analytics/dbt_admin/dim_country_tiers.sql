-- dim_country_tiers

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'dbt_admin',
    tags = ['people'],
    )
}}

with final as (
    select *
    from {{ ref('country_tiers') }}
)

select * from final
