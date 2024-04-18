-- dim_terminations.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with deel_contracts as (
    select contract_id
    from {{ ref('int_contracts') }}
    where organization_id = 3536
),

final as (
    select hris.*
    from {{ ref('fact_hris_termination_details') }} as hris
        inner join deel_contracts as dc
            on dc.contract_id = hris.contract_id
)

select *
from final
