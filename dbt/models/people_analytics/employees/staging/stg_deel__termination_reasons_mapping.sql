-- stg_deel__termination_reasons_mapping.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with final as (
    select *
    from {{ ref('termination_reasons_mapping') }}
)

select * from final
