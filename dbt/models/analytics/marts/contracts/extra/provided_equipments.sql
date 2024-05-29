-- provided_equipments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily'],
) }}

with final as (
    select *
    from {{ ref('int_provided_equipments') }}
)

select * from final
