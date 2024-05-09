-- dim_terminations.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with final as ( --this CTE selects only terminations that have a related contract attached to the Deel org
    select ict.*
    from {{ ref('int_contract_terminations') }} as ict
        left join {{ ref('int_contracts') }} as ic
            on ic.contract_id = ict.contract_id
    where ic.organization_id = 3536
)

select *
from final
