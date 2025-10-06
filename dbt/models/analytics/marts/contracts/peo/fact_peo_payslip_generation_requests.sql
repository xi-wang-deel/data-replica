-- fact_peo_payslip_generation_requests.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    tags = ['hourly'],
  )
}}

with final as (

    select
        -- IDs
        payslip_generation_request_id,
        peo_contract_id,
        payroll_event_id,
        payroll_package_id,
        voucher_id,

        -- Strings
        status,
        reason,
        deel_file,

        -- Numerics
        retry_count,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_peo__payslip_generation_requests') }}

)

select *
from final
