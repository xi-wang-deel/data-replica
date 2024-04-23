-- fact_employee_contracts_daily

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with final as (
    select *
    from {{ ref('int_all_contracts_activity') }}
    where organization_id = 3536
)

select *
from final
