-- fact_gp_reruns.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select * from {{ ref('int_gp_reruns') }}
)

select *
from final
