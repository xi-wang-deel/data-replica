-- fact_astute_company_data.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        unique_key,

        -- Strings
        portal,
        country_code,

        -- Numerics
        cnt_entities,
        cnt_employees,
        cnt_employees_total,

        -- Dates
        file_date

    from {{ ref('stg_api__pyg_management_operations_report') }}
)

select *
from final
