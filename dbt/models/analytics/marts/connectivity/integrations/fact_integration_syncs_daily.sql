-- fact_integration_syncs_daily.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['bi_daily']
) }}

with unioned as (

    select *
    from {{ ref('int_gp_integration_syncs_daily') }}
    union all
    select *
    from {{ ref('int_accounting_integration_syncs_daily') }}

)

select *
from unioned
