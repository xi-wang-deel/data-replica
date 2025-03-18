-- stg_deel__ashby_teams

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'recruiting',
    tags = ['people', 'ashby'],
    )
}}

with final as (
    select
        *
    from {{ ref('ashby_teams') }}
)

select * from final
