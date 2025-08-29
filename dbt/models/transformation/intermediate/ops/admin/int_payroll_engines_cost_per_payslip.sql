-- int_payroll_engines_cost_per_payslip.sql

{{ config(
    materialized = 'view',
    schema = 'ops',
    tags = ['daily']
) }}

with final as (

    select
        -- Primary Key
        payroll_engines_cost_per_payslip_id,

        -- Strings
        country_code,
        company_name,

        -- Numerics
        payroll_engine_cost_per_payslip,

        -- Dates
        month_from,
        month_to,

        -- Timestamps
        data_ingested_at

    from {{ ref('stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip') }}

)

select *
from final

