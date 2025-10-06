-- dim_country_tiers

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
    from {{ ref('stg_deel__country_tiers') }}
)

select * from final
