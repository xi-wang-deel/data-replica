-- fact_paygroup_entity_data.sql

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
        legal_entity_name,
        legal_entity_country,
        company_group_name,
        pyg_subsidiary,

        -- Numbers
        count_payslips,
        count_employees,

        -- Booleans

        -- Dates
        month,

        -- Timestamps
        fivetran_synced_at

    from {{ ref('stg_google_sheets_deel__paygroup_managed_payroll_input') }}
)

select *
from final
