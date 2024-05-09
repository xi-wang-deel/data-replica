-- peo_benefit_groups.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_peo',
    tags = ['hourly'],
  )
}}

with final as (

    select
        -- IDs
        peo_benefit_group_id,
        peo_client_id,
        prism_group_id,

        -- Strings
        name,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_peo__peo_benefit_groups') }}

)

select *
from final
