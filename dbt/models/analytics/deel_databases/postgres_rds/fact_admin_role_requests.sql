-- fact_admin_role_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform'],
    persist_docs={"relation": true, "columns":true}
) }}

with final as (
    select *
    from {{ ref('int_admin_role_requests') }}
)

select *
from final
